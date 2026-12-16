package vn.demo.nike.features.export.core;

import com.lowagie.text.Document;
import com.lowagie.text.PageSize;
import com.lowagie.text.pdf.PdfWriter;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import vn.demo.nike.features.order.entity.Order;

import java.io.ByteArrayOutputStream;

/**
 * Generates branded Nike Direct Vietnam PDF order confirmation receipts
 * with embedded Be Vietnam Pro TrueType fonts for full Vietnamese UTF-8 support.
 */
@Slf4j
@Service
public class OrderReceiptPdfService {

    private final OrderReceiptPdfLayout pdfLayout;

    @Autowired
    public OrderReceiptPdfService(OrderReceiptPdfLayout pdfLayout) {
        this.pdfLayout = pdfLayout;
    }

    public OrderReceiptPdfService() {
        this(new OrderReceiptPdfLayout(new OrderReceiptFormatter()));
    }

    public byte[] generateReceiptPdf(Order order) {
        try (ByteArrayOutputStream baos = new ByteArrayOutputStream()) {
            Document document = new Document(PageSize.A4, 36, 36, 36, 36);
            PdfWriter.getInstance(document, baos);
            document.open();

            OrderReceiptPdfLayout.ReceiptFonts fonts = pdfLayout.loadFonts();

            document.add(pdfLayout.buildHeaderBanner(order, fonts));
            document.add(pdfLayout.buildCustomerAndShippingGrid(order, fonts));
            document.add(pdfLayout.buildItemsHeading(fonts));
            document.add(pdfLayout.buildItemsTable(order, fonts));
            document.add(pdfLayout.buildTotalsSection(order, fonts));
            document.add(pdfLayout.buildFooter(fonts));

            document.close();
            return baos.toByteArray();
        } catch (Exception e) {
            log.error("Failed to generate order receipt PDF for orderId={}", order.getId(), e);
            throw new IllegalStateException("Không thể tạo biên nhận PDF cho đơn hàng.", e);
        }
    }

    public static String formatOrderCode(Long orderId) {
        return OrderReceiptFormatter.formatOrderCode(orderId);
    }
}
