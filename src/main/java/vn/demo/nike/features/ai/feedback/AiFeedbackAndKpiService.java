package vn.demo.nike.features.ai.feedback;

import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;
import vn.demo.nike.features.ai.config.AiProperties;
import vn.demo.nike.features.ai.hitl.AiAuditLogRepository;
import vn.demo.nike.features.ai.hitl.AiHitlTicketRepository;
import vn.demo.nike.features.ai.hitl.HitlStatus;
import vn.demo.nike.features.ai.security.AiInternalServiceAuthFilter;
import vn.demo.nike.features.catalog.product.enums.ProductStatus;
import vn.demo.nike.features.catalog.product.repository.ProductRepository;
import vn.demo.nike.features.order.repository.OrderRepository;

import java.math.BigDecimal;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;

@Slf4j
@Service
@RequiredArgsConstructor
public class AiFeedbackAndKpiService {

    private final AiFeedbackRepository feedbackRepository;
    private final AiHitlTicketRepository hitlTicketRepository;
    private final AiAuditLogRepository auditLogRepository;
    private final OrderRepository orderRepository;
    private final ProductRepository productRepository;
    private final AiProperties aiProperties;
    private final ObjectMapper objectMapper;

    public record FeedbackView(
            Long id,
            String traceId,
            String channel,
            String rating,
            String comment,
            String userRole,
            String locale,
            boolean curatedForEval,
            LocalDateTime createdAt
    ) {}

    public record AiBusinessKpiDto(
            long totalFeedback,
            long thumbsUp,
            long thumbsDown,
            double csatPercent,
            long hitlPending,
            long hitlExecuted,
            long hitlApproved,
            long hitlRejected,
            long totalAuditEvents,
            long totalOrders,
            BigDecimal netRevenueVnd,
            long fewLeftProducts,
            long outOfStockProducts,
            List<FeedbackView> recentNegativeFeedback
    ) {}

    @Transactional
    public FeedbackView submitFeedback(
            String traceId,
            String channel,
            String rating,
            String comment,
            String userRole,
            String locale
    ) {
        String normRating = "UP".equalsIgnoreCase(rating) ? "UP" : "DOWN";
        String cleanComment = comment != null ? comment.trim() : null;
        if (cleanComment != null && cleanComment.length() > 1000) {
            cleanComment = cleanComment.substring(0, 1000);
        }

        AiFeedback saved = feedbackRepository.save(AiFeedback.builder()
                .traceId(traceId)
                .channel(channel != null ? channel : "storefront")
                .rating(normRating)
                .comment(cleanComment)
                .userRole(userRole != null ? userRole : "ROLE_GUEST")
                .locale(locale)
                .curatedForEval(false)
                .build());

        forwardScoreToSidecar(traceId, normRating, cleanComment);
        return toView(saved);
    }

    @Transactional
    public FeedbackView markCuratedForEval(Long feedbackId) {
        AiFeedback fb = feedbackRepository.findById(feedbackId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Feedback not found"));
        fb.setCuratedForEval(true);
        return toView(feedbackRepository.save(fb));
    }

    @Transactional(readOnly = true)
    public AiBusinessKpiDto getBusinessKpis() {
        long up = feedbackRepository.countByRating("UP");
        long down = feedbackRepository.countByRating("DOWN");
        long totalFb = up + down;
        double csat = totalFb == 0 ? 100.0 : Math.round((up * 1000.0) / totalFb) / 10.0;

        long hitlPending = hitlTicketRepository.countByStatus(HitlStatus.PENDING_APPROVAL);
        long hitlExecuted = hitlTicketRepository.countByStatus(HitlStatus.EXECUTED);
        long hitlApproved = hitlTicketRepository.countByStatus(HitlStatus.APPROVED);
        long hitlRejected = hitlTicketRepository.countByStatus(HitlStatus.REJECTED);
        long auditTotal = auditLogRepository.count();

        long totalOrders = orderRepository.count();
        BigDecimal netRevenue = orderRepository.sumNetRevenue();
        if (netRevenue == null) {
            netRevenue = BigDecimal.ZERO;
        }

        var allProducts = productRepository.findAll();
        long fewLeft = allProducts.stream().filter(p -> p.getProductStatus() == ProductStatus.FEW_LEFT).count();
        long outOfStock = allProducts.stream().filter(p -> p.getProductStatus() == ProductStatus.OUT_OF_STOCK).count();

        List<FeedbackView> neg = feedbackRepository.findTop30ByRatingOrderByCreateDateDesc("DOWN")
                .stream().map(this::toView).toList();

        return new AiBusinessKpiDto(
                totalFb, up, down, csat,
                hitlPending, hitlExecuted, hitlApproved, hitlRejected,
                auditTotal, totalOrders, netRevenue,
                fewLeft, outOfStock, neg
        );
    }

    private void forwardScoreToSidecar(String traceId, String rating, String comment) {
        try {
            HttpClient client = HttpClient.newBuilder()
                    .version(HttpClient.Version.HTTP_1_1)
                    .connectTimeout(Duration.ofSeconds(2))
                    .build();
            String body = objectMapper.writeValueAsString(Map.of(
                    "trace_id", traceId,
                    "rating", rating,
                    "comment", comment != null ? comment : ""
            ));
            HttpRequest req = HttpRequest.newBuilder()
                    .uri(URI.create(aiProperties.sidecarUrl() + "/v1/feedback"))
                    .timeout(Duration.ofSeconds(3))
                    .header("Content-Type", "application/json")
                    .header(AiInternalServiceAuthFilter.HEADER_INTERNAL_SERVICE_TOKEN, aiProperties.internalServiceToken())
                    .POST(HttpRequest.BodyPublishers.ofString(body))
                    .build();
            client.send(req, HttpResponse.BodyHandlers.discarding());
        } catch (Exception ex) {
            log.debug("Langfuse score forward skipped: {}", ex.getMessage());
        }
    }

    private FeedbackView toView(AiFeedback f) {
        return new FeedbackView(
                f.getId(),
                f.getTraceId(),
                f.getChannel(),
                f.getRating(),
                f.getComment(),
                f.getUserRole(),
                f.getLocale(),
                f.isCuratedForEval(),
                f.getCreateDate()
        );
    }
}
