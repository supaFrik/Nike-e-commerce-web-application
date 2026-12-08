(function () {
    if (document.getElementById('vwAiBubbleLauncher')) return;
    if (!window.VwAiKit) return;

    const runtime = document.getElementById('appRuntime');
    const appCtx = (runtime && runtime.dataset.appCtx) || (window.APP_CTX || '');
    const csrfMeta = document.querySelector('meta[name="_csrf"]');
    const csrfHeaderMeta = document.querySelector('meta[name="_csrf_header"]');
    const csrfInput = document.querySelector('input[name="_csrf"]');
    const csrfToken = (runtime && runtime.dataset.csrfToken)
        || (csrfMeta && csrfMeta.getAttribute('content'))
        || (csrfInput && csrfInput.value)
        || '';
    const csrfHeader = (runtime && runtime.dataset.csrfHeader)
        || (csrfHeaderMeta && csrfHeaderMeta.getAttribute('content'))
        || 'X-CSRF-TOKEN';

    const chat = window.VwAiKit.createAgentChat({
        idPrefix: 'vwAi',
        assistantName: 'VietWear AI',
        subtitle: 'Trợ lý mua sắm 24/7',
        tooltip: 'Chat với VietWear AI',
        placeholder: 'Hỏi về sản phẩm, chọn size, đơn hàng...',
        greeting: 'Xin chào! Tôi là VietWear AI. Tôi có thể tư vấn chọn size giày Nike, gợi ý sản phẩm hoặc kiểm tra tình trạng đơn hàng của bạn.',
        quickPrompts: [
            'Hướng dẫn chọn size giày Nike',
            'Gợi ý giày chạy bộ nam',
            'Kiểm tra tình trạng đơn hàng',
            'Chính sách đổi trả 30 ngày'
        ],
        enableFeedback: true,
        enabled: true,
        streamUrl: `${appCtx}/api/ai/chat/stream`,
        feedbackUrl: `${appCtx}/api/ai/feedback`,
        csrfToken,
        csrfHeader
    });

    fetch(`${appCtx}/api/ai/widget-config`, { credentials: 'same-origin' })
        .then(r => (r.ok ? r.json() : null))
        .then(cfg => {
            if (!cfg) return;
            chat.updateConfig({
                enabled: Boolean(cfg.storefrontEnabled),
                assistantName: cfg.assistantName || 'VietWear AI',
                greeting: cfg.greeting,
                quickPrompts: Array.isArray(cfg.quickPrompts) ? cfg.quickPrompts : [],
                enableFeedback: Boolean(cfg.enableFeedback)
            });
        })
        .catch(() => {
            // Keep graceful defaults
        });
})();
