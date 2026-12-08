package vn.demo.nike.features.export.controller;

import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import vn.demo.nike.features.export.core.OrderReceiptPdfService;
import vn.demo.nike.features.order.entity.Order;
import vn.demo.nike.features.order.exception.OrderIdAndUserIdNotFoundException;
import vn.demo.nike.features.order.repository.OrderRepository;
import vn.demo.nike.features.user.request.CurrentUserProvider;

import java.util.Set;

/**
 * Generates and downloads branded Vietnamese PDF order confirmation receipts.
 * Enforces strict ownership (IDOR) for customers while allowing staff roles (ADMIN, MANAGER, SUPPORT).
 */
@RestController
@RequiredArgsConstructor
@RequestMapping("/api/orders")
public class OrderReceiptController {

    private static final Set<String> STAFF_ROLES = Set.of("ROLE_ADMIN", "ROLE_MANAGER", "ROLE_SUPPORT");

    private final OrderRepository orderRepository;
    private final CurrentUserProvider currentUserProvider;
    private final OrderReceiptPdfService orderReceiptPdfService;

    @GetMapping(value = "/{orderId}/receipt.pdf", produces = MediaType.APPLICATION_PDF_VALUE)
    public ResponseEntity<byte[]> downloadReceiptPdf(
            @PathVariable Long orderId,
            Authentication authentication
    ) {
        Order order = orderRepository.findWithDetailsById(orderId)
                .orElseThrow(() -> new OrderIdAndUserIdNotFoundException("Không tìm thấy đơn hàng #" + orderId));

        boolean isStaff = authentication != null && authentication.getAuthorities().stream()
                .map(GrantedAuthority::getAuthority)
                .anyMatch(STAFF_ROLES::contains);

        if (!isStaff) {
            Long currentUserId = currentUserProvider.getCurrentUserId();
            Long ownerId = order.getUser() != null ? order.getUser().getId() : null;
            if (currentUserId == null || !currentUserId.equals(ownerId)) {
                throw new AccessDeniedException("Bạn không có quyền truy cập biên nhận của đơn hàng này.");
            }
        }

        byte[] pdfBytes = orderReceiptPdfService.generateReceiptPdf(order);
        String filename = String.format("nike-direct-order-%06d.pdf", order.getId());

        return ResponseEntity.ok()
                .contentType(MediaType.APPLICATION_PDF)
                .header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=\"" + filename + "\"")
                .header(HttpHeaders.CACHE_CONTROL, "no-store, no-cache, must-revalidate")
                .header("X-Content-Type-Options", "nosniff")
                .body(pdfBytes);
    }
}
