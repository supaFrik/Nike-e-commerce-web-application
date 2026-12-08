package vn.demo.nike.features.export.service;

import lombok.RequiredArgsConstructor;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.xssf.streaming.SXSSFSheet;
import org.apache.poi.xssf.streaming.SXSSFWorkbook;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.demo.nike.features.catalog.product.entity.Product;
import vn.demo.nike.features.catalog.product.entity.ProductColor;
import vn.demo.nike.features.catalog.product.entity.ProductVariant;
import vn.demo.nike.features.catalog.product.repository.ProductRepository;
import vn.demo.nike.features.export.core.ExcelWorkbookFactory;

import java.io.IOException;
import java.io.OutputStream;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.*;

@Service
@RequiredArgsConstructor
public class AdminProductExportService {

    private static final int LOW_STOCK_THRESHOLD = 10;

    private final ProductRepository productRepository;

    @Transactional(readOnly = true)
    public void exportProductsXlsx(
            String statusFilter,
            String categoryFilter,
            String searchQuery,
            Set<Long> selectedIds,
            OutputStream out
    ) throws IOException {
        List<Product> allProducts = (selectedIds != null && !selectedIds.isEmpty())
                ? productRepository.findAllById(selectedIds)
                : productRepository.findAll(Sort.by(Sort.Direction.DESC, "createDate"));

        List<Product> filtered = allProducts.stream()
                .filter(p -> matchesFilters(p, statusFilter, categoryFilter, searchQuery, selectedIds))
                .toList();

        if (filtered.size() > ExcelWorkbookFactory.MAX_SYNC_ROWS) {
            throw new IllegalArgumentException(
                    "Vượt giới hạn xuất đồng bộ (" + ExcelWorkbookFactory.MAX_SYNC_ROWS
                            + " sản phẩm). Vui lòng thu hẹp bộ lọc."
            );
        }

        SXSSFWorkbook workbook = ExcelWorkbookFactory.createStreamingWorkbook();
        ExcelWorkbookFactory.Styles styles = ExcelWorkbookFactory.createStyles(workbook);

        SXSSFSheet summarySheet = ExcelWorkbookFactory.createSheetWithHeader(
                workbook,
                "Tổng quan sản phẩm",
                new String[]{
                        "ID", "Tên sản phẩm", "Danh mục", "Phân loại",
                        "Giá niêm yết (VND)", "Giá khuyến mãi (VND)", "Giảm giá (%)",
                        "Tổng tồn kho", "Trạng thái", "Số màu", "Số biến thể (SKU)"
                },
                new int[]{10, 38, 16, 20, 20, 20, 14, 14, 18, 10, 18},
                styles
        );

        SXSSFSheet variantSheet = ExcelWorkbookFactory.createSheetWithHeader(
                workbook,
                "Chi tiết biến thể SKU",
                new String[]{
                        "ID sản phẩm", "Tên sản phẩm", "Phối màu", "Mã màu (Hex)",
                        "Kích cỡ (Size)", "SKU", "Tồn kho", "Trạng thái bán"
                },
                new int[]{12, 36, 22, 14, 14, 28, 12, 16},
                styles
        );

        int summaryRowIdx = 1;
        int variantRowIdx = 1;

        for (Product product : filtered) {
            List<ProductColor> colors = product.getColors() != null ? product.getColors() : List.of();
            int totalStock = 0;
            int variantCount = 0;

            for (ProductColor color : colors) {
                List<ProductVariant> variants = color.getVariants() != null ? color.getVariants() : List.of();
                for (ProductVariant v : variants) {
                    int stock = v.getStock() != null ? v.getStock() : 0;
                    totalStock += stock;
                    variantCount++;

                    Row vRow = variantSheet.createRow(variantRowIdx++);
                    ExcelWorkbookFactory.writeNumber(vRow, 0, product.getId(), styles.integer());
                    ExcelWorkbookFactory.writeText(vRow, 1, product.getName(), styles.text());
                    ExcelWorkbookFactory.writeText(vRow, 2, color.getColorName(), styles.text());
                    ExcelWorkbookFactory.writeText(vRow, 3, color.getHexCode(), styles.text());
                    ExcelWorkbookFactory.writeText(vRow, 4, v.getSize(), styles.text());
                    ExcelWorkbookFactory.writeText(vRow, 5, v.getSku(), styles.text());
                    ExcelWorkbookFactory.writeNumber(vRow, 6, stock, styles.integer());
                    ExcelWorkbookFactory.writeText(vRow, 7, Boolean.FALSE.equals(v.getActive()) ? "Tạm ẩn" : "Đang bán", styles.text());
                }
            }

            BigDecimal price = product.getPrice() != null ? product.getPrice() : BigDecimal.ZERO;
            BigDecimal salePrice = product.getSalePrice();
            double discountPct = 0.0;
            if (salePrice != null && price.compareTo(BigDecimal.ZERO) > 0 && salePrice.compareTo(price) < 0) {
                discountPct = price.subtract(salePrice)
                        .multiply(BigDecimal.valueOf(100))
                        .divide(price, 1, RoundingMode.HALF_UP)
                        .doubleValue();
            }

            String categoryName = product.getCategory() != null ? product.getCategory().getName() : "";
            String statusLabel = formatStockStatus(totalStock, product);

            Row sRow = summarySheet.createRow(summaryRowIdx++);
            ExcelWorkbookFactory.writeNumber(sRow, 0, product.getId(), styles.integer());
            ExcelWorkbookFactory.writeText(sRow, 1, product.getName(), styles.text());
            ExcelWorkbookFactory.writeText(sRow, 2, categoryName, styles.text());
            ExcelWorkbookFactory.writeText(sRow, 3, product.getType(), styles.text());
            ExcelWorkbookFactory.writeCurrency(sRow, 4, price, styles.currency());
            ExcelWorkbookFactory.writeCurrency(sRow, 5, salePrice != null ? salePrice : BigDecimal.ZERO, styles.currency());
            ExcelWorkbookFactory.writeNumber(sRow, 6, discountPct, styles.percent());
            ExcelWorkbookFactory.writeNumber(sRow, 7, totalStock, styles.integer());
            ExcelWorkbookFactory.writeText(sRow, 8, statusLabel, styles.text());
            ExcelWorkbookFactory.writeNumber(sRow, 9, colors.size(), styles.integer());
            ExcelWorkbookFactory.writeNumber(sRow, 10, variantCount, styles.integer());
        }

        ExcelWorkbookFactory.writeAndDispose(workbook, out);
    }

    private boolean matchesFilters(
            Product product,
            String statusFilter,
            String categoryFilter,
            String searchQuery,
            Set<Long> selectedIds
    ) {
        if (selectedIds != null && !selectedIds.isEmpty()) {
            return selectedIds.contains(product.getId());
        }

        if (categoryFilter != null && !categoryFilter.isBlank() && !"ALL".equalsIgnoreCase(categoryFilter)) {
            String catName = product.getCategory() != null ? product.getCategory().getName() : "";
            if (!categoryFilter.equalsIgnoreCase(catName)) {
                return false;
            }
        }

        int totalStock = computeTotalStock(product);
        if (statusFilter != null && !statusFilter.isBlank() && !"ALL".equalsIgnoreCase(statusFilter)) {
            String st = statusFilter.trim().toUpperCase(Locale.ROOT);
            if ("OUT_OF_STOCK".equals(st) && totalStock > 0) return false;
            if ("LOW_STOCK".equals(st) && (totalStock == 0 || totalStock > LOW_STOCK_THRESHOLD)) return false;
            if ("ACTIVE".equals(st) && totalStock == 0) return false;
        }

        if (searchQuery != null && !searchQuery.isBlank()) {
            String q = searchQuery.trim().toLowerCase(Locale.ROOT);
            String name = product.getName() != null ? product.getName().toLowerCase(Locale.ROOT) : "";
            String cat = product.getCategory() != null && product.getCategory().getName() != null
                    ? product.getCategory().getName().toLowerCase(Locale.ROOT) : "";
            String type = product.getType() != null ? product.getType().toLowerCase(Locale.ROOT) : "";
            boolean skuMatch = false;
            if (product.getColors() != null) {
                for (ProductColor c : product.getColors()) {
                    if (c.getVariants() != null) {
                        for (ProductVariant v : c.getVariants()) {
                            if (v.getSku() != null && v.getSku().toLowerCase(Locale.ROOT).contains(q)) {
                                skuMatch = true;
                                break;
                            }
                        }
                    }
                    if (skuMatch) break;
                }
            }
            if (!name.contains(q) && !cat.contains(q) && !type.contains(q) && !skuMatch && !String.valueOf(product.getId()).contains(q)) {
                return false;
            }
        }
        return true;
    }

    private int computeTotalStock(Product product) {
        int total = 0;
        if (product.getColors() != null) {
            for (ProductColor c : product.getColors()) {
                if (c.getVariants() != null) {
                    for (ProductVariant v : c.getVariants()) {
                        if (v.getStock() != null) total += v.getStock();
                    }
                }
            }
        }
        return total;
    }

    private String formatStockStatus(int totalStock, Product product) {
        if (totalStock <= 0) return "Hết hàng";
        if (totalStock <= LOW_STOCK_THRESHOLD) return "Sắp hết hàng";
        return product.getProductStatus() != null ? product.getProductStatus().name() : "ACTIVE";
    }
}
