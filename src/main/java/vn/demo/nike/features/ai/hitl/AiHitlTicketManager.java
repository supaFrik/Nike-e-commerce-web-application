package vn.demo.nike.features.ai.hitl;

import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Component;
import org.springframework.web.server.ResponseStatusException;
import vn.demo.nike.features.ai.hitl.AiHitlService.HitlTicketView;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

@Component
@RequiredArgsConstructor
public class AiHitlTicketManager {

    private final AiHitlTicketRepository ticketRepository;

    public AiHitlTicket createPendingTicket(
            HitlActionType actionType,
            Long requesterUserId,
            String requesterRole,
            Long targetOrderId,
            Long targetVariantId,
            BigDecimal amountVnd,
            String conversationSummary,
            String fallbackSummary,
            String retrievedEvidence,
            String proposedPayload
    ) {
        return ticketRepository.save(AiHitlTicket.builder()
                .actionType(actionType)
                .status(HitlStatus.PENDING_APPROVAL)
                .requesterUserId(requesterUserId)
                .requesterRole(requesterRole)
                .targetOrderId(targetOrderId)
                .targetVariantId(targetVariantId)
                .amountVnd(amountVnd)
                .conversationSummary(nonBlank(conversationSummary, fallbackSummary))
                .retrievedEvidence(retrievedEvidence)
                .proposedPayload(nonBlank(proposedPayload, "{}"))
                .build());
    }

    public AiHitlTicket requirePendingTicket(Long ticketId) {
        AiHitlTicket ticket = ticketRepository.findById(ticketId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "HITL ticket not found"));
        if (ticket.getStatus() != HitlStatus.PENDING_APPROVAL) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Ticket is already " + ticket.getStatus());
        }
        return ticket;
    }

    public AiHitlTicket recordDecision(
            AiHitlTicket ticket,
            HitlStatus finalStatus,
            Long reviewerUserId,
            String rationale,
            String defaultRationale
    ) {
        ticket.setStatus(finalStatus);
        ticket.setReviewerUserId(reviewerUserId);
        ticket.setDecisionRationale(nonBlank(rationale, defaultRationale));
        ticket.setReviewedAt(LocalDateTime.now());
        return ticketRepository.save(ticket);
    }

    public List<HitlTicketView> listTickets(HitlStatus statusFilter) {
        List<AiHitlTicket> tickets = statusFilter != null
                ? ticketRepository.findByStatusOrderByCreateDateDesc(statusFilter)
                : ticketRepository.findTop50ByOrderByCreateDateDesc();
        return tickets.stream().map(this::toView).toList();
    }

    public HitlTicketView toView(AiHitlTicket t) {
        return new HitlTicketView(
                t.getId(),
                t.getActionType().name(),
                t.getStatus().name(),
                t.getRequesterUserId(),
                t.getRequesterRole(),
                t.getTargetOrderId(),
                t.getTargetVariantId(),
                t.getAmountVnd(),
                t.getConversationSummary(),
                t.getRetrievedEvidence(),
                t.getProposedPayload(),
                t.getReviewerUserId(),
                t.getDecisionRationale(),
                t.getCreateDate(),
                t.getReviewedAt()
        );
    }

    private String nonBlank(String s, String fallback) {
        return (s != null && !s.isBlank()) ? s : fallback;
    }
}
