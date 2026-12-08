package vn.demo.nike.features.ai;

import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;
import vn.demo.nike.features.ai.config.AiProperties;
import vn.demo.nike.features.ai.feedback.AiFeedback;
import vn.demo.nike.features.ai.feedback.AiFeedbackAndKpiService;
import vn.demo.nike.features.ai.feedback.AiFeedbackRepository;
import vn.demo.nike.features.ai.hitl.AiAuditLogRepository;
import vn.demo.nike.features.ai.hitl.AiHitlTicketRepository;
import vn.demo.nike.features.ai.hitl.HitlStatus;
import vn.demo.nike.features.catalog.product.entity.Product;
import vn.demo.nike.features.catalog.product.enums.ProductStatus;
import vn.demo.nike.features.catalog.product.repository.ProductRepository;
import vn.demo.nike.features.order.repository.OrderRepository;

import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

class AiPhase3FeedbackAndAnalyticsTest {

    private final AiProperties props = new AiProperties(
            "http://127.0.0.1:1", "tok", "secret-at-least-32-characters-long-1234", 60, 2000
    );

    @Test
    void submitFeedbackPersistsAndComputesCsatAndKpis() {
        AiFeedbackRepository fbRepo = mock(AiFeedbackRepository.class);
        AiHitlTicketRepository hitlRepo = mock(AiHitlTicketRepository.class);
        AiAuditLogRepository auditRepo = mock(AiAuditLogRepository.class);
        OrderRepository orderRepo = mock(OrderRepository.class);
        ProductRepository productRepo = mock(ProductRepository.class);

        AiFeedbackAndKpiService service = new AiFeedbackAndKpiService(
                fbRepo, hitlRepo, auditRepo, orderRepo, productRepo, props, new ObjectMapper()
        );

        when(fbRepo.save(any(AiFeedback.class))).thenAnswer(inv -> {
            AiFeedback f = inv.getArgument(0);
            f.setId(11L);
            return f;
        });

        var saved = service.submitFeedback("trace-abc", "storefront", "UP", "Very fast!", "ROLE_USER", "vi");
        assertEquals(11L, saved.id());
        assertEquals("UP", saved.rating());
        assertFalse(saved.curatedForEval());

        when(fbRepo.countByRating("UP")).thenReturn(9L);
        when(fbRepo.countByRating("DOWN")).thenReturn(1L);
        when(hitlRepo.countByStatus(HitlStatus.PENDING_APPROVAL)).thenReturn(2L);
        when(hitlRepo.countByStatus(HitlStatus.EXECUTED)).thenReturn(5L);
        when(hitlRepo.countByStatus(HitlStatus.APPROVED)).thenReturn(1L);
        when(hitlRepo.countByStatus(HitlStatus.REJECTED)).thenReturn(1L);
        when(auditRepo.count()).thenReturn(42L);
        when(orderRepo.count()).thenReturn(120L);
        when(orderRepo.sumNetRevenue()).thenReturn(new BigDecimal("45000000"));
        when(productRepo.findAll()).thenReturn(List.of(
                Product.builder().productStatus(ProductStatus.FEW_LEFT).build(),
                Product.builder().productStatus(ProductStatus.OUT_OF_STOCK).build(),
                Product.builder().productStatus(ProductStatus.ACTIVE).build()
        ));
        when(fbRepo.findTop30ByRatingOrderByCreateDateDesc("DOWN")).thenReturn(List.of());

        var kpis = service.getBusinessKpis();
        assertEquals(10L, kpis.totalFeedback());
        assertEquals(90.0, kpis.csatPercent());
        assertEquals(2L, kpis.hitlPending());
        assertEquals(1L, kpis.fewLeftProducts());
        assertEquals(1L, kpis.outOfStockProducts());
        assertEquals(new BigDecimal("45000000"), kpis.netRevenueVnd());
    }

    @Test
    void markCuratedForEvalUpdatesFlag() {
        AiFeedbackRepository fbRepo = mock(AiFeedbackRepository.class);
        AiFeedbackAndKpiService service = new AiFeedbackAndKpiService(
                fbRepo, mock(AiHitlTicketRepository.class), mock(AiAuditLogRepository.class),
                mock(OrderRepository.class), mock(ProductRepository.class), props, new ObjectMapper()
        );
        AiFeedback fb = AiFeedback.builder().traceId("t-1").channel("storefront").rating("DOWN").userRole("ROLE_GUEST").build();
        fb.setId(5L);
        when(fbRepo.findById(5L)).thenReturn(Optional.of(fb));
        when(fbRepo.save(any(AiFeedback.class))).thenAnswer(inv -> inv.getArgument(0));

        var view = service.markCuratedForEval(5L);
        assertTrue(view.curatedForEval());
    }
}
