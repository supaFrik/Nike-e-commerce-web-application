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
            <jsp:param name="pageTitle" value="AI HITL Queue" />
        </jsp:include>

        <div class="av2-content-wrap">
            <!-- Single Clean Page Action Header -->
            <div class="av2-page-header">
                <div class="av2-page-header-left">
                    <h1 class="av2-page-title">AI HITL Queue</h1>
                </div>
                <div class="av2-page-header-actions">
                    <select id="hitlStatusFilter" class="av2-select" style="width:auto; max-width:100%;" aria-label="Lọc trạng thái HITL">
                        <option value="PENDING_APPROVAL">Chờ phê duyệt (Pending)</option>
                        <option value="">Tất cả yêu cầu (All)</option>
                        <option value="EXECUTED">Đã thực thi (Executed)</option>
                        <option value="APPROVED">Đã duyệt (Approved)</option>
                        <option value="REJECTED">Từ chối (Rejected)</option>
                    </select>
                    <button type="button" class="av2-btn av2-btn-outline" id="hitlRefreshBtn">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <path d="M21 12a9 9 0 0 0-9-9 9.75 9.75 0 0 0-6.74 2.74L3 8"/><path d="M3 3v5h5"/><path d="M3 12a9 9 0 0 0 9 9 9.75 9.75 0 0 0 6.74-2.74L21 16"/><path d="M16 16h5v5"/>
                        </svg>
                        <span>Làm mới</span>
                    </button>
                </div>
            </div>

            <!-- 4 Compact Summary KPI Cards -->
            <section class="av2-kpi-grid" aria-label="Tổng quan hàng đợi HITL">
                <div class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <div class="av2-kpi-header">
                            <span class="av2-kpi-label">Chờ phê duyệt</span>
                            <svg class="av2-kpi-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10"/><path d="M12 8v4"/><path d="M12 16h.01"/>
                            </svg>
                        </div>
                        <div class="av2-kpi-value" id="hitlKpiPending" style="color:var(--av2-status-warn);">0</div>
                    </div>
                </div>

                <div class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <div class="av2-kpi-header">
                            <span class="av2-kpi-label">Đã thực thi</span>
                            <svg class="av2-kpi-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                <path d="M13 2 3 14h9l-1 8 10-12h-9l1-8z"/>
                            </svg>
                        </div>
                        <div class="av2-kpi-value" id="hitlKpiExecuted" style="color:var(--av2-status-success);">0</div>
                    </div>
                </div>

                <div class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <div class="av2-kpi-header">
                            <span class="av2-kpi-label">Đã duyệt</span>
                            <svg class="av2-kpi-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                <path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"/><path d="m9 11 3 3L22 4"/>
                            </svg>
                        </div>
                        <div class="av2-kpi-value" id="hitlKpiApproved">0</div>
                    </div>
                </div>

                <div class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <div class="av2-kpi-header">
                            <span class="av2-kpi-label">Từ chối</span>
                            <svg class="av2-kpi-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                <circle cx="12" cy="12" r="10"/><path d="m15 9-6 6"/><path d="m9 9 6 6"/>
                            </svg>
                        </div>
                        <div class="av2-kpi-value" id="hitlKpiRejected" style="color:var(--av2-status-danger);">0</div>
                    </div>
                </div>
            </section>

            <!-- HITL Escalations Table Deck -->
            <section class="av2-card">
                <div class="av2-card-body" style="display:flex; flex-direction:column; gap:14px;">
                    <div class="av2-card-header" style="margin-bottom:0;">
                        <h2 class="av2-card-title">Danh sách yêu cầu HITL</h2>
                        <span class="av2-badge av2-badge-neutral" id="hitlCountBadge">Đang tải...</span>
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
                            <tr>
                                <td colspan="7" style="padding:32px 12px; text-align:center; color:var(--av2-ink-500);">Đang tải danh sách yêu cầu phê duyệt...</td>
                            </tr>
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
