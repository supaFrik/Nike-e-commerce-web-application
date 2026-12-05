package vn.demo.nike.features.order.repository;

import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import vn.demo.nike.features.order.entity.Order;

import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;

public interface OrderRepository extends JpaRepository<Order, Long> {

    @EntityGraph(attributePaths = "items")
    List<Order> findAllByUser_IdOrderByCreateDateDesc(Long userId);

    @EntityGraph(attributePaths = "items")
    Optional<Order> findTopByUser_IdOrderByCreateDateDesc(Long userId);

    @EntityGraph(attributePaths = "items")
    Optional<Order> findByIdAndUser_Id(Long orderId, Long userId);

    @EntityGraph(attributePaths = {"items", "user"})
    Optional<Order> findWithDetailsById(Long id);

    @Query("select coalesce(sum(o.total), 0) from Order o where o.orderStatus in (vn.demo.nike.features.order.enums.OrderStatus.DELIVERED, vn.demo.nike.features.order.enums.OrderStatus.PROCESSING, vn.demo.nike.features.order.enums.OrderStatus.SHIPPING, vn.demo.nike.features.order.enums.OrderStatus.PAID)")
    BigDecimal sumNetRevenue();

    @Query("select coalesce(sum(o.total), 0) from Order o")
    BigDecimal sumTotalRevenue();

    long countByUser_Id(Long userId);

    @Query("select coalesce(sum(o.total), 0) from Order o where o.user.id = :userId and o.orderStatus not in (vn.demo.nike.features.order.enums.OrderStatus.CANCELLED, vn.demo.nike.features.order.enums.OrderStatus.PAYMENT_FAILED)")
    BigDecimal sumTotalSpentByUserId(@org.springframework.data.repository.query.Param("userId") Long userId);
}
