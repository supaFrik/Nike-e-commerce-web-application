-- AI Copilot & Storefront Widget runtime settings (singleton row id = 1)
CREATE TABLE IF NOT EXISTS ai_settings (
    id BIGINT NOT NULL AUTO_INCREMENT,
    create_date DATETIME(6) NULL,
    update_date DATETIME(6) NULL,
    storefront_enabled BIT(1) NOT NULL DEFAULT b'1',
    admin_copilot_enabled BIT(1) NOT NULL DEFAULT b'1',
    assistant_name VARCHAR(80) NOT NULL DEFAULT 'VietWear AI',
    storefront_greeting VARCHAR(600) NOT NULL,
    admin_greeting VARCHAR(600) NOT NULL,
    storefront_quick_prompts VARCHAR(1000) NULL,
    admin_quick_prompts VARCHAR(1000) NULL,
    model_tier VARCHAR(40) NOT NULL DEFAULT 'balanced',
    temperature DOUBLE NOT NULL DEFAULT 0.3,
    rag_top_k INT NOT NULL DEFAULT 5,
    hitl_auto_refund_limit BIGINT NOT NULL DEFAULT 1000000,
    enable_feedback BIT(1) NOT NULL DEFAULT b'1',
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO ai_settings (
    id,
    create_date,
    update_date,
    storefront_enabled,
    admin_copilot_enabled,
    assistant_name,
    storefront_greeting,
    admin_greeting,
    storefront_quick_prompts,
    admin_quick_prompts,
    model_tier,
    temperature,
    rag_top_k,
    hitl_auto_refund_limit,
    enable_feedback
) VALUES (
    1,
    NOW(6),
    NOW(6),
    b'1',
    b'1',
    'VietWear AI',
    'Xin chào! Tôi là VietWear AI. Tôi có thể tư vấn chọn size giày Nike, gợi ý sản phẩm hoặc kiểm tra tình trạng đơn hàng của bạn.',
    'Nike Direct AI Copilot sẵn sàng. Hãy hỏi về trạng thái đơn hàng, tồn kho SKU, Customer 360 hoặc quy trình SOP nội bộ.',
    CONCAT('Hướng dẫn chọn size giày Nike', CHAR(10), 'Gợi ý giày chạy bộ nam', CHAR(10), 'Kiểm tra tình trạng đơn hàng', CHAR(10), 'Chính sách đổi trả 30 ngày'),
    CONCAT('Tổng hợp đơn hàng chờ xử lý', CHAR(10), 'Kiểm tra SKU sắp hết hàng', CHAR(10), 'Tra cứu quy trình hoàn tiền SOP'),
    'balanced',
    0.3,
    5,
    1000000,
    b'1'
) ON DUPLICATE KEY UPDATE id = id;
