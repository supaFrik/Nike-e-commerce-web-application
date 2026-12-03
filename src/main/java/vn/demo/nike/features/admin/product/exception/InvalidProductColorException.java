package vn.demo.nike.features.admin.product.exception;

public class InvalidProductColorException extends RuntimeException {
    public InvalidProductColorException(String message) {
        super("Invalid product color: " + message);
    }
}
