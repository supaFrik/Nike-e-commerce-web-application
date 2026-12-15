package vn.demo.nike.infras.payment.sepay.config;

import lombok.Getter;
import lombok.Setter;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.stereotype.Component;

@Getter
@Setter
@Component
@ConfigurationProperties(prefix = "payment.sepay")
public class SepayProperties {
    private String bankCode;
    private String accountNumber;
    private String paymentPrefix = "DH";
    private String webhookSecret;
    private boolean demoMode = false;
}
