CREATE TABLE product_style_posts (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    create_date DATETIME(6) NULL,
    update_Date DATETIME(6) NULL,
    product_id BIGINT NOT NULL,
    user_id BIGINT NOT NULL,
    image_url VARCHAR(500) NOT NULL,
    cloudinary_public_id VARCHAR(255) NOT NULL,
    social_handle VARCHAR(100) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'PENDING',
    reviewed_at DATETIME(6) NULL,
    reviewed_by BIGINT NULL,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (product_id) REFERENCES products(id)
);

CREATE INDEX idx_style_posts_product_status ON product_style_posts (product_id, status);
CREATE INDEX idx_style_posts_product_created ON product_style_posts (status, create_date DESC);