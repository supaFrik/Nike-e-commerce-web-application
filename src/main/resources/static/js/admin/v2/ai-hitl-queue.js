(function () {
    const tbody = document.getElementById('hitlTableBody');
    const filterEl = document.getElementById('hitlStatusFilter');
    const refreshBtn = document.getElementById('hitlRefreshBtn');
    const countBadge = document.getElementById('hitlCountBadge');
    const kpiPendingEl = document.getElementById('hitlKpiPending');
    const kpiExecutedEl = document.getElementById('hitlKpiExecuted');
    const kpiApprovedEl = document.getElementById('hitlKpiApproved');
    const kpiRejectedEl = document.getElementById('hitlKpiRejected');
    const backdrop = document.getElementById('hitlDrawerBackdrop');
    const drawer = document.getElementById('hitlInspectorDrawer');
    const drawerTitle = document.getElementById('hitlDrawerTitle');
    const drawerBody = document.getElementById('hitlDrawerBody');
    const drawerActions = document.getElementById('hitlDrawerActions');
    const rationaleInput = document.getElementById('hitlRationaleInput');
    const approveBtn = document.getElementById('hitlApproveBtn');
    const rejectBtn = document.getElementById('hitlRejectBtn');
    const closeBtn = document.getElementById('hitlDrawerClose');
    if (!tbody) return;

    const runtime = document.getElementById('appRuntime');
    const appCtx = (runtime && runtime.dataset.appCtx) || '';
    const csrfToken = (runtime && runtime.dataset.csrfToken) || '';
    const csrfHeader = (runtime && runtime.dataset.csrfHeader) || 'X-CSRF-TOKEN';

    let tickets = [];
    let selectedTicket = null;

    function esc(v) {
        return String(v ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
    }

    function notifyError(msg) {
        if (window.AdminToast && typeof window.AdminToast.error === 'function') {
            window.AdminToast.error(msg);
        } else {
            console.error(msg);
        }
    }

    function notifySuccess(msg) {
        if (window.AdminToast && typeof window.AdminToast.success === 'function') {
            window.AdminToast.success(msg);
        }
    }

    function statusBadgeClass(status) {
        if (status === 'PENDING_APPROVAL') return 'av2-badge av2-badge-warn';
        if (status === 'EXECUTED' || status === 'APPROVED') return 'av2-badge av2-badge-success';
        if (status === 'REJECTED') return 'av2-badge av2-badge-danger';
        return 'av2-badge av2-badge-neutral';
    }

    function updateKpis(allList) {
        const counts = { PENDING_APPROVAL: 0, EXECUTED: 0, APPROVED: 0, REJECTED: 0 };
        for (const item of (allList || [])) {
            if (item && Object.prototype.hasOwnProperty.call(counts, item.status)) {
                counts[item.status] += 1;
            }
        }
        if (kpiPendingEl) kpiPendingEl.textContent = counts.PENDING_APPROVAL.toLocaleString('vi-VN');
        if (kpiExecutedEl) kpiExecutedEl.textContent = counts.EXECUTED.toLocaleString('vi-VN');
        if (kpiApprovedEl) kpiApprovedEl.textContent = counts.APPROVED.toLocaleString('vi-VN');
        if (kpiRejectedEl) kpiRejectedEl.textContent = counts.REJECTED.toLocaleString('vi-VN');
    }

    async function loadTickets() {
        const status = filterEl ? filterEl.value : '';
        const baseUrl = `${appCtx}/admin/api/ai/hitl-tickets`;
        const url = baseUrl + (status ? `?status=${encodeURIComponent(status)}` : '');
        if (window.AdminApi && typeof window.AdminApi.skeletonRows === 'function') {
            tbody.innerHTML = window.AdminApi.skeletonRows(['id', 'text', 'badge', 'text-sm', 'num', 'text', 'action'], 4);
        }

        try {
            const [resp, allResp] = await Promise.all([
                fetch(url),
                status ? fetch(baseUrl).catch(() => null) : Promise.resolve(null)
            ]);

            if (!resp.ok) {
                tbody.innerHTML = '<tr><td colspan="7" style="padding:28px 12px;text-align:center;color:var(--av2-status-danger);">Không thể tải danh sách yêu cầu HITL.</td></tr>';
                notifyError('Không thể tải hàng đợi HITL (HTTP ' + resp.status + ').');
                return;
            }

            tickets = await resp.json();
            let summarySource = tickets;
            if (allResp && allResp.ok) {
                summarySource = await allResp.json();
            }
            updateKpis(summarySource);

            if (countBadge) {
                countBadge.textContent = `${tickets.length} yêu cầu`;
            }

            if (!tickets.length) {
                tbody.innerHTML = window.AdminTableTools
                    ? window.AdminTableTools.emptyRow(7, 'Hàng đợi HITL trống', 'Chưa có yêu cầu phê duyệt nào ở trạng thái hiện tại.')
                    : '<tr><td colspan="7" style="padding:32px 12px;text-align:center;color:var(--av2-ink-500);">Không có yêu cầu HITL nào trong trạng thái này.</td></tr>';
                return;
            }

            tbody.innerHTML = tickets.map((t) => {
                const targetRef = t.targetOrderId
                    ? `Order #${esc(t.targetOrderId)}`
                    : (t.targetVariantId ? `Variant #${esc(t.targetVariantId)}` : '-');
                const amountDisplay = t.amountVnd != null
                    ? `${Number(t.amountVnd).toLocaleString('vi-VN')} ₫`
                    : '-';
                return `
                    <tr>
                        <td style="font-family:var(--av2-font-mono);font-size:0.78rem;color:var(--av2-ink-500);">#${esc(t.id)}</td>
                        <td style="font-weight:600;color:var(--av2-ink-950);">${esc(t.actionType)}</td>
                        <td><span class="${statusBadgeClass(t.status)}">${esc(t.status)}</span></td>
                        <td style="font-family:var(--av2-font-mono);font-size:0.78rem;color:var(--av2-ink-700);">${targetRef}</td>
                        <td style="text-align:right;font-family:var(--av2-font-mono);font-weight:500;color:var(--av2-ink-950);white-space:nowrap;">${amountDisplay}</td>
                        <td style="max-width:260px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;color:var(--av2-ink-700);" title="${esc(t.conversationSummary)}">${esc(t.conversationSummary)}</td>
                        <td style="text-align:right;">
                            <button type="button" class="av2-btn av2-btn-outline av2-btn-sm" data-inspect="${esc(t.id)}">Chi tiết</button>
                        </td>
                    </tr>
                `;
            }).join('');
            if (window.AdminApi && typeof window.AdminApi.reveal === 'function') window.AdminApi.reveal(tbody);
        } catch (err) {
            tbody.innerHTML = '<tr><td colspan="7" style="padding:28px 12px;text-align:center;color:var(--av2-status-danger);">Lỗi kết nối khi tải hàng đợi HITL.</td></tr>';
            notifyError('Lỗi kết nối khi tải hàng đợi HITL.');
        }
    }

    function formatPayload(raw) {
        if (!raw) return '{}';
        try {
            return JSON.stringify(JSON.parse(raw), null, 2);
        } catch (_e) {
            return String(raw);
        }
    }

    function openDrawer(ticket) {
        if (!drawer) return;
        selectedTicket = ticket;
        if (drawerTitle) {
            drawerTitle.textContent = `HITL Ticket #${ticket.id} (${ticket.actionType})`;
        }

        const targetRef = ticket.targetOrderId
            ? `Order #${esc(ticket.targetOrderId)}`
            : (ticket.targetVariantId ? `Variant #${esc(ticket.targetVariantId)}` : 'N/A');
        const amountStr = ticket.amountVnd != null
            ? `${Number(ticket.amountVnd).toLocaleString('vi-VN')} ₫`
            : 'N/A';

        if (drawerBody) {
            drawerBody.innerHTML = `
                <div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(140px,1fr));gap:10px;padding:12px;border-radius:var(--av2-radius-control);background:var(--av2-surface-subtle);border:1px solid var(--av2-hairline);">
                    <div>
                        <div style="font-size:0.72rem;color:var(--av2-ink-500);margin-bottom:4px;">Trạng thái</div>
                        <span class="${statusBadgeClass(ticket.status)}">${esc(ticket.status)}</span>
                    </div>
                    <div>
                        <div style="font-size:0.72rem;color:var(--av2-ink-500);margin-bottom:4px;">Người yêu cầu</div>
                        <div style="font-size:0.8125rem;font-weight:600;color:var(--av2-ink-950);">User #${esc(ticket.requesterUserId)} (${esc(ticket.requesterRole)})</div>
                    </div>
                    <div>
                        <div style="font-size:0.72rem;color:var(--av2-ink-500);margin-bottom:4px;">Đối tượng</div>
                        <div style="font-size:0.8125rem;font-family:var(--av2-font-mono);color:var(--av2-ink-900);">${targetRef}</div>
                    </div>
                    <div>
                        <div style="font-size:0.72rem;color:var(--av2-ink-500);margin-bottom:4px;">Giá trị</div>
                        <div style="font-size:0.8125rem;font-family:var(--av2-font-mono);font-weight:700;color:var(--av2-ink-950);">${amountStr}</div>
                    </div>
                </div>

                <div>
                    <div style="font-size:0.75rem;font-weight:600;color:var(--av2-ink-500);margin-bottom:4px;">Tóm tắt hội thoại (Conversation Summary)</div>
                    <div style="font-size:0.8125rem;color:var(--av2-ink-900);line-height:1.5;">${esc(ticket.conversationSummary || 'Không có tóm tắt')}</div>
                </div>

                <div>
                    <div style="font-size:0.75rem;font-weight:600;color:var(--av2-ink-500);margin-bottom:4px;">Bằng chứng truy xuất (Retrieved Evidence)</div>
                    <div style="font-size:0.8125rem;color:var(--av2-ink-700);line-height:1.5;">${esc(ticket.retrievedEvidence || 'Không có')}</div>
                </div>

                <div>
                    <div style="font-size:0.75rem;font-weight:600;color:var(--av2-ink-500);margin-bottom:6px;">Proposed MCP Payload</div>
                    <pre style="margin:0;background:var(--av2-surface-subtle);border:1px solid var(--av2-hairline);color:var(--av2-ink-900);padding:12px;border-radius:var(--av2-radius-control);overflow:auto;font-family:var(--av2-font-mono);font-size:0.75rem;line-height:1.45;white-space:pre-wrap;word-break:break-word;">${esc(formatPayload(ticket.proposedPayload))}</pre>
                </div>

                ${ticket.decisionRationale ? `
                <div style="padding:10px 12px;border-radius:var(--av2-radius-control);border:1px solid var(--av2-hairline);background:var(--av2-surface-bezel);">
                    <div style="font-size:0.72rem;font-weight:600;color:var(--av2-ink-500);margin-bottom:3px;">Lý do quyết định (Decision Rationale)</div>
                    <div style="font-size:0.8125rem;color:var(--av2-ink-900);">${esc(ticket.decisionRationale)}</div>
                </div>` : ''}
            `;
        }

        if (rationaleInput) rationaleInput.value = '';
        if (drawerActions) {
            const isPending = ticket.status === 'PENDING_APPROVAL';
            drawerActions.hidden = !isPending;
            drawerActions.style.display = isPending ? 'flex' : 'none';
        }

        drawer.hidden = false;
        drawer.style.visibility = 'visible';
        drawer.setAttribute('aria-hidden', 'false');
        if (backdrop) backdrop.classList.add('is-open');
        requestAnimationFrame(() => {
            drawer.classList.add('is-open');
        });
    }

    function closeDrawer() {
        if (!drawer) return;
        drawer.classList.remove('is-open');
        if (backdrop) backdrop.classList.remove('is-open');
        drawer.setAttribute('aria-hidden', 'true');
        drawer.hidden = true;
        drawer.style.visibility = 'hidden';
    }

    async function decide(action) {
        if (!selectedTicket) return;
        const headers = { 'Content-Type': 'application/json' };
        if (csrfToken) headers[csrfHeader] = csrfToken;

        try {
            if (approveBtn) approveBtn.disabled = true;
            if (rejectBtn) rejectBtn.disabled = true;

            const resp = await fetch(`${appCtx}/admin/api/ai/hitl-tickets/${selectedTicket.id}/${action}`, {
                method: 'POST',
                headers,
                body: JSON.stringify({ rationale: rationaleInput ? rationaleInput.value.trim() : '' })
            });

            if (!resp.ok) {
                notifyError('Thao tác thất bại (HTTP ' + resp.status + ').');
                return;
            }

            notifySuccess(action === 'approve'
                ? `Đã phê duyệt & thực thi yêu cầu #${selectedTicket.id}.`
                : `Đã từ chối yêu cầu #${selectedTicket.id}.`);
            closeDrawer();
            await loadTickets();
        } catch (_err) {
            notifyError('Lỗi kết nối khi gửi quyết định HITL.');
        } finally {
            if (approveBtn) approveBtn.disabled = false;
            if (rejectBtn) rejectBtn.disabled = false;
        }
    }

    tbody.addEventListener('click', (e) => {
        const btn = e.target.closest('[data-inspect]');
        if (!btn) return;
        const id = Number(btn.getAttribute('data-inspect'));
        const ticket = tickets.find((t) => t.id === id);
        if (ticket) openDrawer(ticket);
    });

    if (filterEl) filterEl.addEventListener('change', loadTickets);
    if (refreshBtn) refreshBtn.addEventListener('click', loadTickets);
    if (closeBtn) closeBtn.addEventListener('click', closeDrawer);
    if (backdrop) backdrop.addEventListener('click', closeDrawer);
    if (approveBtn) approveBtn.addEventListener('click', () => decide('approve'));
    if (rejectBtn) rejectBtn.addEventListener('click', () => decide('reject'));
    document.addEventListener('keydown', (e) => {
        if (e.key === 'Escape' && drawer && !drawer.hidden) closeDrawer();
    });

    loadTickets();
})();
