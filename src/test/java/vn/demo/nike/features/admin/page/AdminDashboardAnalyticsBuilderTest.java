package vn.demo.nike.features.admin.page;

import org.junit.jupiter.api.Test;
import vn.demo.nike.features.admin.page.dto.response.AdminOrderListItemResponse;
import vn.demo.nike.features.admin.page.dto.response.AdminProductInventoryItemResponse;
import vn.demo.nike.features.admin.page.service.AdminDashboardAnalyticsBuilder;
import vn.demo.nike.features.admin.page.service.AdminPageItemMapper;
import vn.demo.nike.features.catalog.category.entity.Category;
import vn.demo.nike.features.catalog.product.entity.Product;
import vn.demo.nike.features.catalog.product.entity.ProductColor;
import vn.demo.nike.features.catalog.product.entity.ProductImage;
import vn.demo.nike.features.catalog.product.entity.ProductVariant;
import vn.demo.nike.features.catalog.product.enums.ProductStatus;
import vn.demo.nike.features.order.entity.Order;
import vn.demo.nike.features.order.entity.OrderItem;
import vn.demo.nike.features.order.enums.OrderStatus;
import vn.demo.nike.features.order.enums.ShippingMethod;
import vn.demo.nike.infras.payment.common.enums.PaymentMethod;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;

class AdminDashboardAnalyticsBuilderTest {

    private final AdminDashboardAnalyticsBuilder builder = new AdminDashboardAnalyticsBuilder();
    private final AdminPageItemMapper mapper = new AdminPageItemMapper();

    @Test
    void buildsAnalyticsSnapshotExcludingCancelledAndFailedOrdersFromRevenue() {
        LocalDate today = LocalDate.of(2026, 6, 15);

        Product lowStockProduct = productWithStock(1L, "Nike Pegasus", "Running", 4, "pegasus.jpg");
        Product healthyProduct = productWithStock(2L, "Nike Dunk Low", "Lifestyle", 25, "dunk.jpg");

        OrderItem item1 = OrderItem.builder()
                .productId(1L)
                .productName("Nike Pegasus")
                .quantity(2)
                .lineTotal(new BigDecimal("4000000"))
                .build();
        Order delivered = Order.builder()
                .orderStatus(OrderStatus.DELIVERED)
                .shippingProvince("Hà Nội")
                .total(new BigDecimal("4000000"))
                .items(List.of(item1))
                .build();
        delivered.setId(10L);
        delivered.setCreateDate(LocalDateTime.of(2026, 6, 15, 10, 0));

        OrderItem item2 = OrderItem.builder()
                .productId(2L)
                .productName("Nike Dunk Low")
                .quantity(1)
                .lineTotal(new BigDecimal("2500000"))
                .build();
        Order processing = Order.builder()
                .orderStatus(OrderStatus.PROCESSING)
                .shippingCity("Đà Nẵng")
                .total(new BigDecimal("2500000"))
                .items(List.of(item2))
                .build();
        processing.setId(11L);
        processing.setCreateDate(LocalDateTime.of(2026, 6, 14, 15, 30));

        Order cancelled = Order.builder()
                .orderStatus(OrderStatus.CANCELLED)
                .shippingProvince("Hà Nội")
                .total(new BigDecimal("9999999"))
                .items(List.of())
                .build();
        cancelled.setId(12L);
        cancelled.setCreateDate(LocalDateTime.of(2026, 6, 15, 11, 0));

        Order pickupPending = Order.builder()
                .orderStatus(OrderStatus.PENDING_PAYMENT)
                .total(new BigDecimal("1000000"))
                .items(List.of())
                .build();
        pickupPending.setId(13L);
        pickupPending.setCreateDate(LocalDateTime.of(2026, 6, 15, 12, 0));

        AdminDashboardAnalyticsBuilder.DashboardAnalyticsSnapshot snapshot = builder.buildSnapshot(
                List.of(delivered, processing, cancelled, pickupPending),
                List.of(lowStockProduct, healthyProduct),
                10,
                today
        );

        assertEquals(1L, snapshot.ordersByStatus().get(OrderStatus.DELIVERED.name()));
        assertEquals(1L, snapshot.ordersByStatus().get(OrderStatus.CANCELLED.name()));
        assertEquals(2L, snapshot.pendingOrdersCount());
        assertEquals(29L, snapshot.totalStockCount());

        // 7D series excludes CANCELLED order
        assertEquals(7, snapshot.series7d().labels().size());
        assertEquals(3L, snapshot.series7d().orderCount());
        assertEquals(0, new BigDecimal("7500000").compareTo(snapshot.series7d().totalRevenue()));
        assertEquals(3, snapshot.revenueSeries().size());
        assertTrue(snapshot.revenueSeries().containsKey("7D"));
        assertTrue(snapshot.revenueSeries().containsKey("30D"));
        assertTrue(snapshot.revenueSeries().containsKey("12M"));

        // Low stock alerts only include product <= 10
        assertEquals(1, snapshot.lowStockAlerts().size());
        assertEquals(1L, snapshot.lowStockAlerts().get(0).productId());
        assertEquals(4, snapshot.lowStockAlerts().get(0).currentStock());

        // Top selling sorted by revenue desc
        assertEquals(2, snapshot.topSellingProducts().size());
        assertEquals(1L, snapshot.topSellingProducts().get(0).productId());
        assertEquals("/uploads/products/pegasus.jpg", snapshot.topSellingProducts().get(0).imageUrl());

        // Location sales sorted by revenue desc with fallback bucket
        assertEquals(3, snapshot.locationSales().size());
        assertEquals("Hà Nội", snapshot.locationSales().get(0).location());
        assertEquals("Đà Nẵng", snapshot.locationSales().get(1).location());
        assertEquals("Nhận tại cửa hàng", snapshot.locationSales().get(2).location());
    }

    @Test
    void pageItemMapperMapsInventoryAndOrderItemsWithExpectedLabels() {
        Product product = productWithStock(5L, "Air Force 1", "Lifestyle", 12, "af1.jpg");
        product.setPrice(new BigDecimal("3000000"));
        product.setProductStatus(ProductStatus.ACTIVE);

        AdminProductInventoryItemResponse inv = mapper.toInventoryItem(product);
        assertEquals(5L, inv.id());
        assertEquals("Lifestyle", inv.categoryName());
        assertEquals("Đang bán", inv.statusLabel());
        assertEquals(12, inv.stock());
        assertEquals(List.of("White"), inv.colorNames());
        assertEquals(List.of("42"), inv.sizes());

        Order order = Order.builder()
                .orderStatus(OrderStatus.PROCESSING)
                .shippingMethod(ShippingMethod.EXPRESS)
                .shippingRecipientName("Trần B")
                .shippingPhone("0909000111")
                .shippingCity("Quận 1")
                .shippingProvince("TP. HCM")
                .paymentMethod(PaymentMethod.COD)
                .total(new BigDecimal("3000000"))
                .items(List.of())
                .build();
        order.setId(77L);
        order.setCreateDate(LocalDateTime.of(2026, 6, 15, 9, 45));

        AdminOrderListItemResponse orderItem = mapper.toOrderItem(order);
        assertEquals("15/06/2026 09:45", orderItem.createdAtLabel());
        assertEquals("Khách vãng lai", orderItem.customerName());
        assertEquals("Hỏa tốc (1–2 ngày)", orderItem.shippingMethodLabel());
        assertEquals("Quận 1, TP. HCM", orderItem.destinationLabel());
        assertEquals("Thanh toán khi nhận hàng", orderItem.paymentMethodLabel());
    }

    private Product productWithStock(Long id, String name, String categoryName, int stock, String imageUrl) {
        Category cat = new Category();
        cat.setName(categoryName);

        ProductImage img = new ProductImage();
        img.setUrl(imageUrl);
        img.setIsMainForColor(true);
        img.setOrderIndex(0);

        ProductVariant variant = new ProductVariant();
        variant.setSize("42");
        variant.setStock(stock);

        ProductColor color = new ProductColor();
        color.setColorName("White");
        color.setDisplayOrder(0);
        color.setImages(List.of(img));
        color.setVariants(List.of(variant));

        Product product = new Product();
        product.setId(id);
        product.setName(name);
        product.setCategory(cat);
        product.setColors(List.of(color));
        return product;
    }
}
