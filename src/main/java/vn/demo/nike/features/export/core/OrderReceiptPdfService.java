package vn.demo.nike.features.export.core;

import com.lowagie.text.*;
import com.lowagie.text.Font;
import com.lowagie.text.pdf.*;
import lombok.extern.slf4j.Slf4j;
import org.springframework.core.io.ClassPathResource;
import org.springframework.stereotype.Service;
import vn.demo.nike.features.order.entity.Order;
import vn.demo.nike.features.order.entity.OrderItem;
import vn.demo.nike.features.order.service.OrderDisplayFormatter;

import java.awt.Color;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.math.BigDecimal;
import java.text.DecimalFormat;
import java.text.DecimalFormatSymbols;
import java.time.format.DateTimeFormatter;
import java.util.Locale;

/**
 * Generates branded Nike Direct Vietnam PDF order confirmation receipts
 * with embedded Be Vietnam Pro TrueType fonts for full Vietnamese UTF-8 support.
 */
@Slf4j
@Service
public class OrderReceiptPdfService {

    private static final DateTimeFormatter DATE_FORMATTER = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");
    private static final Color INK_DARK = new Color(17, 17, 17);
    private static final Color INK_MUTED = new Color(113, 113, 122);
    private static final Color BORDER_LIGHT = new Color(228, 228, 231);
    private static final Color SURFACE_SUBTLE = new Color(244, 244, 245);

    public byte[] generateReceiptPdf(Order order) {
        try (ByteArrayOutputStream baos = new ByteArrayOutputStream()) {
            Document document = new Document(PageSize.A4, 36, 36, 36, 36);
            PdfWriter.getInstance(document, baos);
            document.open();

            BaseFont regularBase = loadFont("fonts/BeVietnamPro-Regular.ttf");
            BaseFont boldBase = loadFont("fonts/BeVietnamPro-Bold.ttf");

            Font brandFont = new Font(boldBase, 16, Font.NORMAL, Color.WHITE);
            Font brandSubFont = new Font(regularBase, 9, Font.NORMAL, new Color(212, 212, 216));
            Font sectionTitleFont = new Font(boldBase, 10, Font.NORMAL, INK_DARK);
            Font labelFont = new Font(boldBase, 8.5f, Font.NORMAL, INK_MUTED);
            Font valueFont = new Font(regularBase, 9.5f, Font.NORMAL, INK_DARK);
            Font valueBoldFont = new Font(boldBase, 9.5f, Font.NORMAL, INK_DARK);
            Font tableHeaderFont = new Font(boldBase, 8.5f, Font.NORMAL, Color.WHITE);
            Font tableCellFont = new Font(regularBase, 8.8f, Font.NORMAL, INK_DARK);
            Font tableMutedFont = new Font(regularBase, 8f, Font.NORMAL, INK_MUTED);
            Font totalLabelFont = new Font(boldBase, 11, Font.NORMAL, INK_DARK);
            Font footerFont = new Font(regularBase, 8, Font.NORMAL, INK_MUTED);

            String orderCode = formatOrderCode(order.getId());
            String createdDate = order.getCreateDate() != null
                    ? order.getCreateDate().format(DATE_FORMATTER)
                    : "";
            String statusLabel = OrderDisplayFormatter.formatAdminOrderStatus(order.getOrderStatus());
            String paymentLabel = order.getPaymentMethod() != null ? order.getPaymentMethod().name() : "COD";

            // 1. Dark Brand Header Banner
            PdfPTable banner = new PdfPTable(new float[]{3f, 2f});
            banner.setWidthPercentage(100);
            banner.setSpacingAfter(16f);

            PdfPCell leftBanner = new PdfPCell();
            leftBanner.setBackgroundColor(INK_DARK);
            leftBanner.setBorder(Rectangle.NO_BORDER);
            leftBanner.setPadding(16f);
            Paragraph brandP = new Paragraph("NIKE DIRECT VIETNAM", brandFont);
            Paragraph docTitleP = new Paragraph("XÁC NHẬN ĐƠN HÀNG & BIÊN NHẬN ĐIỆN TỬ", brandSubFont);
            docTitleP.setSpacingBefore(4f);
            leftBanner.addElement(brandP);
            leftBanner.addElement(docTitleP);

            PdfPCell rightBanner = new PdfPCell();
            rightBanner.setBackgroundColor(INK_DARK);
            rightBanner.setBorder(Rectangle.NO_BORDER);
            rightBanner.setPadding(16f);
            rightBanner.setHorizontalAlignment(Element.ALIGN_RIGHT);
            Paragraph codeP = new Paragraph("MÃ ĐƠN: " + orderCode, new Font(boldBase, 12, Font.NORMAL, Color.WHITE));
            codeP.setAlignment(Element.ALIGN_RIGHT);
            Paragraph dateP = new Paragraph("Ngày đặt: " + createdDate, brandSubFont);
            dateP.setAlignment(Element.ALIGN_RIGHT);
            dateP.setSpacingBefore(4f);
            Paragraph statusP = new Paragraph("Trạng thái: " + statusLabel, brandSubFont);
            statusP.setAlignment(Element.ALIGN_RIGHT);
            statusP.setSpacingBefore(2f);
            rightBanner.addElement(codeP);
            rightBanner.addElement(dateP);
            rightBanner.addElement(statusP);

            banner.addCell(leftBanner);
            banner.addCell(rightBanner);
            document.add(banner);

            // 2. Customer & Shipping Info Cards
            PdfPTable infoGrid = new PdfPTable(new float[]{1.2f, 1f});
            infoGrid.setWidthPercentage(100);
            infoGrid.setSpacingAfter(16f);

            PdfPCell shipCell = new PdfPCell();
            shipCell.setBorderColor(BORDER_LIGHT);
            shipCell.setPadding(12f);
            shipCell.addElement(new Paragraph("THÔNG TIN GIAO HÀNG", sectionTitleFont));
            addKeyValue(shipCell, "Người nhận:", safe(order.getShippingRecipientName()), labelFont, valueBoldFont);
            addKeyValue(shipCell, "Điện thoại:", safe(order.getShippingPhone()), labelFont, valueFont);
            if (order.getUser() != null && order.getUser().getEmail() != null) {
                addKeyValue(shipCell, "Email:", order.getUser().getEmail(), labelFont, valueFont);
            }
            addKeyValue(shipCell, "Địa chỉ:", buildAddress(order), labelFont, valueFont);

            PdfPCell payCell = new PdfPCell();
            payCell.setBorderColor(BORDER_LIGHT);
            payCell.setPadding(12f);
            payCell.addElement(new Paragraph("THANH TOÁN & VẬN CHUYỂN", sectionTitleFont));
            addKeyValue(payCell, "Phương thức thanh toán:", paymentLabel, labelFont, valueBoldFont);
            addKeyValue(payCell, "Hình thức giao hàng:",
                    order.getShippingMethod() != null ? order.getShippingMethod().name() : "STANDARD",
                    labelFont, valueFont);
            if (order.getCouponCode() != null && !order.getCouponCode().isBlank()) {
                addKeyValue(payCell, "Mã ưu đãi:", order.getCouponCode(), labelFont, valueBoldFont);
            }
            if (order.getTrackingNumber() != null && !order.getTrackingNumber().isBlank()) {
                addKeyValue(payCell, "Mã vận đơn:", order.getTrackingNumber(), labelFont, valueFont);
            }

            infoGrid.addCell(shipCell);
            infoGrid.addCell(payCell);
            document.add(infoGrid);

            // 3. Itemized Products Table
            Paragraph itemsHeading = new Paragraph("CHI TIẾT SẢN PHẨM", sectionTitleFont);
            itemsHeading.setSpacingAfter(6f);
            document.add(itemsHeading);

            PdfPTable itemsTable = new PdfPTable(new float[]{3.4f, 1.8f, 0.7f, 1.3f, 1.4f});
            itemsTable.setWidthPercentage(100);
            itemsTable.setSpacingAfter(14f);

            addTableHeader(itemsTable, "Sản phẩm", tableHeaderFont, Element.ALIGN_LEFT);
            addTableHeader(itemsTable, "Phân loại / SKU", tableHeaderFont, Element.ALIGN_LEFT);
            addTableHeader(itemsTable, "SL", tableHeaderFont, Element.ALIGN_CENTER);
            addTableHeader(itemsTable, "Đơn giá", tableHeaderFont, Element.ALIGN_RIGHT);
            addTableHeader(itemsTable, "Thành tiền", tableHeaderFont, Element.ALIGN_RIGHT);

            boolean alternate = false;
            if (order.getItems() != null) {
                for (OrderItem item : order.getItems()) {
                    Color rowBg = alternate ? SURFACE_SUBTLE : Color.WHITE;
                    alternate = !alternate;

                    PdfPCell nameCell = createBodyCell(rowBg, Element.ALIGN_LEFT);
                    nameCell.addElement(new Paragraph(safe(item.getProductName()), tableCellFont));
                    itemsTable.addCell(nameCell);

                    PdfPCell metaCell = createBodyCell(rowBg, Element.ALIGN_LEFT);
                    String colorSize = String.format("%s · Size %s", safe(item.getColor()), safe(item.getSize()));
                    metaCell.addElement(new Paragraph(colorSize, tableCellFont));
                    if (item.getSku() != null && !item.getSku().isBlank()) {
                        metaCell.addElement(new Paragraph("SKU: " + item.getSku(), tableMutedFont));
                    }
                    itemsTable.addCell(metaCell);

                    PdfPCell qtyCell = createBodyCell(rowBg, Element.ALIGN_CENTER);
                    qtyCell.setPhrase(new Phrase(String.valueOf(item.getQuantity() != null ? item.getQuantity() : 0), tableCellFont));
                    itemsTable.addCell(qtyCell);

                    PdfPCell priceCell = createBodyCell(rowBg, Element.ALIGN_RIGHT);
                    priceCell.setPhrase(new Phrase(formatVnd(item.getUnitPrice()), tableCellFont));
                    itemsTable.addCell(priceCell);

                    PdfPCell totalCell = createBodyCell(rowBg, Element.ALIGN_RIGHT);
                    totalCell.setPhrase(new Phrase(formatVnd(item.getLineTotal()), valueBoldFont));
                    itemsTable.addCell(totalCell);
                }
            }
            document.add(itemsTable);

            // 4. Totals Summary Box (right-aligned)
            PdfPTable totalsWrapper = new PdfPTable(new float[]{1.2f, 1.3f});
            totalsWrapper.setWidthPercentage(100);
            totalsWrapper.setSpacingAfter(20f);

            PdfPCell noteCell = new PdfPCell();
            noteCell.setBorder(Rectangle.NO_BORDER);
            noteCell.setPaddingRight(16f);
            Paragraph policyTitle = new Paragraph("CHÍNH SÁCH ĐỔI TRẢ & HỖ TRỢ", sectionTitleFont);
            Paragraph policyBody = new Paragraph(
                    "Thành viên Nike Direct được hỗ trợ đổi/trả hàng trong vòng 30 ngày kể từ ngày nhận hàng "
                            + "(sản phẩm còn nguyên tem mác, chưa qua sử dụng). Vui lòng giữ biên nhận này khi cần đối soát.",
                    footerFont
            );
            policyBody.setSpacingBefore(4f);
            noteCell.addElement(policyTitle);
            noteCell.addElement(policyBody);
            totalsWrapper.addCell(noteCell);

            PdfPTable totalsTable = new PdfPTable(new float[]{1.2f, 1f});
            totalsTable.setWidthPercentage(100);
            addTotalRow(totalsTable, "Tạm tính", formatVnd(order.getSubtotal()), valueFont, valueFont, false);
            if (order.getDiscount() != null && order.getDiscount().compareTo(BigDecimal.ZERO) > 0) {
                addTotalRow(totalsTable, "Giảm giá", "-" + formatVnd(order.getDiscount()), valueFont, valueFont, false);
            }
            addTotalRow(totalsTable, "Phí vận chuyển",
                    (order.getShippingCost() == null || order.getShippingCost().compareTo(BigDecimal.ZERO) == 0)
                            ? "Miễn phí"
                            : formatVnd(order.getShippingCost()),
                    valueFont, valueFont, false);
            addTotalRow(totalsTable, "TỔNG THANH TOÁN", formatVnd(order.getTotal()), totalLabelFont, totalLabelFont, true);

            PdfPCell totalsContainer = new PdfPCell(totalsTable);
            totalsContainer.setBorderColor(BORDER_LIGHT);
            totalsContainer.setPadding(10f);
            totalsWrapper.addCell(totalsContainer);
            document.add(totalsWrapper);

            // 5. Footer
            Paragraph footer = new Paragraph(
                    "Cảm ơn quý khách đã mua sắm tại Nike Direct Vietnam · Biên nhận điện tử hợp lệ được xuất tự động từ hệ thống.",
                    footerFont
            );
            footer.setAlignment(Element.ALIGN_CENTER);
            document.add(footer);

            document.close();
            return baos.toByteArray();
        } catch (Exception e) {
            log.error("Failed to generate order receipt PDF for orderId={}", order.getId(), e);
            throw new IllegalStateException("Không thể tạo biên nhận PDF cho đơn hàng.", e);
        }
    }

    public static String formatOrderCode(Long orderId) {
        return orderId != null ? String.format("#NK-%06d", orderId) : "#NK-000000";
    }

    private BaseFont loadFont(String classpathLocation) throws IOException {
        ClassPathResource resource = new ClassPathResource(classpathLocation);
        try (InputStream is = resource.getInputStream()) {
            byte[] fontBytes = is.readAllBytes();
            return BaseFont.createFont(classpathLocation, BaseFont.IDENTITY_H, BaseFont.EMBEDDED, true, fontBytes, null);
        }
    }

    private void addKeyValue(PdfPCell container, String label, String value, Font labelFont, Font valueFont) {
        Paragraph p = new Paragraph();
        p.setSpacingBefore(4f);
        p.add(new Chunk(label + " ", labelFont));
        p.add(new Chunk(value, valueFont));
        container.addElement(p);
    }

    private void addTableHeader(PdfPTable table, String text, Font font, int align) {
        PdfPCell cell = new PdfPCell(new Phrase(text, font));
        cell.setBackgroundColor(INK_DARK);
        cell.setHorizontalAlignment(align);
        cell.setVerticalAlignment(Element.ALIGN_MIDDLE);
        cell.setPadding(8f);
        cell.setBorderColor(INK_DARK);
        table.addCell(cell);
    }

    private PdfPCell createBodyCell(Color bg, int align) {
        PdfPCell cell = new PdfPCell();
        cell.setBackgroundColor(bg);
        cell.setHorizontalAlignment(align);
        cell.setVerticalAlignment(Element.ALIGN_MIDDLE);
        cell.setPadding(7f);
        cell.setBorderColor(BORDER_LIGHT);
        return cell;
    }

    private void addTotalRow(PdfPTable table, String label, String value, Font labelFont, Font valueFont, boolean highlight) {
        PdfPCell lCell = new PdfPCell(new Phrase(label, labelFont));
        lCell.setBorder(highlight ? Rectangle.TOP : Rectangle.NO_BORDER);
        lCell.setBorderColor(BORDER_LIGHT);
        lCell.setPaddingTop(highlight ? 8f : 4f);
        lCell.setPaddingBottom(4f);

        PdfPCell vCell = new PdfPCell(new Phrase(value, valueFont));
        vCell.setBorder(highlight ? Rectangle.TOP : Rectangle.NO_BORDER);
        vCell.setBorderColor(BORDER_LIGHT);
        vCell.setHorizontalAlignment(Element.ALIGN_RIGHT);
        vCell.setPaddingTop(highlight ? 8f : 4f);
        vCell.setPaddingBottom(4f);

        table.addCell(lCell);
        table.addCell(vCell);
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

    private String formatVnd(BigDecimal amount) {
        BigDecimal safeAmount = amount != null ? amount : BigDecimal.ZERO;
        DecimalFormatSymbols symbols = new DecimalFormatSymbols(Locale.forLanguageTag("vi-VN"));
        symbols.setGroupingSeparator('.');
        DecimalFormat df = new DecimalFormat("#,##0", symbols);
        return df.format(safeAmount) + " ₫";
    }

    private String safe(String s) {
        return s != null ? s : "";
    }
}
