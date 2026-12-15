CREATE TABLE IF NOT EXISTS sepay_webhook_event (
    id BIGINT NOT NULL AUTO_INCREMENT,
    sepay_id BIGINT UNIQUE NOT NULL,
    order_id BIGINT NULL,
    code VARCHAR(50) NULL,
    reference_code VARCHAR(100) NULL,
    transfer_amount DECIMAL(15,2) NOT NULL,
    verdict BOOLEAN NOT NULL,
    raw_payload LONGTEXT NULL,
    created_at DATETIME(6) NOT NULL,
    PRIMARY KEY (id)
);