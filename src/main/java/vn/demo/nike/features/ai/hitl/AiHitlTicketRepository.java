package vn.demo.nike.features.ai.hitl;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface AiHitlTicketRepository extends JpaRepository<AiHitlTicket, Long> {
    List<AiHitlTicket> findByStatusOrderByCreateDateDesc(HitlStatus status);
    List<AiHitlTicket> findTop50ByOrderByCreateDateDesc();
    long countByStatus(HitlStatus status);
}
