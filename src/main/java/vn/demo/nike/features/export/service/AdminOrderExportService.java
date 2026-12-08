package vn.demo.nike.features.export.service;

import lombok.RequiredArgsConstructor;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.xssf.streaming.SXSSFSheet;
import org.apache.poi.xssf.streaming.SXSSFWorkbook;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.demo.nike.features.export.core.ExcelWorkbookFactory;
import vn.demo.nike.features.export.core.OrderReceiptPdfService;
import vn.demo.nike.features.order.entity.Order;
import vn.demo.nike.features.order.entity.OrderItem;
import vn.demo.nike.features.order.repository.OrderRepository;
import vn.demo.nike.features.order.service.OrderDisplayFormatter;

import java.io.IOException;
import java.io.OutputStream;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Locale;
import java.util.Set;

@Service
@RequiredArgsConstructor
public class AdminOrderExportService {

    private static final DateTimeFormatter TS_FMT = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");

    private final OrderRepository orderRepository;

    @Transactional(readOnly = true)
    public void exportOrdersXlsx(
            String statusFilter,
            String searchQuery,
            Set<Long> selectedIds,
            OutputStream out
    ) throws IOException {
        List<Order> allOrders = (selectedIds != null && !selectedIds.isEmpty())
                ? orderRepository.findAllById(selectedIds)
                : orderRepository.findAll(Sort.by(Sort.Direction.DESC, "createDate"));

        List<Order> filtered = allOrders.stream()
                .filter(o -> matchesFilters(o, statusFilter, searchQuery, selectedIds))
                .toList();

        if (filtered.size() > ExcelWorkbookFactory.MAX_SYNC_ROWS) {
            throw new IllegalArgumentException(
                    "Vượt giới hạn xuất đồng bộ (" + ExcelWorkbookFactory.MAX_SYNC_ROWS
                            + " đơn hàng). Vui lòng thu hẹp bộ lọc."
            );
        }

        SXSSFWorkbook workbook = ExcelWorkbookFactory.createStreamingWorkbook();
        ExcelWorkbookFactory.Styles styles = ExcelWorkbookFactory.createStyles(workbook);

        SXSSFSheet orderSheet = ExcelWorkbookFactory.createSheetWithHeader(
                workbook,
                "Danh sách đơn hàng",
                new String[]{
                        "Mã đơn", "Ngày đặt", "Người nhận", "Email", "Số điện thoại",
                        "Địa chỉ giao hàng", "Thanh toán", "Trạng thái đơn",
                        "Tạm tính (VND)", "Giảm giá (VND)", "Phí ship (VND)", "Tổng cộng (VND)"
                },
                new int[]{14, 18, 22, 26, 16, 40, 14, 20, 18, 16, 16, 20},
                styles
        );

        SXSSFSheet itemSheet = ExcelWorkbookFactory.createSheetWithHeader(
                workbook,
                "Chi tiết dòng sản phẩm",
                new String[]{
                        "Mã đơn", "ID sản phẩm", "Tên sản phẩm", "Màu sắc",
                        "Kích cỡ", "SKU", "Số lượng", "Đơn giá (VND)", "Thành tiền (VND)"
                },
                new int[]{14, 12, 36, 18, 12, 26, 10, 18, 20},
                styles
        );

        int oRowIdx = 1;
        int iRowIdx = 1;

        for (Order order : filtered) {
            String orderCode = OrderReceiptPdfService.formatOrderCode(order.getId());
            String email = order.getUser() != null && order.getUser().getEmail() != null
                    ? order.getUser().getEmail() : "";

            Row oRow = orderSheet.createRow(oRowIdx++);
            ExcelWorkbookFactory.writeText(oRow, 0, orderCode, styles.text());
            ExcelWorkbookFactory.writeText(oRow, 1, order.getCreateDate() != null ? order.getCreateDate().format(TS_FMT) : "", styles.text());
            ExcelWorkbookFactory.writeText(oRow, 2, order.getShippingRecipientName(), styles.text());
            ExcelWorkbookFactory.writeText(oRow, 3, email, styles.text());
            ExcelWorkbookFactory.writeText(oRow, 4, order.getShippingPhone(), styles.text());
            ExcelWorkbookFactory.writeText(oRow, 5, buildAddress(order), styles.text());
            ExcelWorkbookFactory.writeText(oRow, 6, order.getPaymentMethod() != null ? order.getPaymentMethod().name() : "", styles.text());
            ExcelWorkbookFactory.writeText(oRow, 7, OrderDisplayFormatter.formatAdminOrderStatus(order.getOrderStatus()), styles.text());
            ExcelWorkbookFactory.writeCurrency(oRow, 8, order.getSubtotal(), styles.currency());
            ExcelWorkbookFactory.writeCurrency(oRow, 9, order.getDiscount(), styles.currency());
            ExcelWorkbookFactory.writeCurrency(oRow, 10, order.getShippingCost(), styles.currency());
            ExcelWorkbookFactory.writeCurrency(oRow, 11, order.getTotal(), styles.currency());

            if (order.getItems() != null) {
                for (OrderItem item : order.getItems()) {
                    Row iRow = itemSheet.createRow(iRowIdx++);
                    ExcelWorkbookFactory.writeText(iRow, 0, orderCode, styles.text());
                    ExcelWorkbookFactory.writeNumber(iRow, 1, item.getProductId(), styles.integer());
                    ExcelWorkbookFactory.writeText(iRow, 2, item.getProductName(), styles.text());
                    ExcelWorkbookFactory.writeText(iRow, 3, item.getColor(), styles.text());
                    ExcelWorkbookFactory.writeText(iRow, 4, item.getSize(), styles.text());
                    ExcelWorkbookFactory.writeText(iRow, 5, item.getSku(), styles.text());
                    ExcelWorkbookFactory.writeNumber(iRow, 6, item.getQuantity(), styles.integer());
                    ExcelWorkbookFactory.writeCurrency(iRow, 7, item.getUnitPrice(), styles.currency());
                    ExcelWorkbookFactory.writeCurrency(iRow, 8, item.getLineTotal(), styles.currency());
                }
            }
        }

        ExcelWorkbookFactory.writeAndDispose(workbook, out);
    }

    private boolean matchesFilters(Order order, String statusFilter, String searchQuery, Set<Long> selectedIds) {
        if (selectedIds != null && !selectedIds.isEmpty()) {
            return selectedIds.contains(order.getId());
        }
        if (statusFilter != null && !statusFilter.isBlank() && !"ALL".equalsIgnoreCase(statusFilter)) {
            String st = order.getOrderStatus() != null ? order.getOrderStatus().name() : "";
            if (!statusFilter.trim().equalsIgnoreCase(st)) {
                return false;
            }
        }
        if (searchQuery != null && !searchQuery.isBlank()) {
            String q = searchQuery.trim().toLowerCase(Locale.ROOT);
            String code = OrderReceiptPdfService.formatOrderCode(order.getId()).toLowerCase(Locale.ROOT);
            String idStr = String.valueOf(order.getId());
            String name = order.getShippingRecipientName() != null ? order.getShippingRecipientName().toLowerCase(Locale.ROOT) : "";
            String phone = order.getShippingPhone() != null ? order.getShippingPhone().toLowerCase(Locale.ROOT) : "";
            String email = order.getUser() != null && order.getUser().getEmail() != null
                    ? order.getUser().getEmail().toLowerCase(Locale.ROOT) : "";
            return code.contains(q) || idStr.contains(q) || name.contains(q) || phone.contains(q) || email.contains(q);
        }
        return true;
    }

    private String buildAddress(Order order) {
        StringBuilder sb = new StringBuilder();
        appendPart(sb, order.getShippingLine1());
        appendPart(sb, order.getShippingLine2());
        appendPart(sb, order.getShippingCity());
        appendPart(sb, order.getShippingProvince());
        appendPart(sb, order.getShippingCountry());
        return sb.toString();
    }

    private void appendPart(StringBuilder sb, String part) {
        if (part != null && !part.isBlank()) {
            if (!sb.isEmpty()) sb.append(", ");
            sb.append(part.trim());
        }
    }
}
