package vn.demo.nike.features.catalog.product.enums;

public enum ProductStatus {
    ACTIVE("Mới ra mắt"),
    DRAFT("Sắp ra mắt"),
    FEW_LEFT("Còn ít hàng"),
    OUT_OF_STOCK("Hết hàng"),
    DISCONTINUED("Ngừng mở bán");

    private final String displayName;

    ProductStatus(String displayName) {
        this.displayName = displayName;
    }

    public String getDisplayName() {
        return displayName;
    }

    @Override
    public String toString() {
        return displayName;
    }
}
