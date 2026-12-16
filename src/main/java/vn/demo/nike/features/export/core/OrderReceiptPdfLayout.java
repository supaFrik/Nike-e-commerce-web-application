package vn.demo.nike.features.export.core;

import com.lowagie.text.Chunk;
import com.lowagie.text.Element;
import com.lowagie.text.Font;
import com.lowagie.text.Paragraph;
import com.lowagie.text.Phrase;
import com.lowagie.text.Rectangle;
import com.lowagie.text.pdf.BaseFont;
import com.lowagie.text.pdf.PdfPCell;
import com.lowagie.text.pdf.PdfPTable;
import lombok.RequiredArgsConstructor;
import org.springframework.core.io.ClassPathResource;
import org.springframework.stereotype.Component;
import vn.demo.nike.features.order.entity.Order;
import vn.demo.nike.features.order.entity.OrderItem;

import java.awt.Color;
import java.io.IOException;
import java.io.InputStream;
import java.math.BigDecimal;

@Component
@RequiredArgsConstructor
public class OrderReceiptPdfLayout {

    private static final Color INK_DARK = new Color(17, 17, 17);
    private static final Color INK_MUTED = new Color(113, 113, 122);
    private static final Color BORDER_LIGHT = new Color(228, 228, 231);
    private static final Color SURFACE_SUBTLE = new Color(244, 244, 245);
    private static final Color BRAND_SUB_COLOR = new Color(212, 212, 216);

    private final OrderReceiptFormatter formatter;

    public ReceiptFonts loadFonts() throws IOException {
        BaseFont regularBase = loadFont("fonts/BeVietnamPro-Regular.ttf");
        BaseFont boldBase = loadFont("fonts/BeVietnamPro-Bold.ttf");

        return new ReceiptFonts(
                new Font(boldBase, 16, Font.NORMAL, Color.WHITE),
                new Font(regularBase, 9, Font.NORMAL, BRAND_SUB_COLOR),
                new Font(boldBase, 12, Font.NORMAL, Color.WHITE),
                new Font(boldBase, 10, Font.NORMAL, INK_DARK),
                new Font(boldBase, 8.5f, Font.NORMAL, INK_MUTED),
                new Font(regularBase, 9.5f, Font.NORMAL, INK_DARK),
                new Font(boldBase, 9.5f, Font.NORMAL, INK_DARK),
                new Font(boldBase, 8.5f, Font.NORMAL, Color.WHITE),
                new Font(regularBase, 8.8f, Font.NORMAL, INK_DARK),
                new Font(regularBase, 8f, Font.NORMAL, INK_MUTED),
                new Font(boldBase, 11, Font.NORMAL, INK_DARK),
                new Font(regularBase, 8, Font.NORMAL, INK_MUTED)
        );
    }

    public PdfPTable buildHeaderBanner(Order order, ReceiptFonts fonts) {
        PdfPTable banner = new PdfPTable(new float[]{3f, 2f});
        banner.setWidthPercentage(100);
        banner.setSpacingAfter(16f);

        PdfPCell leftBanner = new PdfPCell();
        leftBanner.setBackgroundColor(INK_DARK);
        leftBanner.setBorder(Rectangle.NO_BORDER);
        leftBanner.setPadding(16f);
        Paragraph brandP = new Paragraph("NIKE DIRECT VIETNAM", fonts.brandFont());
        Paragraph docTitleP = new Paragraph("XÁC NHẬN ĐƠN HÀNG & BIÊN NHẬN ĐIỆN TỬ", fonts.brandSubFont());
        docTitleP.setSpacingBefore(4f);
        leftBanner.addElement(brandP);
        leftBanner.addElement(docTitleP);

        PdfPCell rightBanner = new PdfPCell();
        rightBanner.setBackgroundColor(INK_DARK);
        rightBanner.setBorder(Rectangle.NO_BORDER);
        rightBanner.setPadding(16f);
        rightBanner.setHorizontalAlignment(Element.ALIGN_RIGHT);
        Paragraph codeP = new Paragraph("MÃ ĐƠN: " + OrderReceiptFormatter.formatOrderCode(order.getId()), fonts.codeFont());
        codeP.setAlignment(Element.ALIGN_RIGHT);
        Paragraph dateP = new Paragraph("Ngày đặt: " + formatter.formatCreatedDate(order), fonts.brandSubFont());
        dateP.setAlignment(Element.ALIGN_RIGHT);
        dateP.setSpacingBefore(4f);
        Paragraph statusP = new Paragraph("Trạng thái: " + formatter.formatStatus(order), fonts.brandSubFont());
        statusP.setAlignment(Element.ALIGN_RIGHT);
        statusP.setSpacingBefore(2f);
        rightBanner.addElement(codeP);
        rightBanner.addElement(dateP);
        rightBanner.addElement(statusP);

        banner.addCell(leftBanner);
        banner.addCell(rightBanner);
        return banner;
    }

    public PdfPTable buildCustomerAndShippingGrid(Order order, ReceiptFonts fonts) {
        PdfPTable infoGrid = new PdfPTable(new float[]{1.2f, 1f});
        infoGrid.setWidthPercentage(100);
        infoGrid.setSpacingAfter(16f);

        PdfPCell shipCell = new PdfPCell();
        shipCell.setBorderColor(BORDER_LIGHT);
        shipCell.setPadding(12f);
        shipCell.addElement(new Paragraph("THÔNG TIN GIAO HÀNG", fonts.sectionTitleFont()));
        addKeyValue(shipCell, "Người nhận:", formatter.safe(order.getShippingRecipientName()), fonts.labelFont(), fonts.valueBoldFont());
        addKeyValue(shipCell, "Điện thoại:", formatter.safe(order.getShippingPhone()), fonts.labelFont(), fonts.valueFont());
        if (order.getUser() != null && order.getUser().getEmail() != null) {
            addKeyValue(shipCell, "Email:", order.getUser().getEmail(), fonts.labelFont(), fonts.valueFont());
        }
        addKeyValue(shipCell, "Địa chỉ:", formatter.formatAddress(order), fonts.labelFont(), fonts.valueFont());

        PdfPCell payCell = new PdfPCell();
        payCell.setBorderColor(BORDER_LIGHT);
        payCell.setPadding(12f);
        payCell.addElement(new Paragraph("THANH TOÁN & VẬN CHUYỂN", fonts.sectionTitleFont()));
        addKeyValue(payCell, "Phương thức thanh toán:", formatter.formatPaymentMethod(order), fonts.labelFont(), fonts.valueBoldFont());
        addKeyValue(payCell, "Hình thức giao hàng:", formatter.formatShippingMethod(order), fonts.labelFont(), fonts.valueFont());
        if (order.getCouponCode() != null && !order.getCouponCode().isBlank()) {
            addKeyValue(payCell, "Mã ưu đãi:", order.getCouponCode(), fonts.labelFont(), fonts.valueBoldFont());
        }
        if (order.getTrackingNumber() != null && !order.getTrackingNumber().isBlank()) {
            addKeyValue(payCell, "Mã vận đơn:", order.getTrackingNumber(), fonts.labelFont(), fonts.valueFont());
        }

        infoGrid.addCell(shipCell);
        infoGrid.addCell(payCell);
        return infoGrid;
    }

    public Paragraph buildItemsHeading(ReceiptFonts fonts) {
        Paragraph itemsHeading = new Paragraph("CHI TIẾT SẢN PHẨM", fonts.sectionTitleFont());
        itemsHeading.setSpacingAfter(6f);
        return itemsHeading;
    }

    public PdfPTable buildItemsTable(Order order, ReceiptFonts fonts) {
        PdfPTable itemsTable = new PdfPTable(new float[]{3.4f, 1.8f, 0.7f, 1.3f, 1.4f});
        itemsTable.setWidthPercentage(100);
        itemsTable.setSpacingAfter(14f);

        addTableHeader(itemsTable, "Sản phẩm", fonts.tableHeaderFont(), Element.ALIGN_LEFT);
        addTableHeader(itemsTable, "Phân loại / SKU", fonts.tableHeaderFont(), Element.ALIGN_LEFT);
        addTableHeader(itemsTable, "SL", fonts.tableHeaderFont(), Element.ALIGN_CENTER);
        addTableHeader(itemsTable, "Đơn giá", fonts.tableHeaderFont(), Element.ALIGN_RIGHT);
        addTableHeader(itemsTable, "Thành tiền", fonts.tableHeaderFont(), Element.ALIGN_RIGHT);

        boolean alternate = false;
        if (order.getItems() != null) {
            for (OrderItem item : order.getItems()) {
                Color rowBg = alternate ? SURFACE_SUBTLE : Color.WHITE;
                alternate = !alternate;

                PdfPCell nameCell = createBodyCell(rowBg, Element.ALIGN_LEFT);
                nameCell.addElement(new Paragraph(formatter.safe(item.getProductName()), fonts.tableCellFont()));
                itemsTable.addCell(nameCell);

                PdfPCell metaCell = createBodyCell(rowBg, Element.ALIGN_LEFT);
                metaCell.addElement(new Paragraph(formatter.formatColorSize(item), fonts.tableCellFont()));
                if (item.getSku() != null && !item.getSku().isBlank()) {
                    metaCell.addElement(new Paragraph("SKU: " + item.getSku(), fonts.tableMutedFont()));
                }
                itemsTable.addCell(metaCell);

                PdfPCell qtyCell = createBodyCell(rowBg, Element.ALIGN_CENTER);
                qtyCell.setPhrase(new Phrase(String.valueOf(item.getQuantity() != null ? item.getQuantity() : 0), fonts.tableCellFont()));
                itemsTable.addCell(qtyCell);

                PdfPCell priceCell = createBodyCell(rowBg, Element.ALIGN_RIGHT);
                priceCell.setPhrase(new Phrase(formatter.formatVnd(item.getUnitPrice()), fonts.tableCellFont()));
                itemsTable.addCell(priceCell);

                PdfPCell totalCell = createBodyCell(rowBg, Element.ALIGN_RIGHT);
                totalCell.setPhrase(new Phrase(formatter.formatVnd(item.getLineTotal()), fonts.valueBoldFont()));
                itemsTable.addCell(totalCell);
            }
        }
        return itemsTable;
    }

    public PdfPTable buildTotalsSection(Order order, ReceiptFonts fonts) {
        PdfPTable totalsWrapper = new PdfPTable(new float[]{1.2f, 1.3f});
        totalsWrapper.setWidthPercentage(100);
        totalsWrapper.setSpacingAfter(20f);

        PdfPCell noteCell = new PdfPCell();
        noteCell.setBorder(Rectangle.NO_BORDER);
        noteCell.setPaddingRight(16f);
        Paragraph policyTitle = new Paragraph("CHÍNH SÁCH ĐỔI TRẢ & HỖ TRỢ", fonts.sectionTitleFont());
        Paragraph policyBody = new Paragraph(
                "Thành viên Nike Direct được hỗ trợ đổi/trả hàng trong vòng 30 ngày kể từ ngày nhận hàng "
                        + "(sản phẩm còn nguyên tem mác, chưa qua sử dụng). Vui lòng giữ biên nhận này khi cần đối soát.",
                fonts.footerFont()
        );
        policyBody.setSpacingBefore(4f);
        noteCell.addElement(policyTitle);
        noteCell.addElement(policyBody);
        totalsWrapper.addCell(noteCell);

        PdfPTable totalsTable = new PdfPTable(new float[]{1.2f, 1f});
        totalsTable.setWidthPercentage(100);
        addTotalRow(totalsTable, "Tạm tính", formatter.formatVnd(order.getSubtotal()), fonts.valueFont(), fonts.valueFont(), false);
        if (order.getDiscount() != null && order.getDiscount().compareTo(BigDecimal.ZERO) > 0) {
            addTotalRow(totalsTable, "Giảm giá", "-" + formatter.formatVnd(order.getDiscount()), fonts.valueFont(), fonts.valueFont(), false);
        }
        addTotalRow(totalsTable, "Phí vận chuyển", formatter.formatShippingCost(order.getShippingCost()), fonts.valueFont(), fonts.valueFont(), false);
        addTotalRow(totalsTable, "TỔNG THANH TOÁN", formatter.formatVnd(order.getTotal()), fonts.totalLabelFont(), fonts.totalLabelFont(), true);

        PdfPCell totalsContainer = new PdfPCell(totalsTable);
        totalsContainer.setBorderColor(BORDER_LIGHT);
        totalsContainer.setPadding(10f);
        totalsWrapper.addCell(totalsContainer);
        return totalsWrapper;
    }

    public Paragraph buildFooter(ReceiptFonts fonts) {
        Paragraph footer = new Paragraph(
                "Cảm ơn quý khách đã mua sắm tại Nike Direct Vietnam · Biên nhận điện tử hợp lệ được xuất tự động từ hệ thống.",
                fonts.footerFont()
        );
        footer.setAlignment(Element.ALIGN_CENTER);
        return footer;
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

    public record ReceiptFonts(
            Font brandFont,
            Font brandSubFont,
            Font codeFont,
            Font sectionTitleFont,
            Font labelFont,
            Font valueFont,
            Font valueBoldFont,
            Font tableHeaderFont,
            Font tableCellFont,
            Font tableMutedFont,
            Font totalLabelFont,
            Font footerFont
    ) {}
}
