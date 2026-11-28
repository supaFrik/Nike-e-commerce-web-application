-- src/main/resources/db/migration/V11__admin_v2_hardening.sql
-- 1. Reconcile order_items snapshot column widths with product_variants / product_colors
ALTER TABLE order_items
    MODIFY COLUMN size VARCHAR(50) NULL,
    MODIFY COLUMN color VARCHAR(100) NULL;

-- 2. Module 1 & 2 & 6: Orders indexes, optimistic locking, fulfillment audit & coupon linkage
ALTER TABLE orders
    ADD COLUMN version BIGINT NOT NULL DEFAULT 0,
    ADD COLUMN coupon_id BIGINT NULL,
    ADD COLUMN coupon_code VARCHAR(50) NULL,
    ADD COLUMN tracking_number VARCHAR(100) NULL,
    ADD COLUMN carrier VARCHAR(60) NULL,
    ADD COLUMN cancel_reason VARCHAR(500) NULL,
    ADD COLUMN admin_note VARCHAR(500) NULL,
    ADD COLUMN status_updated_at DATETIME(6) NULL,
    ADD COLUMN status_updated_by BIGINT NULL,
    ADD CONSTRAINT fk_orders_coupon FOREIGN KEY (coupon_id) REFERENCES coupons (id) ON DELETE SET NULL,
    ADD CONSTRAINT fk_orders_status_updated_by FOREIGN KEY (status_updated_by) REFERENCES users (id) ON DELETE SET NULL;

CREATE INDEX idx_orders_create_date ON orders (create_date DESC);
CREATE INDEX idx_orders_status_create_date ON orders (order_status, create_date DESC);
CREATE INDEX idx_orders_user_status_created ON orders (user_id, order_status, create_date DESC);

-- 3. Module 3: Product catalog & matrix variant integrity
CREATE INDEX idx_products_create_date ON products (create_date DESC);

UPDATE product_variants SET stock = 0 WHERE stock IS NULL OR stock < 0;
UPDATE product_variants SET active = b'1' WHERE active IS NULL;
UPDATE product_variants SET size = 'ONE_SIZE' WHERE size IS NULL OR TRIM(size) = '';
UPDATE product_variants
SET sku = CONCAT('NIKE-AUTO-', id)
WHERE sku IS NULL OR TRIM(sku) = '';

ALTER TABLE product_variants
    ADD COLUMN version BIGINT NOT NULL DEFAULT 0,
    MODIFY COLUMN size VARCHAR(50) NOT NULL,
    MODIFY COLUMN sku VARCHAR(100) NOT NULL,
    MODIFY COLUMN stock INT NOT NULL DEFAULT 0,
    MODIFY COLUMN active BIT(1) NOT NULL DEFAULT b'1',
    ADD CONSTRAINT uk_product_variants_sku UNIQUE (sku),
    ADD CONSTRAINT chk_product_variants_stock_nonneg CHECK (stock >= 0);

-- 4. Module 4: Category uniqueness
ALTER TABLE category
    ADD CONSTRAINT uk_category_name UNIQUE (name);

-- 5. Module 5: Coupon defaults, check constraint & redemption audit table
UPDATE coupons SET usage_count = 0 WHERE usage_count IS NULL;
UPDATE coupons SET minimum_order_amount = 0.00 WHERE minimum_order_amount IS NULL;
UPDATE coupons SET active = b'1' WHERE active IS NULL;

ALTER TABLE coupons
    ADD COLUMN version BIGINT NOT NULL DEFAULT 0,
    MODIFY COLUMN usage_count INT NOT NULL DEFAULT 0,
    MODIFY COLUMN minimum_order_amount DECIMAL(15, 2) NOT NULL DEFAULT 0.00,
    MODIFY COLUMN active BIT(1) NOT NULL DEFAULT b'1',
    ADD CONSTRAINT chk_coupons_usage_limit CHECK (usage_limit IS NULL OR usage_count <= usage_limit);

CREATE TABLE IF NOT EXISTS coupon_usage (
    id BIGINT NOT NULL AUTO_INCREMENT,
    coupon_id BIGINT NOT NULL,
    user_id BIGINT NOT NULL,
    order_id BIGINT NOT NULL,
    discount_amount DECIMAL(15, 2) NOT NULL,
    redeemed_at DATETIME(6) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_coupon_usage_coupon_order (coupon_id, order_id),
    KEY idx_coupon_usage_coupon_user (coupon_id, user_id),
    CONSTRAINT fk_coupon_usage_coupon FOREIGN KEY (coupon_id) REFERENCES coupons (id) ON DELETE RESTRICT,
    CONSTRAINT fk_coupon_usage_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE RESTRICT,
    CONSTRAINT fk_coupon_usage_order FOREIGN KEY (order_id) REFERENCES orders (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 6. Module 6: Users defaults & indexes
UPDATE users SET locked = b'0' WHERE locked IS NULL;
UPDATE users SET enabled = b'1' WHERE enabled IS NULL;

ALTER TABLE users
    MODIFY COLUMN locked BIT(1) NOT NULL DEFAULT b'0',
    MODIFY COLUMN enabled BIT(1) NOT NULL DEFAULT b'1';

CREATE INDEX idx_users_role_created ON users (role, create_date DESC);
CREATE INDEX idx_users_locked_enabled ON users (locked, enabled);
