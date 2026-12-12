(function () {
    const cardsEl = document.getElementById('aiKpiCards');
    const tbody = document.getElementById('aiNegFeedbackBody');
    const refreshBtn = document.getElementById('aiKpisRefreshBtn');
    const countBadge = document.getElementById('aiNegFeedbackCount');
    if (!cardsEl || !tbody) return;

    const runtime = document.getElementById('appRuntime');
    const appCtx = (runtime && runtime.dataset.appCtx) || '';
    const csrfToken = (runtime && runtime.dataset.csrfToken) || '';
    const csrfHeader = (runtime && runtime.dataset.csrfHeader) || 'X-CSRF-TOKEN';

    function esc(v) {
        return String(v ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
    }

    const icons = {
        csat: '<svg class="av2-kpi-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="10"/><path d="M8 14s1.5 2 4 2 4-2 4-2"/><line x1="9" x2="9.01" y1="9" y2="9"/><line x1="15" x2="15.01" y1="9" y2="9"/></svg>',
        hitl: '<svg class="av2-kpi-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10"/><path d="m9 12 2 2 4-4"/></svg>',
        revenue: '<svg class="av2-kpi-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><line x1="12" x2="12" y1="2" y2="22"/><path d="M17 5H9.5a3.5 3.5 0 0 0 0 7h5a3.5 3.5 0 0 1 0 7H6"/></svg>',
        depletion: '<svg class="av2-kpi-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m7.5 4.27 9 5.15"/><path d="M21 8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16Z"/><path d="m3.3 7 8.7 5 8.7-5"/><path d="M12 22V12"/></svg>'
    };

    function card(label, value, sub, iconSvg, valueColorVar) {
        const valueStyle = valueColorVar ? ` style="color:${valueColorVar};"` : '';
        return `
            <div class="av2-card">
                <div class="av2-card-body av2-kpi-card">
                    <div class="av2-kpi-header">
                        <span class="av2-kpi-label">${esc(label)}</span>
                        ${iconSvg}
                    </div>
                    <div class="av2-kpi-value"${valueStyle}>${esc(value)}</div>
                    <div class="av2-kpi-sub">${esc(sub)}</div>
                </div>
            </div>
        `;
    }

    function renderLoadingSkeletons() {
        cardsEl.innerHTML = [72, 88, 104, 96].map((w, i) => `
            <article class="av2-card"><div class="av2-card-body av2-kpi-card">
                <span class="av2-skeleton av2-sk-sub" style="width:${w}px;" aria-hidden="true"></span>
                <span class="av2-skeleton ${i === 2 ? 'av2-sk-kpi' : 'av2-sk-kpi-sm'}" aria-hidden="true"></span>
                <span class="av2-skeleton av2-sk-sub" style="width:120px;" aria-hidden="true"></span>
            </div></article>
        `).join('');
        if (window.AdminApi && typeof window.AdminApi.skeletonRows === 'function') {
            tbody.innerHTML = window.AdminApi.skeletonRows(['text-sm', 'badge', 'text-sm', 'text', 'action'], 3);
        }
    }

    async function loadKpis() {
        renderLoadingSkeletons();
        try {
            const resp = await fetch(`${appCtx}/admin/api/ai/kpis`);
            if (!resp.ok) {
                tbody.innerHTML = '<tr><td colspan="5" style="padding:24px 12px;text-align:center;color:var(--av2-status-danger);">Không thể tải dữ liệu AI KPIs.</td></tr>';
                if (window.AdminToast) window.AdminToast.error('Không thể tải AI KPIs (HTTP ' + resp.status + ').');
                return;
            }
            const k = await resp.json();
            cardsEl.innerHTML = [
                card(
                    'AI CSAT',
                    `${k.csatPercent ?? 0}%`,
                    `${k.thumbsUp ?? 0} up / ${k.thumbsDown ?? 0} down (${k.totalFeedback ?? 0} total)`,
                    icons.csat,
                    'var(--av2-status-success)'
                ),
                card(
                    'HITL Pending',
                    k.hitlPending ?? 0,
                    `Executed: ${k.hitlExecuted ?? 0} | Approved: ${k.hitlApproved ?? 0} | Rejected: ${k.hitlRejected ?? 0}`,
                    icons.hitl,
                    Number(k.hitlPending) > 0 ? 'var(--av2-status-warn)' : ''
                ),
                card(
                    'Net Revenue (VND)',
                    `${Number(k.netRevenueVnd || 0).toLocaleString('vi-VN')} ₫`,
                    `Orders: ${k.totalOrders ?? 0} | AI Audit Events: ${k.totalAuditEvents ?? 0}`,
                    icons.revenue,
                    ''
                ),
                card(
                    'Depletion Watchlist',
                    `${k.fewLeftProducts ?? 0} Few Left`,
                    `Out of Stock: ${k.outOfStockProducts ?? 0}`,
                    icons.depletion,
                    Number(k.outOfStockProducts) > 0 ? 'var(--av2-status-danger)' : ''
                )
            ].join('');
            if (window.AdminApi && typeof window.AdminApi.reveal === 'function') window.AdminApi.reveal(cardsEl);

            const rows = k.recentNegativeFeedback || [];
            if (countBadge) {
                countBadge.textContent = `${rows.length} phản hồi`;
            }

            if (!rows.length) {
                tbody.innerHTML = window.AdminTableTools
                    ? window.AdminTableTools.emptyRow(5, 'Chưa có phản hồi tiêu cực', 'Tất cả phản hồi AI gần đây đều tích cực hoặc đã được xử lý.')
                    : '<tr><td colspan="5" style="padding:28px 12px;text-align:center;color:var(--av2-ink-500);">Chưa ghi nhận phản hồi tiêu cực nào.</td></tr>';
                return;
            }

            tbody.innerHTML = rows.map((f) => `
                <tr>
                    <td style="font-family:var(--av2-font-mono);font-size:0.75rem;color:var(--av2-ink-600);">${esc(f.traceId)}</td>
                    <td><span class="av2-badge av2-badge-neutral">${esc(f.channel)}</span></td>
                    <td style="font-family:var(--av2-font-mono);font-size:0.75rem;color:var(--av2-ink-700);">${esc(f.userRole)}</td>
                    <td style="color:var(--av2-ink-900);">${esc(f.comment || '(no comment)')}</td>
                    <td style="text-align:right;white-space:nowrap;">
                        ${f.curatedForEval
                            ? '<span class="av2-badge av2-badge-success">Curated</span>'
                            : `<button type="button" class="av2-btn av2-btn-outline av2-btn-sm" data-curate="${esc(f.id)}">Mark for Eval</button>`}
                    </td>
                </tr>
            `).join('');
            if (window.AdminApi && typeof window.AdminApi.reveal === 'function') window.AdminApi.reveal(tbody);
        } catch (_err) {
            tbody.innerHTML = '<tr><td colspan="5" style="padding:24px 12px;text-align:center;color:var(--av2-status-danger);">Lỗi kết nối khi tải AI KPIs.</td></tr>';
            if (window.AdminToast) window.AdminToast.error('Lỗi kết nối khi tải AI KPIs.');
        }
    }

    tbody.addEventListener('click', async (e) => {
        const btn = e.target.closest('[data-curate]');
        if (!btn) return;
        const id = btn.getAttribute('data-curate');
        const headers = {};
        if (csrfToken) headers[csrfHeader] = csrfToken;
        btn.disabled = true;
        try {
            const resp = await fetch(`${appCtx}/admin/api/ai/feedback/${id}/curate`, { method: 'POST', headers });
            if (resp.ok) {
                if (window.AdminToast) window.AdminToast.success('Đã đánh dấu phản hồi vào bộ Eval Dataset.');
                await loadKpis();
            } else {
                btn.disabled = false;
                if (window.AdminToast) window.AdminToast.error('Không thể cập nhật trạng thái Eval (HTTP ' + resp.status + ').');
            }
        } catch (_err) {
            btn.disabled = false;
            if (window.AdminToast) window.AdminToast.error('Lỗi kết nối khi cập nhật Eval Dataset.');
        }
    });

    if (refreshBtn) {
        refreshBtn.addEventListener('click', loadKpis);
    }

    loadKpis();
})();
