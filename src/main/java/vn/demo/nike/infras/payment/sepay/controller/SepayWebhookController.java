package vn.demo.nike.infras.payment.sepay.controller;

import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import vn.demo.nike.infras.payment.sepay.service.SepayWebhookService;

import java.util.Map;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/webhooks")
public class SepayWebhookController {

    private final SepayWebhookService sepayWebhookService;

    @PostMapping("/sepay")
    public ResponseEntity<Map<String, Boolean>> handleWebhook(
            @RequestBody String rawBody,
            @RequestHeader(value = "X-SePay-Timestamp", required = false) String timestamp,
            @RequestHeader(value = "X-SePay-Signature", required = false) String signature) {

        if (!sepayWebhookService.verifyHmac(rawBody, timestamp, signature)) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).build();
        }

        boolean verdict = sepayWebhookService.processWebhook(rawBody);
        return ResponseEntity.ok(Map.of("success", verdict));
    }
}
