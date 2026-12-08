-- Phase 3: AI feedback loop & CSAT tracking table
CREATE TABLE IF NOT EXISTS ai_feedback (
    id BIGINT NOT NULL AUTO_INCREMENT,
    create_date DATETIME(6) NULL,
    update_date DATETIME(6) NULL,
    trace_id VARCHAR(100) NOT NULL,
    channel VARCHAR(30) NOT NULL,
    rating VARCHAR(10) NOT NULL,
    comment VARCHAR(1000) NULL,
    user_role VARCHAR(30) NOT NULL,
    locale VARCHAR(10) NULL,
    curated_for_eval BIT(1) NOT NULL DEFAULT b'0',
    PRIMARY KEY (id),
    INDEX idx_ai_feedback_trace (trace_id),
    INDEX idx_ai_feedback_rating_created (rating, create_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
