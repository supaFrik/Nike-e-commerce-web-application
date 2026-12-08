CREATE TABLE IF NOT EXISTS admin_notifications (
    id BIGINT NOT NULL AUTO_INCREMENT,
    category VARCHAR(32) NOT NULL COMMENT 'ORDER, STOCK, HITL, SYSTEM',
    severity VARCHAR(16) NOT NULL DEFAULT 'INFO' COMMENT 'INFO, WARN, DANGER, SUCCESS',
    title VARCHAR(180) NOT NULL,
    message VARCHAR(500) NOT NULL,
    target_url VARCHAR(255) NULL,
    source_key VARCHAR(120) NOT NULL COMMENT 'Deduplication key e.g. ORDER:11, STOCK:20430, HITL:5',
    is_read TINYINT(1) NOT NULL DEFAULT 0,
    read_at DATETIME(6) NULL,
    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    PRIMARY KEY (id),
    UNIQUE KEY uq_admin_notifications_source_key (source_key),
    KEY idx_admin_notifications_read_created (is_read, created_at),
    KEY idx_admin_notifications_category_created (category, created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
