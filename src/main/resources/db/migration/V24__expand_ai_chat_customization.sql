ALTER TABLE ai_settings
    ADD COLUMN storefront_subtitle VARCHAR(100) NOT NULL DEFAULT 'Trợ lý mua sắm 24/7',
    ADD COLUMN storefront_placeholder VARCHAR(160) NOT NULL DEFAULT 'Hỏi về sản phẩm, chọn size, đơn hàng...',
    ADD COLUMN storefront_tooltip VARCHAR(80) NOT NULL DEFAULT 'Chat với VietWear AI',
    ADD COLUMN admin_assistant_name VARCHAR(80) NOT NULL DEFAULT 'Nike Direct AI Copilot',
    ADD COLUMN admin_subtitle VARCHAR(100) NOT NULL DEFAULT 'Internal Ops Assistant',
    ADD COLUMN admin_placeholder VARCHAR(160) NOT NULL DEFAULT 'Truy vấn đơn hàng, tồn kho SKU, Customer 360, SOP...',
    ADD COLUMN idle_nudge_enabled BOOLEAN NOT NULL DEFAULT TRUE,
    ADD COLUMN idle_nudge_delay_sec INT NOT NULL DEFAULT 20,
    ADD COLUMN idle_nudge_messages VARCHAR(1000) NULL,
    ADD COLUMN mascot_idle_animation BOOLEAN NOT NULL DEFAULT TRUE,
    ADD COLUMN accent_color VARCHAR(20) NOT NULL DEFAULT '#111111';
