(function () {
    if (document.getElementById('adminAiBubbleLauncher')) return;
    if (!window.VwAiKit) return;

    const runtime = document.getElementById('appRuntime');
    const appCtx = (runtime && runtime.dataset.appCtx) || '';
    const csrfToken = (runtime && runtime.dataset.csrfToken) || '';
    const csrfHeader = (runtime && runtime.dataset.csrfHeader) || 'X-CSRF-TOKEN';

    const chat = window.VwAiKit.createAgentChat({
        idPrefix: 'adminAi',
        assistantName: 'Nike Direct AI Copilot',
        subtitle: 'Internal Ops Assistant',
        tooltip: 'Nike Direct AI Copilot',
        placeholder: 'Truy vấn đơn hàng, tồn kho SKU, Customer 360, SOP...',
        greeting: 'Nike Direct AI Copilot sẵn sàng. Hãy hỏi về trạng thái đơn hàng, tồn kho SKU, Customer 360 hoặc quy trình SOP nội bộ.',
        quickPrompts: [
            'Tổng hợp đơn hàng chờ xử lý',
            'Kiểm tra SKU sắp hết hàng',
            'Tra cứu quy trình hoàn tiền SOP'
        ],
        enableFeedback: true,
        enabled: true,
        streamUrl: `${appCtx}/admin/api/ai/chat/stream`,
        feedbackUrl: `${appCtx}/admin/api/ai/feedback`,
        csrfToken,
        csrfHeader
    });

    fetch(`${appCtx}/admin/api/ai/widget-config`, { credentials: 'same-origin' })
        .then(r => (r.ok ? r.json() : null))
        .then(cfg => {
            if (!cfg) return;
            chat.updateConfig({
                enabled: Boolean(cfg.adminCopilotEnabled),
                assistantName: cfg.assistantName || 'Nike Direct AI Copilot',
                subtitle: cfg.subtitle,
                placeholder: cfg.placeholder,
                tooltip: cfg.assistantName || 'Nike Direct AI Copilot',
                greeting: cfg.greeting,
                quickPrompts: Array.isArray(cfg.quickPrompts) ? cfg.quickPrompts : [],
                enableFeedback: Boolean(cfg.enableFeedback),
                mascotIdleAnimation: cfg.mascotIdleAnimation !== false,
                accentColor: cfg.accentColor
            });
        })
        .catch(() => {
            // Keep graceful defaults
        });

    window.addEventListener('vw:ai-settings-updated', (e) => {
        const d = e && e.detail;
        if (!d) return;
        chat.updateConfig({
            enabled: Boolean(d.adminCopilotEnabled),
            assistantName: d.adminAssistantName || 'Nike Direct AI Copilot',
            subtitle: d.adminSubtitle,
            placeholder: d.adminPlaceholder,
            tooltip: d.adminAssistantName || 'Nike Direct AI Copilot',
            greeting: d.adminGreeting,
            quickPrompts: Array.isArray(d.adminQuickPrompts) ? d.adminQuickPrompts : [],
            enableFeedback: Boolean(d.enableFeedback),
            mascotIdleAnimation: d.mascotIdleAnimation !== false,
            accentColor: d.accentColor
        });
    });

    window.addEventListener('vw:open-admin-copilot', () => {
        chat.open();
    });
})();
