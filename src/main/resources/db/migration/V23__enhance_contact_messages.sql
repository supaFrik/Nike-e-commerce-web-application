ALTER TABLE contact_messages
    ADD COLUMN topic VARCHAR(60) NOT NULL DEFAULT 'GENERAL',
    ADD COLUMN order_code VARCHAR(40) NULL,
    ADD COLUMN status VARCHAR(20) NOT NULL DEFAULT 'NEW',
    ADD COLUMN admin_note VARCHAR(500) NULL,
    ADD COLUMN resolved_at DATETIME(6) NULL,
    ADD INDEX idx_contact_messages_status_create (status, create_date);
