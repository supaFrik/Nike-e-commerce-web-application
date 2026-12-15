package vn.demo.nike.features.export;

import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.CellType;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.junit.jupiter.api.Test;
import org.springframework.data.domain.Sort;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import vn.demo.nike.features.catalog.category.entity.Category;
import vn.demo.nike.features.catalog.product.entity.Product;
import vn.demo.nike.features.catalog.product.entity.ProductColor;
import vn.demo.nike.features.catalog.product.entity.ProductVariant;
import vn.demo.nike.features.catalog.product.enums.ProductStatus;
import vn.demo.nike.features.catalog.product.repository.ProductRepository;
import vn.demo.nike.features.export.controller.OrderReceiptController;
import vn.demo.nike.features.export.core.OrderReceiptPdfService;
import vn.demo.nike.features.export.core.SpreadsheetSanitizer;
import vn.demo.nike.features.export.service.AdminProductExportService;
import vn.demo.nike.features.order.entity.Order;
import vn.demo.nike.features.order.entity.OrderItem;
import vn.demo.nike.features.order.enums.OrderStatus;
import vn.demo.nike.features.order.enums.ShippingMethod;
import vn.demo.nike.features.order.repository.OrderRepository;
import vn.demo.nike.features.user.entity.User;
import vn.demo.nike.features.user.request.CurrentUserProvider;
import vn.demo.nike.infras.payment.common.enums.PaymentMethod;

import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.util.List;
import java.util.Optional;
import java.util.Set;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

class ExportCoreAndServicesTest {

    @Test
    void sanitizerNeutralizesFormulaPrefixes() {
        assertEquals("'=SUM(A1:A5)", SpreadsheetSanitizer.sanitize("=SUM(A1:A5)"));
        assertEquals("'+cmd|' /C calc'!A0", SpreadsheetSanitizer.sanitize("+cmd|' /C calc'!A0"));
        assertEquals("'-2+3", SpreadsheetSanitizer.sanitize("-2+3"));
        assertEquals("'@HYPERLINK(\"http://evil\")", SpreadsheetSanitizer.sanitize("@HYPERLINK(\"http://evil\")"));
        assertEquals("Giày chạy bộ Nike Pegasus", SpreadsheetSanitizer.sanitize("Giày chạy bộ Nike Pegasus"));
        assertEquals("", SpreadsheetSanitizer.sanitize(null));
    }

    @Test
    void productExportGeneratesTwoSheetsAndSanitizesCells() throws Exception {
        ProductRepository productRepository = mock(ProductRepository.class);

        Category cat = new Category();
        cat.setName("Nam");

        Product product = new Product();
        product.setId(101L);
        product.setName("=HYPERLINK(\"http://evil\") Nike Pegasus");
        product.setType("Running");
        product.setCategory(cat);
        product.setPrice(new BigDecimal("3500000"));
        product.setSalePrice(new BigDecimal("2800000"));
        product.setProductStatus(ProductStatus.ACTIVE);

        ProductColor color = new ProductColor();
        color.setColorName("Black/White");
        color.setHexCode("#111111");

        ProductVariant variant = new ProductVariant();
        variant.setSku("NK-PEG-42");
        variant.setSize("42");
        variant.setStock(15);
        variant.setActive(true);
        color.setVariants(List.of(variant));
        product.setColors(List.of(color));

        when(productRepository.findAll(any(Sort.class))).thenReturn(List.of(product));

        AdminProductExportService service = new AdminProductExportService(productRepository);
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        service.exportProductsXlsx("ALL", "ALL", "", Set.of(), out);

        try (XSSFWorkbook wb = new XSSFWorkbook(new ByteArrayInputStream(out.toByteArray()))) {
            assertEquals(2, wb.getNumberOfSheets());
            assertEquals("Tổng quan sản phẩm", wb.getSheetAt(0).getSheetName());
            assertEquals("Chi tiết biến thể SKU", wb.getSheetAt(1).getSheetName());

            Cell nameCell = wb.getSheetAt(0).getRow(1).getCell(1);
            assertEquals(CellType.STRING, nameCell.getCellType());
            assertTrue(nameCell.getStringCellValue().startsWith("'="));
            assertEquals(15.0, wb.getSheetAt(0).getRow(1).getCell(7).getNumericCellValue());

            assertEquals("NK-PEG-42", wb.getSheetAt(1).getRow(1).getCell(5).getStringCellValue());
        }
    }

    @Test
    void pdfReceiptGeneratesValidVietnamesePdfAndEnforcesIdor() {
        User owner = new User();
        owner.setId(10L);
        owner.setEmail("customer@nike.com");

        OrderItem item = OrderItem.builder()
                .productId(20430L)
                .productName("Nike Phantom 6 High Academy")
                .color("Multi-Colour/Black")
                .size("EU 42")
                .sku("IR2325-900-42")
                .quantity(1)
                .unitPrice(new BigDecimal("2223200"))
                .lineTotal(new BigDecimal("2223200"))
                .build();

        Order order = Order.builder()
                .user(owner)
                .orderStatus(OrderStatus.PROCESSING)
                .shippingMethod(ShippingMethod.STANDARD)
                .shippingRecipientName("Nguyễn Văn A")
                .shippingPhone("0901234567")
                .shippingLine1("123 Lê Lợi, Quận 1")
                .shippingCity("TP. Hồ Chí Minh")
                .shippingCountry("Việt Nam")
                .subtotal(new BigDecimal("2223200"))
                .shippingCost(BigDecimal.ZERO)
                .discount(BigDecimal.ZERO)
                .total(new BigDecimal("2223200"))
                .paymentMethod(PaymentMethod.COD)
                .items(List.of(item))
                .build();
        order.setId(2L);

        OrderReceiptPdfService pdfService = new OrderReceiptPdfService();
        byte[] pdf = pdfService.generateReceiptPdf(order);
        assertTrue(pdf.length > 5000, "PDF should contain embedded Vietnamese TTF fonts");
        assertEquals("%PDF-", new String(pdf, 0, 5, StandardCharsets.US_ASCII));

        // Verify IDOR enforcement on OrderReceiptController
        OrderRepository orderRepository = mock(OrderRepository.class);
        CurrentUserProvider currentUserProvider = mock(CurrentUserProvider.class);
        when(orderRepository.findWithDetailsById(2L)).thenReturn(Optional.of(order));

        OrderReceiptController controller = new OrderReceiptController(orderRepository, currentUserProvider, pdfService);

        // Other customer -> 403 AccessDeniedException
        when(currentUserProvider.getCurrentUserId()).thenReturn(99L);
        var customerAuth = new UsernamePasswordAuthenticationToken(
                "other@nike.com", "pw", List.of(new SimpleGrantedAuthority("ROLE_USER")));
        assertThrows(AccessDeniedException.class, () -> controller.downloadReceiptPdf(2L, customerAuth));

        // Owner -> 200 OK PDF
        when(currentUserProvider.getCurrentUserId()).thenReturn(10L);
        ResponseEntity<byte[]> ownerResp = controller.downloadReceiptPdf(2L, customerAuth);
        assertEquals(200, ownerResp.getStatusCode().value());
        assertNotNull(ownerResp.getBody());

        // Staff (ADMIN) -> 200 OK PDF even if not owner
        when(currentUserProvider.getCurrentUserId()).thenReturn(1L);
        var adminAuth = new UsernamePasswordAuthenticationToken(
                "admin@nike.com", "pw", List.of(new SimpleGrantedAuthority("ROLE_ADMIN")));
        ResponseEntity<byte[]> adminResp = controller.downloadReceiptPdf(2L, adminAuth);
        assertEquals(200, adminResp.getStatusCode().value());
    }
}
