package vn.demo.nike.features.admin.notification.repository;

import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import vn.demo.nike.features.admin.notification.entity.AdminNotification;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

public interface AdminNotificationRepository extends JpaRepository<AdminNotification, Long> {

    Optional<AdminNotification> findBySourceKey(String sourceKey);

    boolean existsBySourceKey(String sourceKey);

    long countByReadFalse();

    List<AdminNotification> findAllByOrderByReadAscCreatedAtDesc(Pageable pageable);

    List<AdminNotification> findByReadFalseOrderByCreatedAtDesc(Pageable pageable);

    List<AdminNotification> findByCategoryOrderByReadAscCreatedAtDesc(String category, Pageable pageable);

    @Modifying
    @Query("update AdminNotification n set n.read = true, n.readAt = :now where n.read = false")
    int markAllAsRead(@Param("now") LocalDateTime now);
}
