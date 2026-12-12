<%@ include file="/WEB-INF/views/common/variables.jsp" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Nike Direct — Hỗ trợ &amp; Liên hệ khách hàng</title>
    <jsp:include page="/WEB-INF/views/administrator/layout/css.jsp" />
    <style>
        dialog.av2-contact-dialog {
            border: 1px solid var(--av2-hairline-strong);
            border-radius: var(--av2-radius-card);
            padding: 0;
            width: min(560px, calc(100vw - 32px));
            background: var(--av2-popover);
            color: var(--av2-popover-fg);
            box-shadow: var(--av2-shadow-ambient-lg);
        }
        dialog.av2-contact-dialog::backdrop { background: var(--av2-backdrop-scrim); }
        .av2-cd-head { display:flex; align-items:center; justify-content:space-between; padding:16px 20px; border-bottom:1px solid var(--av2-hairline); }
        .av2-cd-body { padding:20px; display:flex; flex-direction:column; gap:16px; font-size:0.875rem; }
        .av2-cd-meta { display:grid; grid-template-columns:1fr 1fr; gap:8px 16px; padding:12px; background:var(--av2-surface-subtle); border-radius:var(--av2-radius-control); font-size:0.8125rem; }
        .av2-cd-msg { padding:12px; border:1px solid var(--av2-hairline); border-radius:var(--av2-radius-control); white-space:pre-wrap; line-height:1.55; background:var(--av2-surface-core); color:var(--av2-ink-950); }
        .av2-cd-foot { display:flex; justify-content:flex-end; gap:8px; padding:16px 20px; border-top:1px solid var(--av2-hairline); }
    </style>
</head>
<body data-admin-v2 data-page="contacts">
<div class="av2-shell">
    <jsp:include page="/WEB-INF/views/administrator/layout/sidebar.jsp">
        <jsp:param name="activeNav" value="contacts" />
    </jsp:include>

    <main class="av2-main">
        <jsp:include page="/WEB-INF/views/administrator/layout/header.jsp">
            <jsp:param name="pageTitle" value="Hỗ trợ & Liên hệ" />
        </jsp:include>

        <div class="av2-content-wrap">
            <div class="av2-page-header">
                <div class="av2-page-header-left">
                    <h1 class="av2-page-title">Hỗ trợ &amp; Liên hệ</h1>
                </div>
                <div class="av2-page-header-actions">
                    <a class="av2-btn av2-btn-outline" href="${env}/contact" target="_blank" rel="noopener">Mở trang liên hệ</a>
                </div>
            </div>

            <section class="av2-kpi-grid" aria-label="Chỉ số yêu cầu hỗ trợ">
                <article class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <span class="av2-kpi-label">Tổng yêu cầu</span>
                        <div class="av2-kpi-value" id="kpiTotal"><span class="av2-skeleton av2-sk-kpi-sm" aria-hidden="true"></span></div>
                    </div>
                </article>
                <article class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <span class="av2-kpi-label">Mới tiếp nhận</span>
                        <div class="av2-kpi-value" id="kpiNew"><span class="av2-skeleton av2-sk-kpi-sm" aria-hidden="true"></span></div>
                    </div>
                </article>
                <article class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <span class="av2-kpi-label">Đang xử lý</span>
                        <div class="av2-kpi-value" id="kpiInProgress"><span class="av2-skeleton av2-sk-kpi-sm" aria-hidden="true"></span></div>
                    </div>
                </article>
                <article class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <span class="av2-kpi-label">Đã giải quyết</span>
                        <div class="av2-kpi-value" id="kpiResolved"><span class="av2-skeleton av2-sk-kpi-sm" aria-hidden="true"></span></div>
                    </div>
                </article>
            </section>

            <section class="av2-card">
                <div class="av2-card-body" style="display:flex; flex-direction:column; gap:16px;">
                    <div class="av2-card-header" style="margin-bottom:0;">
                        <div>
                            <h2 class="av2-card-title">Hộp thư liên hệ khách hàng</h2>
                            <p class="av2-card-desc">Yêu cầu gửi từ trang /contact kèm trạng thái và ghi chú xử lý</p>
                        </div>
                        <span style="font-family:var(--av2-font-mono); font-size:0.75rem; color:var(--av2-ink-500);" id="contactCountBadge"><span class="av2-skeleton av2-sk-sub" style="width:76px;" aria-hidden="true"></span></span>
                    </div>

                    <div class="av2-toolbar">
                        <div class="av2-tabs-list" id="contactStatusFilter" role="tablist" aria-label="Lọc trạng thái liên hệ">
                            <button class="av2-tabs-trigger av2-chip is-active" type="button" data-status="ALL">Tất cả</button>
                            <button class="av2-tabs-trigger av2-chip" type="button" data-status="NEW">Mới</button>
                            <button class="av2-tabs-trigger av2-chip" type="button" data-status="IN_PROGRESS">Đang xử lý</button>
                            <button class="av2-tabs-trigger av2-chip" type="button" data-status="RESOLVED">Đã giải quyết</button>
                        </div>
                        <div style="flex:1 1 220px; max-width:320px; min-width:0;">
                            <input class="av2-input" id="contactSearch" type="search" placeholder="Tìm tên, email, mã đơn">
                        </div>
                    </div>

                    <div class="av2-table-wrap">
                        <table class="av2-table">
                            <thead>
                            <tr>
                                <th>Mã</th>
                                <th>Khách hàng</th>
                                <th>Chủ đề / Đơn hàng</th>
                                <th>Nội dung</th>
                                <th>Trạng thái</th>
                                <th>Ngày gửi</th>
                                <th style="text-align:right;">Thao tác</th>
                            </tr>
                            </thead>
                            <tbody id="contactsTableBody">
                            <tr aria-hidden="true"><td><span class="av2-skeleton av2-sk-line-sm" style="width:32px;"></span></td><td><div class="av2-sk-stack"><span class="av2-skeleton av2-sk-line" style="width:112px;"></span><span class="av2-skeleton av2-sk-line-sm" style="width:140px;"></span></div></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:96px;"></span></td><td><span class="av2-skeleton av2-sk-line" style="width:180px;"></span></td><td><span class="av2-skeleton av2-sk-badge"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:92px;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-btn" style="margin-left:auto;"></span></td></tr>
                            <tr aria-hidden="true"><td><span class="av2-skeleton av2-sk-line-sm" style="width:32px;"></span></td><td><div class="av2-sk-stack"><span class="av2-skeleton av2-sk-line" style="width:96px;"></span><span class="av2-skeleton av2-sk-line-sm" style="width:128px;"></span></div></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:88px;"></span></td><td><span class="av2-skeleton av2-sk-line" style="width:160px;"></span></td><td><span class="av2-skeleton av2-sk-badge"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:92px;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-btn" style="margin-left:auto;"></span></td></tr>
                            <tr aria-hidden="true"><td><span class="av2-skeleton av2-sk-line-sm" style="width:32px;"></span></td><td><div class="av2-sk-stack"><span class="av2-skeleton av2-sk-line" style="width:120px;"></span><span class="av2-skeleton av2-sk-line-sm" style="width:136px;"></span></div></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:104px;"></span></td><td><span class="av2-skeleton av2-sk-line" style="width:196px;"></span></td><td><span class="av2-skeleton av2-sk-badge"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:92px;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-btn" style="margin-left:auto;"></span></td></tr>
                            </tbody>
                        </table>
                    </div>
                </div>
            </section>
        </div>
    </main>
</div>

<dialog class="av2-contact-dialog" id="contactDetailDialog">
    <div class="av2-cd-head">
        <strong id="cdTitle">Chi tiết yêu cầu</strong>
        <button type="button" class="av2-btn av2-btn-ghost av2-btn-sm" id="cdCloseBtn">Đóng</button>
    </div>
    <div class="av2-cd-body">
        <div class="av2-cd-meta" id="cdMeta"></div>
        <div>
            <div style="font-weight:600; margin-bottom:6px;">Nội dung khách hàng</div>
            <div class="av2-cd-msg" id="cdMessage"></div>
        </div>
        <div>
            <label for="cdStatus" style="display:block; font-weight:600; margin-bottom:6px;">Trạng thái xử lý</label>
            <select class="av2-input" id="cdStatus">
                <option value="NEW">Mới tiếp nhận</option>
                <option value="IN_PROGRESS">Đang xử lý</option>
                <option value="RESOLVED">Đã giải quyết</option>
            </select>
        </div>
        <div>
            <label for="cdAdminNote" style="display:block; font-weight:600; margin-bottom:6px;">Ghi chú / Phản hồi nội bộ</label>
            <textarea class="av2-input" id="cdAdminNote" rows="3" maxlength="500" placeholder="Ghi chú hướng xử lý hoặc nội dung đã phản hồi khách hàng..."></textarea>
        </div>
    </div>
    <div class="av2-cd-foot">
        <button type="button" class="av2-btn av2-btn-ghost" id="cdDeleteBtn" style="margin-right:auto; color:var(--av2-status-danger);">Xóa</button>
        <button type="button" class="av2-btn av2-btn-secondary" id="cdCancelBtn">Hủy</button>
        <button type="button" class="av2-btn av2-btn-primary" id="cdSaveBtn">Lưu cập nhật</button>
    </div>
</dialog>

<jsp:include page="/WEB-INF/views/administrator/layout/js.jsp" />
<script>
(function () {
    var ctx = window.NikeRuntime ? window.NikeRuntime.ctx() : '';
    var esc = window.AdminApi ? window.AdminApi.escapeHtml : function (s) { return String(s || ''); };
    var TOPICS = {
        RETURNS: 'Đổi trả hàng',
        DELIVERY: 'Giao hàng',
        ORDERS_PAYMENT: 'Đơn hàng & Thanh toán',
        SHOPPING: 'Mua sắm & Size',
        MEMBERSHIP: 'Hội viên Nike',
        WARRANTY: 'Bảo hành',
        GENERAL: 'Khác'
    };
    var STATUS_META = {
        NEW: { label: 'Mới', cls: 'av2-badge-info' },
        IN_PROGRESS: { label: 'Đang xử lý', cls: 'av2-badge-warn' },
        RESOLVED: { label: 'Đã giải quyết', cls: 'av2-badge-success' }
    };

    var currentStatus = 'ALL';
    var itemsById = {};
    var activeId = null;

    var tbody = document.getElementById('contactsTableBody');
    var searchEl = document.getElementById('contactSearch');
    var dialog = document.getElementById('contactDetailDialog');

    async function loadContacts() {
        var qs = new URLSearchParams();
        if (currentStatus !== 'ALL') qs.set('status', currentStatus);
        if (searchEl.value.trim()) qs.set('q', searchEl.value.trim());
        if (window.AdminApi && typeof window.AdminApi.skeletonRows === 'function') {
            tbody.innerHTML = window.AdminApi.skeletonRows(['id', 'text', 'text-sm', 'text', 'badge', 'text-sm', 'action'], 4);
        }
        try {
            var data = await window.AdminApi.fetchJson(ctx + '/admin/api/contacts' + (qs.toString() ? '?' + qs.toString() : ''));
            var newCnt = Number(data.newCount) || 0;
            var progCnt = Number(data.inProgressCount) || 0;
            var resCnt = Number(data.resolvedCount) || 0;
            document.getElementById('kpiTotal').textContent = (Number(data.total) || 0).toLocaleString('vi-VN');
            var kNew = document.getElementById('kpiNew');
            kNew.textContent = newCnt.toLocaleString('vi-VN');
            kNew.style.color = newCnt > 0 ? 'var(--av2-accent)' : 'var(--av2-ink-500)';
            var kProg = document.getElementById('kpiInProgress');
            kProg.textContent = progCnt.toLocaleString('vi-VN');
            kProg.style.color = progCnt > 0 ? 'var(--av2-status-warn)' : 'var(--av2-ink-500)';
            var kRes = document.getElementById('kpiResolved');
            kRes.textContent = resCnt.toLocaleString('vi-VN');
            kRes.style.color = resCnt > 0 ? 'var(--av2-status-success)' : 'var(--av2-ink-500)';
            var items = data.items || [];
            document.getElementById('contactCountBadge').textContent = items.length.toLocaleString('vi-VN') + ' yêu cầu';
            itemsById = {};
            if (!items.length) {
                tbody.innerHTML = '<tr><td colspan="7" style="text-align:center; padding:28px; color:var(--av2-ink-500);">Chưa có yêu cầu liên hệ nào phù hợp</td></tr>';
                return;
            }
            tbody.innerHTML = items.map(function (c) {
                itemsById[c.id] = c;
                var sm = STATUS_META[c.status] || { label: c.status, cls: 'av2-badge-neutral' };
                var snippet = c.message && c.message.length > 72 ? c.message.slice(0, 72) + '…' : (c.message || '');
                return '<tr>'
                    + '<td style="font-family:var(--av2-font-mono); font-weight:500;">#' + c.id + '</td>'
                    + '<td><div style="font-weight:500; color:var(--av2-ink-950);">' + esc(c.name) + '</div><div style="font-size:0.75rem; color:var(--av2-ink-500);">' + esc(c.email) + '</div></td>'
                    + '<td><div>' + esc(TOPICS[c.topic] || c.topic) + '</div>' + (c.orderCode ? '<div style="font-size:0.75rem; font-family:var(--av2-font-mono); color:var(--av2-ink-500);">' + esc(c.orderCode) + '</div>' : '') + '</td>'
                    + '<td style="max-width:280px;">' + esc(snippet) + (c.adminNote ? '<div style="font-size:0.75rem; color:var(--av2-status-success); margin-top:4px;">Ghi chú: ' + esc(c.adminNote.slice(0, 48)) + '</div>' : '') + '</td>'
                    + '<td><span class="av2-badge ' + sm.cls + '">' + sm.label + '</span></td>'
                    + '<td style="white-space:nowrap; font-size:0.75rem; font-family:var(--av2-font-mono); color:var(--av2-ink-500);">' + esc(c.createdAt) + '</td>'
                    + '<td style="text-align:right;"><button type="button" class="av2-btn av2-btn-outline av2-btn-sm" data-open-contact="' + c.id + '">Xử lý</button></td>'
                    + '</tr>';
            }).join('');
            if (window.AdminApi && typeof window.AdminApi.reveal === 'function') window.AdminApi.reveal(tbody);
        } catch (err) {
            tbody.innerHTML = '<tr><td colspan="7" style="text-align:center; padding:24px; color:var(--av2-status-danger);">' + esc(err.message || 'Không thể tải danh sách liên hệ.') + '</td></tr>';
        }
    }

    function openDetail(id) {
        var c = itemsById[id];
        if (!c) return;
        activeId = id;
        document.getElementById('cdTitle').textContent = 'Yêu cầu #' + c.id + ' · ' + (TOPICS[c.topic] || c.topic);
        document.getElementById('cdMeta').innerHTML =
            '<div><strong>Khách hàng:</strong> ' + esc(c.name) + '</div>'
            + '<div><strong>Email:</strong> ' + esc(c.email) + '</div>'
            + '<div><strong>Mã đơn:</strong> ' + esc(c.orderCode || '—') + '</div>'
            + '<div><strong>Ngày gửi:</strong> ' + esc(c.createdAt || '—') + '</div>';
        document.getElementById('cdMessage').textContent = c.message || '';
        document.getElementById('cdStatus').value = c.status || 'NEW';
        document.getElementById('cdAdminNote').value = c.adminNote || '';
        dialog.showModal();
    }

    tbody.addEventListener('click', function (e) {
        var btn = e.target.closest('[data-open-contact]');
        if (btn) openDetail(Number(btn.getAttribute('data-open-contact')));
    });

    document.getElementById('contactStatusFilter').addEventListener('click', function (e) {
        var btn = e.target.closest('[data-status]');
        if (!btn) return;
        currentStatus = btn.getAttribute('data-status');
        this.querySelectorAll('[data-status]').forEach(function (b) { b.classList.toggle('is-active', b === btn); });
        loadContacts();
    });

    var timer;
    searchEl.addEventListener('input', function () {
        clearTimeout(timer);
        timer = setTimeout(loadContacts, 220);
    });

    document.getElementById('cdCloseBtn').addEventListener('click', function () { dialog.close(); });
    document.getElementById('cdCancelBtn').addEventListener('click', function () { dialog.close(); });

    document.getElementById('cdSaveBtn').addEventListener('click', async function () {
        if (!activeId) return;
        try {
            await window.AdminApi.fetchJson(ctx + '/admin/api/contacts/' + activeId, {
                method: 'PATCH',
                body: JSON.stringify({
                    status: document.getElementById('cdStatus').value,
                    adminNote: document.getElementById('cdAdminNote').value
                })
            });
            dialog.close();
            if (window.AdminToast) window.AdminToast.show('Đã cập nhật yêu cầu #' + activeId, 'success');
            loadContacts();
        } catch (err) {
            if (window.AdminToast) window.AdminToast.show(err.message || 'Lỗi cập nhật', 'error');
        }
    });

    document.getElementById('cdDeleteBtn').addEventListener('click', async function () {
        if (!activeId || !confirm('Xóa yêu cầu #' + activeId + '?')) return;
        try {
            await window.AdminApi.fetchJson(ctx + '/admin/api/contacts/' + activeId, { method: 'DELETE' });
            dialog.close();
            if (window.AdminToast) window.AdminToast.show('Đã xóa yêu cầu #' + activeId, 'success');
            loadContacts();
        } catch (err) {
            if (window.AdminToast) window.AdminToast.show(err.message || 'Lỗi xóa yêu cầu', 'error');
        }
    });

    loadContacts();
})();
</script>
</body>
</html>
