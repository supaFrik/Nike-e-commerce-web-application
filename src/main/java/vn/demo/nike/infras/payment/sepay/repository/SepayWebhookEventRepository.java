package vn.demo.nike.infras.payment.sepay.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import vn.demo.nike.infras.payment.sepay.entity.SepayWebhookEvent;

import java.util.Optional;

public interface SepayWebhookEventRepository extends JpaRepository<SepayWebhookEvent, Long> {
    Optional<SepayWebhookEvent> findBySepayId(Long sepayId);
}
