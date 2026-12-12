<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" %>
<%@ include file="/WEB-INF/views/common/variables.jsp" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Nike Direct — AI HITL Approval Queue</title>
    <jsp:include page="/WEB-INF/views/administrator/layout/css.jsp" />
</head>
<body data-admin-v2 data-page="ai-hitl">
<div class="av2-shell">
    <jsp:include page="/WEB-INF/views/administrator/layout/sidebar.jsp">
        <jsp:param name="activeNav" value="ai-hitl" />
    </jsp:include>

    <main class="av2-main">
        <jsp:include page="/WEB-INF/views/administrator/layout/header.jsp">
            <jsp:param name="pageTitle" value="Hàng đợi duyệt AI" />
        </jsp:include>

        <div class="av2-content-wrap">
            <div class="av2-page-header">
                <div class="av2-page-header-left">
                    <h1 class="av2-page-title">Hàng đợi duyệt AI</h1>
                </div>
                <div class="av2-page-header-actions">
                    <select id="hitlStatusFilter" class="av2-select" style="width:auto; max-width:100%;" aria-label="Lọc trạng thái HITL">
                        <option value="PENDING_APPROVAL">Chờ phê duyệt</option>
                        <option value="">Tất cả yêu cầu</option>
                        <option value="EXECUTED">Đã thực thi</option>
                        <option value="APPROVED">Đã duyệt</option>
                        <option value="REJECTED">Từ chối</option>
                    </select>
                    <button type="button" class="av2-btn av2-btn-outline" id="hitlRefreshBtn">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <path d="M21 12a9 9 0 0 0-9-9 9.75 9.75 0 0 0-6.74 2.74L3 8"/><path d="M3 3v5h5"/><path d="M3 12a9 9 0 0 0 9 9 9.75 9.75 0 0 0 6.74-2.74L21 16"/><path d="M16 16h5v5"/>
                        </svg>
                        <span>Làm mới</span>
                    </button>
                </div>
            </div>

            <!-- 4 Compact Summary KPI Cards (Frame-0 Skeletons) -->
            <section class="av2-kpi-grid" aria-label="Tổng quan hàng đợi HITL">
                <article class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <span class="av2-kpi-label">Chờ phê duyệt</span>
                        <div class="av2-kpi-value" id="hitlKpiPending"><span class="av2-skeleton av2-sk-kpi-sm" aria-hidden="true"></span></div>
                    </div>
                </article>
                <article class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <span class="av2-kpi-label">Đã thực thi</span>
                        <div class="av2-kpi-value" id="hitlKpiExecuted"><span class="av2-skeleton av2-sk-kpi-sm" aria-hidden="true"></span></div>
                    </div>
                </article>
                <article class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <span class="av2-kpi-label">Đã duyệt</span>
                        <div class="av2-kpi-value" id="hitlKpiApproved"><span class="av2-skeleton av2-sk-kpi-sm" aria-hidden="true"></span></div>
                    </div>
                </article>
                <article class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <span class="av2-kpi-label">Từ chối</span>
                        <div class="av2-kpi-value" id="hitlKpiRejected"><span class="av2-skeleton av2-sk-kpi-sm" aria-hidden="true"></span></div>
                    </div>
                </article>
            </section>

            <!-- HITL Escalations Table Deck -->
            <section class="av2-card">
                <div class="av2-card-body" style="display:flex; flex-direction:column; gap:16px;">
                    <div class="av2-card-header" style="margin-bottom:0;">
                        <h2 class="av2-card-title">Danh sách yêu cầu cần duyệt</h2>
                        <span style="font-family:var(--av2-font-mono); font-size:0.75rem; color:var(--av2-ink-500);" id="hitlCountBadge"><span class="av2-skeleton av2-sk-sub" style="width:76px;" aria-hidden="true"></span></span>
                    </div>

                    <div class="av2-table-wrap">
                        <table class="av2-table">
                            <thead>
                            <tr>
                                <th>ID</th>
                                <th>Tác vụ đề xuất</th>
                                <th>Trạng thái</th>
                                <th>Đơn hàng / Variant</th>
                                <th style="text-align:right;">Giá trị (VNĐ)</th>
                                <th>Tóm tắt hội thoại</th>
                                <th style="text-align:right;">Thao tác</th>
                            </tr>
                            </thead>
                            <tbody id="hitlTableBody">
                            <tr aria-hidden="true"><td><span class="av2-skeleton av2-sk-line-sm" style="width:32px;"></span></td><td><span class="av2-skeleton av2-sk-line" style="width:128px;"></span></td><td><span class="av2-skeleton av2-sk-badge"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:84px;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-line" style="width:84px; margin-left:auto;"></span></td><td><span class="av2-skeleton av2-sk-line" style="width:180px;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-btn" style="margin-left:auto;"></span></td></tr>
                            <tr aria-hidden="true"><td><span class="av2-skeleton av2-sk-line-sm" style="width:32px;"></span></td><td><span class="av2-skeleton av2-sk-line" style="width:112px;"></span></td><td><span class="av2-skeleton av2-sk-badge"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:84px;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-line" style="width:84px; margin-left:auto;"></span></td><td><span class="av2-skeleton av2-sk-line" style="width:156px;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-btn" style="margin-left:auto;"></span></td></tr>
                            <tr aria-hidden="true"><td><span class="av2-skeleton av2-sk-line-sm" style="width:32px;"></span></td><td><span class="av2-skeleton av2-sk-line" style="width:136px;"></span></td><td><span class="av2-skeleton av2-sk-badge"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:84px;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-line" style="width:84px; margin-left:auto;"></span></td><td><span class="av2-skeleton av2-sk-line" style="width:172px;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-btn" style="margin-left:auto;"></span></td></tr>
                            </tbody>
                        </table>
                    </div>
                </div>
            </section>
        </div>
    </main>
</div>

<!-- Shadcn Slide-over Sheet Inspector -->
<div class="av2-drawer-backdrop" id="hitlDrawerBackdrop" aria-hidden="true"></div>
<aside id="hitlInspectorDrawer" class="av2-drawer" hidden aria-hidden="true" aria-labelledby="hitlDrawerTitle" style="visibility:hidden;">
    <header class="av2-drawer-header">
        <div style="min-width:0;">
            <h2 class="av2-drawer-title" id="hitlDrawerTitle">Chi tiết yêu cầu HITL</h2>
            <div class="av2-drawer-sub">Kiểm tra bằng chứng &amp; phê duyệt thực thi MCP</div>
        </div>
        <button type="button" class="av2-drawer-close" id="hitlDrawerClose" aria-label="Đóng bảng kiểm tra">&times;</button>
    </header>
    <div id="hitlDrawerBody" class="av2-drawer-body"></div>
    <footer id="hitlDrawerActions" class="av2-drawer-footer" style="flex-direction:column; align-items:stretch; gap:10px;">
        <div class="av2-form-group">
            <label class="av2-label" for="hitlRationaleInput">Ghi chú quyết định (tùy chọn)</label>
            <input type="text" id="hitlRationaleInput" class="av2-input" placeholder="Nhập lý do phê duyệt hoặc từ chối..." />
        </div>
        <div style="display:flex; gap:8px; justify-content:flex-end; flex-wrap:wrap;">
            <button type="button" id="hitlRejectBtn" class="av2-btn av2-btn-danger" style="flex:1 1 130px;">Từ chối</button>
            <button type="button" id="hitlApproveBtn" class="av2-btn av2-btn-primary" style="flex:1 1 160px;">Phê duyệt &amp; Thực thi</button>
        </div>
    </footer>
</aside>

<jsp:include page="/WEB-INF/views/administrator/layout/js.jsp" />
<script src="${env}/js/admin/v2/ai-hitl-queue.js"></script>
</body>
</html>
