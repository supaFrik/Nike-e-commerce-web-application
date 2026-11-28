package vn.demo.nike.features.catalog.review.exception;

public class ProductStylePostNotFoundException extends RuntimeException {
    public ProductStylePostNotFoundException(Long productId) {
        super("Post not found!");
    }
}
