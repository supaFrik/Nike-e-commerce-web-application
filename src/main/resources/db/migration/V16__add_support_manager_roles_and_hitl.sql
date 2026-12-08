-- Phase 2: Ensure users.role supports SUPPORT and MANAGER, and create HITL & AI Audit tables
ALTER TABLE users MODIFY COLUMN role VARCHAR(30) NOT NULL;

CREATE TABLE IF NOT EXISTS ai_hitl_tickets (
    id BIGINT NOT NULL AUTO_INCREMENT,
    create_date DATETIME(6) NULL,
    update_date DATETIME(6) NULL,
    version BIGINT NOT NULL DEFAULT 0,
    action_type VARCHAR(40) NOT NULL,
    status VARCHAR(30) NOT NULL,
    requester_user_id BIGINT NULL,
    requester_role VARCHAR(30) NOT NULL,
    target_order_id BIGINT NULL,
    target_variant_id BIGINT NULL,
    amount_vnd DECIMAL(15, 2) NULL,
    conversation_summary LONGTEXT NOT NULL,
    retrieved_evidence LONGTEXT NULL,
    proposed_payload LONGTEXT NOT NULL,
    reviewer_user_id BIGINT NULL,
    decision_rationale VARCHAR(1000) NULL,
    reviewed_at DATETIME(6) NULL,
    PRIMARY KEY (id),
    INDEX idx_ai_hitl_status_created (status, create_date),
    INDEX idx_ai_hitl_requester (requester_user_id),
    INDEX idx_ai_hitl_order (target_order_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS ai_audit_logs (
    id BIGINT NOT NULL AUTO_INCREMENT,
    create_date DATETIME(6) NULL,
    update_date DATETIME(6) NULL,
    actor_user_id BIGINT NULL,
    actor_role VARCHAR(30) NOT NULL,
    tool_name VARCHAR(80) NOT NULL,
    outcome VARCHAR(40) NOT NULL,
    target_resource VARCHAR(120) NULL,
    details VARCHAR(1000) NULL,
    PRIMARY KEY (id),
    INDEX idx_ai_audit_actor (actor_user_id, create_date),
    INDEX idx_ai_audit_tool (tool_name, outcome)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
