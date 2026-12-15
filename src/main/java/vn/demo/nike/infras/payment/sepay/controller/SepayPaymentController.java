package vn.demo.nike.infras.payment.sepay.controller;

import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import vn.demo.nike.infras.payment.sepay.config.SepayProperties;
import vn.demo.nike.infras.payment.sepay.dto.SepayQrResponse;
import vn.demo.nike.infras.payment.sepay.dto.SepayStatusResponse;
import vn.demo.nike.infras.payment.sepay.service.SepayPaymentService;

import java.util.Map;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/payments/sepay/orders")
public class SepayPaymentController {
    private final SepayPaymentService sepayPaymentService;
    private final SepayProperties sepayProperties;

    @GetMapping("/{orderId}/qr")
    public ResponseEntity<SepayQrResponse> getQr(@PathVariable Long orderId) {
        SepayQrResponse response = sepayPaymentService.getQr(orderId);
        return ResponseEntity.ok(response);
    }

    @PatchMapping("/{orderId}/shipping")
    public ResponseEntity<SepayQrResponse> updateShipping(@PathVariable Long orderId,
                                                          @RequestBody Map<String, String> body) {
        String shippingMethod = body != null ? body.get("shippingMethod") : null;
        return ResponseEntity.ok(sepayPaymentService.updateShippingAndRefreshQr(orderId, shippingMethod));
    }

    @GetMapping("/{orderId}/status")
    public ResponseEntity<SepayStatusResponse> getStatus(@PathVariable Long orderId) {
        SepayStatusResponse status = sepayPaymentService.getStatus(orderId);
        return ResponseEntity.ok(status);
    }

    @PostMapping("/{orderId}/demo-confirm")
    public ResponseEntity<Map<String, Boolean>> demoConfirm(@PathVariable Long orderId) {
        if (!sepayProperties.isDemoMode()) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).body(Map.of("success", false));
        }
        boolean success = sepayPaymentService.demoConfirmPayment(orderId);
        return ResponseEntity.ok(Map.of("success", success));
    }
}
