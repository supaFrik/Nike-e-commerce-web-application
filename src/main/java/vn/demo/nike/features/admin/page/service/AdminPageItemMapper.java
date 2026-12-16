package vn.demo.nike.features.admin.page.service;

import org.springframework.stereotype.Component;
import vn.demo.nike.features.admin.page.dto.response.AdminCategoryListItemResponse;
import vn.demo.nike.features.admin.page.dto.response.AdminDashboardResponse;
import vn.demo.nike.features.admin.page.dto.response.AdminOrderListItemResponse;
import vn.demo.nike.features.admin.page.dto.response.AdminProductInventoryItemResponse;
import vn.demo.nike.features.catalog.category.entity.Category;
import vn.demo.nike.features.catalog.product.entity.Product;
import vn.demo.nike.features.catalog.product.entity.ProductColor;
import vn.demo.nike.features.catalog.product.entity.ProductVariant;
import vn.demo.nike.features.catalog.product.service.ProductImageSelector;
import vn.demo.nike.features.order.entity.Order;
import vn.demo.nike.features.order.enums.ShippingMethod;
import vn.demo.nike.features.order.service.OrderDisplayFormatter;

import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Locale;
import java.util.Objects;

@Component
public class AdminPageItemMapper {

    private static final DateTimeFormatter DATE_FORMATTER = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");

    public AdminProductInventoryItemResponse toInventoryItem(Product product) {
        List<ProductColor> sortedColors = ProductImageSelector.sortColors(product);
        String imageUrl = ProductImageSelector.resolveProductMainImage(product);

        int stock = sortedColors.stream()
                .flatMap(color -> color.getVariants().stream())
                .map(ProductVariant::getStock)
                .filter(Objects::nonNull)
                .reduce(0, Integer::sum);

        List<String> colorNames = sortedColors.stream()
                .map(ProductColor::getColorName)
                .toList();

        List<String> sizes = sortedColors.stream()
                .flatMap(color -> color.getVariants().stream())
                .map(ProductVariant::getSize)
                .distinct()
                .sorted()
                .toList();

        return new AdminProductInventoryItemResponse(
                product.getId(),
                product.getName(),
                product.getDescription(),
                product.getCategory() != null ? product.getCategory().getName() : "Chưa phân loại",
                OrderDisplayFormatter.formatProductStatus(product.getProductStatus()),
                imageUrl,
                product.getPrice(),
                product.getSalePrice(),
                stock,
                colorNames,
                sizes
        );
    }

    public AdminCategoryListItemResponse toCategoryItem(Category category) {
        return new AdminCategoryListItemResponse(
                category.getId(),
                category.getName(),
                category.getProducts() == null ? 0 : category.getProducts().size()
        );
    }

    public AdminOrderListItemResponse toOrderItem(Order order) {
        return new AdminOrderListItemResponse(
                order.getId(),
                order.getCreateDate() == null ? "" : DATE_FORMATTER.format(order.getCreateDate()),
                order.getUser() != null ? order.getUser().getUsername() : "Khách vãng lai",
                order.getShippingRecipientName(),
                order.getShippingPhone(),
                OrderDisplayFormatter.formatAdminOrderStatus(order.getOrderStatus()),
                order.getTotal(),
                toShippingLabel(order.getShippingMethod()),
                order.getItems() == null ? 0 : order.getItems().size(),
                buildDestinationLabel(order),
                order.getPaymentMethod() == null ? "Chưa xác định" : toPaymentLabel(order.getPaymentMethod().name())
        );
    }

    public AdminDashboardResponse.RecentOrderSummary toRecentOrderSummary(Order order) {
        String customerName = order.getShippingRecipientName() != null
                ? order.getShippingRecipientName()
                : (order.getUser() != null ? order.getUser().getUsername() : "Khách hàng");
        return new AdminDashboardResponse.RecentOrderSummary(
                order.getId(),
                customerName,
                OrderDisplayFormatter.formatAdminOrderStatus(order.getOrderStatus()),
                order.getTotal(),
                order.getCreateDate() != null ? order.getCreateDate().format(DATE_FORMATTER) : ""
        );
    }

    String buildDestinationLabel(Order order) {
        String city = order.getShippingCity() == null ? "" : order.getShippingCity().trim();
        String province = order.getShippingProvince() == null ? "" : order.getShippingProvince().trim();
        if (!city.isBlank() && !province.isBlank()) {
            return city + ", " + province;
        }
        return !city.isBlank() ? city : province;
    }

    String toShippingLabel(ShippingMethod method) {
        if (method == null) return "Tiêu chuẩn (3–5 ngày)";
        return switch (method) {
            case STANDARD -> "Tiêu chuẩn (3–5 ngày)";
            case EXPRESS -> "Hỏa tốc (1–2 ngày)";
            case PICKUP -> "Nhận tại cửa hàng";
        };
    }

    String toPaymentLabel(String paymentMethod) {
        return switch (paymentMethod.toUpperCase(Locale.ROOT)) {
            case "COD" -> "Thanh toán khi nhận hàng";
            case "VNPAY" -> "VNPay";
            default -> paymentMethod;
        };
    }
}
