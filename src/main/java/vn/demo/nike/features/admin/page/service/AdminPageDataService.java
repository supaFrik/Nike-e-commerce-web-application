package vn.demo.nike.features.admin.page.service;

import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import vn.demo.nike.features.admin.page.dto.response.*;
import vn.demo.nike.features.catalog.category.repository.CategoryRepository;
import vn.demo.nike.features.catalog.product.entity.Product;
import vn.demo.nike.features.catalog.product.repository.ProductRepository;
import vn.demo.nike.features.order.entity.Order;
import vn.demo.nike.features.order.repository.OrderRepository;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional
public class AdminPageDataService {

    private static final int LOW_STOCK_THRESHOLD = 10;
    private static final int ADMIN_LIST_LIMIT = 200;
    private static final int DASHBOARD_ORDER_SAMPLE_LIMIT = 500;
    private static final int DASHBOARD_RECENT_ORDER_LIMIT = 20;

    private final ProductRepository productRepository;
    private final CategoryRepository categoryRepository;
    private final OrderRepository orderRepository;
    private final AdminPageItemMapper itemMapper;
    private final AdminDashboardAnalyticsBuilder analyticsBuilder;

    public List<AdminProductInventoryItemResponse> listProductInventory() {
        return productRepository
                .findAll(PageRequest.of(0, ADMIN_LIST_LIMIT, Sort.by(Sort.Direction.DESC, "createDate")))
                .getContent().stream()
                .map(itemMapper::toInventoryItem)
                .toList();
    }

    public List<AdminCategoryListItemResponse> listCategories() {
        return categoryRepository.findAllByOrderByNameAsc().stream()
                .map(itemMapper::toCategoryItem)
                .toList();
    }

    public List<AdminOrderListItemResponse> listOrders() {
        return orderRepository
                .findAll(PageRequest.of(0, ADMIN_LIST_LIMIT, Sort.by(Sort.Direction.DESC, "createDate")))
                .getContent().stream()
                .map(itemMapper::toOrderItem)
                .toList();
    }

    public AdminDashboardResponse getDashboard() {
        List<Order> recentOrderList = orderRepository
                .findAll(PageRequest.of(0, DASHBOARD_ORDER_SAMPLE_LIMIT, Sort.by(Sort.Direction.DESC, "createDate")))
                .getContent();
        List<Product> products = productRepository
                .findAll(PageRequest.of(0, ADMIN_LIST_LIMIT, Sort.by(Sort.Direction.DESC, "createDate")))
                .getContent();

        AdminDashboardAnalyticsBuilder.DashboardAnalyticsSnapshot analytics =
                analyticsBuilder.buildSnapshot(recentOrderList, products, LOW_STOCK_THRESHOLD, LocalDate.now());

        List<AdminDashboardResponse.RecentOrderSummary> recentSummaries = recentOrderList.stream()
                .limit(DASHBOARD_RECENT_ORDER_LIMIT)
                .map(itemMapper::toRecentOrderSummary)
                .toList();

        BigDecimal netRev = orderRepository.sumNetRevenue();
        BigDecimal totalRev = orderRepository.sumTotalRevenue();

        return new AdminDashboardResponse(
                productRepository.count(),
                categoryRepository.count(),
                orderRepository.count(),
                productRepository.countLowStockProducts(LOW_STOCK_THRESHOLD),
                analytics.totalStockCount(),
                analytics.pendingOrdersCount(),
                totalRev,
                netRev != null ? netRev : totalRev,
                analytics.series7d().labels(),
                analytics.series7d().revenues(),
                analytics.ordersByStatus(),
                analytics.topSellingProducts(),
                recentSummaries,
                analytics.lowStockAlerts(),
                analytics.revenueSeries(),
                analytics.locationSales()
        );
    }
}
