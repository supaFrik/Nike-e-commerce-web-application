package vn.demo.nike.features.ai.mcp;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.AddToCartToolRequest;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.AdminOrdersQueryRequest;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.AdminOrdersQueryResult;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.BestSellersQueryRequest;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.BestSellersQueryResult;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.CheckStockRequest;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.CouponValidationDto;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.Customer360Dto;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.CustomerSummaryRequest;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.CustomerSummaryResult;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.LowStockQueryRequest;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.LowStockQueryResult;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.OrderSummaryDto;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.PaymentStatusDto;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.ProductDetailDto;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.ProductSummaryDto;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.SearchProductsRequest;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.ValidateCouponRequest;
import vn.demo.nike.features.catalog.cart.dto.response.AddToCartResponse;
import vn.demo.nike.features.catalog.cart.service.CartService;
import vn.demo.nike.features.catalog.product.repository.ProductRepository;
import vn.demo.nike.features.coupon.repository.CouponRepository;
import vn.demo.nike.features.order.repository.OrderRepository;
import vn.demo.nike.features.user.repository.UserRepository;
import vn.demo.nike.infras.payment.common.repository.PaymentTransactionRepository;

import java.util.List;

@Service
public class AiMcpToolService {

    private final AiMcpCatalogToolHandler catalogToolHandler;
    private final AiMcpOrderToolHandler orderToolHandler;
    private final AiMcpAdminAnalyticsToolHandler adminAnalyticsToolHandler;

    @Autowired
    public AiMcpToolService(
            AiMcpCatalogToolHandler catalogToolHandler,
            AiMcpOrderToolHandler orderToolHandler,
            AiMcpAdminAnalyticsToolHandler adminAnalyticsToolHandler
    ) {
        this.catalogToolHandler = catalogToolHandler;
        this.orderToolHandler = orderToolHandler;
        this.adminAnalyticsToolHandler = adminAnalyticsToolHandler;
    }

    public AiMcpToolService(
            ProductRepository productRepository,
            OrderRepository orderRepository,
            PaymentTransactionRepository paymentTransactionRepository,
            CouponRepository couponRepository,
            UserRepository userRepository,
            CartService cartService
    ) {
        this(
                new AiMcpCatalogToolHandler(productRepository, couponRepository),
                new AiMcpOrderToolHandler(
                        orderRepository,
                        paymentTransactionRepository,
                        cartService,
                        new AiOrderOwnershipGuard(orderRepository)
                ),
                new AiMcpAdminAnalyticsToolHandler(orderRepository, productRepository, userRepository)
        );
    }

    @Transactional(readOnly = true)
    public List<ProductSummaryDto> searchProducts(SearchProductsRequest req) {
        return catalogToolHandler.searchProducts(req);
    }

    @Transactional(readOnly = true)
    public ProductDetailDto getProductDetail(Long productId) {
        return catalogToolHandler.getProductDetail(productId);
    }

    @Transactional(readOnly = true)
    public ProductDetailDto checkVariantStock(CheckStockRequest req) {
        return catalogToolHandler.checkVariantStock(req);
    }

    @Transactional(readOnly = true)
    public CouponValidationDto validateCoupon(ValidateCouponRequest req) {
        return catalogToolHandler.validateCoupon(req);
    }

    @Transactional(readOnly = true)
    public List<OrderSummaryDto> listMyOrders(Long callerUserId) {
        return orderToolHandler.listMyOrders(callerUserId);
    }

    @Transactional(readOnly = true)
    public OrderSummaryDto getOrderStatus(Long orderId, Long callerUserId, boolean isAdmin) {
        return orderToolHandler.getOrderStatus(orderId, callerUserId, isAdmin);
    }

    @Transactional(readOnly = true)
    public List<PaymentStatusDto> getPaymentStatus(Long orderId, Long callerUserId, boolean isAdmin) {
        return orderToolHandler.getPaymentStatus(orderId, callerUserId, isAdmin);
    }

    @Transactional(readOnly = true)
    public Customer360Dto getCustomer360(Long targetUserId) {
        return adminAnalyticsToolHandler.getCustomer360(targetUserId);
    }

    @Transactional
    public AddToCartResponse addToCart(AddToCartToolRequest req) {
        return orderToolHandler.addToCart(req);
    }

    @Transactional(readOnly = true)
    public AdminOrdersQueryResult queryAdminOrders(AdminOrdersQueryRequest req) {
        return adminAnalyticsToolHandler.queryAdminOrders(req);
    }

    @Transactional(readOnly = true)
    public LowStockQueryResult getLowStockProducts(LowStockQueryRequest req) {
        return adminAnalyticsToolHandler.getLowStockProducts(req);
    }

    @Transactional(readOnly = true)
    public BestSellersQueryResult getBestSellingProducts(BestSellersQueryRequest req) {
        return adminAnalyticsToolHandler.getBestSellingProducts(req);
    }

    @Transactional(readOnly = true)
    public CustomerSummaryResult getCustomerSummary(CustomerSummaryRequest req) {
        return adminAnalyticsToolHandler.getCustomerSummary(req);
    }
}
