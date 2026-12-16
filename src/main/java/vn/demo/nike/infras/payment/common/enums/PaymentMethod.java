package vn.demo.nike.infras.payment.common.enums;

public enum PaymentMethod {
    COD(false, false, "COD", "COD", "Thanh toán khi nhận hàng (COD)"),
    VNPAY(true, false, "VNPay", "VNPay", "Cổng thanh toán VNPay"),
    SEPAY(true, false, "SePay", "SePay VietQR", "Cổng thanh toán SePay"),
    CARD(false, true, "Thẻ tín dụng / Ghi nợ", "Thẻ tín dụng / Ghi nợ", "Thẻ tín dụng / Ghi nợ"),
    PAYPAL(false, true, "PayPal", "PayPal", "PayPal");

    private final boolean requiresOnlinePayment;
    private final boolean underMaintenance;
    private final String customerLabel;
    private final String providerDisplayLabel;
    private final String adminLabel;

    PaymentMethod(boolean requiresOnlinePayment,
                  boolean underMaintenance,
                  String customerLabel,
                  String providerDisplayLabel,
                  String adminLabel) {
        this.requiresOnlinePayment = requiresOnlinePayment;
        this.underMaintenance = underMaintenance;
        this.customerLabel = customerLabel;
        this.providerDisplayLabel = providerDisplayLabel;
        this.adminLabel = adminLabel;
    }

    public boolean requiresOnlinePayment() {
        return requiresOnlinePayment;
    }

    public boolean finalizesImmediatelyAtCheckout() {
        return !requiresOnlinePayment;
    }

    public boolean isUnderMaintenance() {
        return underMaintenance;
    }

    public String getCustomerLabel() {
        return customerLabel;
    }

    public String getProviderDisplayLabel() {
        return providerDisplayLabel;
    }

    public String getAdminLabel() {
        return adminLabel;
    }
}
