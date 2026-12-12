<%@ include file="/WEB-INF/views/common/variables.jsp" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Nike Direct — Quản lý Khách hàng 360</title>
    <jsp:include page="/WEB-INF/views/administrator/layout/css.jsp" />
</head>
<body data-admin-v2 data-page="users">
<div class="av2-shell">
    <jsp:include page="/WEB-INF/views/administrator/layout/sidebar.jsp">
        <jsp:param name="activeNav" value="users" />
    </jsp:include>

    <main class="av2-main">
        <jsp:include page="/WEB-INF/views/administrator/layout/header.jsp">
            <jsp:param name="pageTitle" value="Khách hàng" />
        </jsp:include>

        <div class="av2-content-wrap">
            <div class="av2-page-header">
                <div class="av2-page-header-left">
                    <h1 class="av2-page-title">Khách hàng</h1>
                </div>
                <div class="av2-page-header-actions">
                    <span style="font-family:var(--av2-font-mono); font-size:0.75rem; color:var(--av2-ink-500);" id="userCountBadge"><span class="av2-skeleton av2-sk-sub" style="width:88px;" aria-hidden="true"></span></span>
                </div>
            </div>

            <!-- Compact 4-Card KPI Grid (Frame-0 Skeletons) -->
            <section class="av2-kpi-grid" aria-label="Chỉ số khách hàng & thành viên">
                <article class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <span class="av2-kpi-label">Tổng tài khoản</span>
                        <div class="av2-kpi-value" id="kpiTotalUsers"><span class="av2-skeleton av2-sk-kpi-sm" aria-hidden="true"></span></div>
                    </div>
                </article>
                <article class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <span class="av2-kpi-label">Thành viên</span>
                        <div class="av2-kpi-value" id="kpiCustomerUsers"><span class="av2-skeleton av2-sk-kpi-sm" aria-hidden="true"></span></div>
                    </div>
                </article>
                <article class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <span class="av2-kpi-label">Quản trị viên</span>
                        <div class="av2-kpi-value" id="kpiAdminUsers"><span class="av2-skeleton av2-sk-kpi-sm" aria-hidden="true"></span></div>
                    </div>
                </article>
                <article class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <span class="av2-kpi-label">Bị khóa</span>
                        <div class="av2-kpi-value" id="kpiLockedUsers"><span class="av2-skeleton av2-sk-kpi-sm" aria-hidden="true"></span></div>
                    </div>
                </article>
            </section>

            <!-- Users Data Table Card -->
            <section class="av2-card">
                <div class="av2-card-body" style="display:flex; flex-direction:column; gap:16px;">
                    <div class="av2-card-header" style="margin-bottom:0;">
                        <h2 class="av2-card-title">Danh sách tài khoản</h2>
                    </div>

                    <div class="av2-toolbar">
                        <div class="av2-tabs-list" id="userRoleFilter" role="tablist" aria-label="Lọc vai trò tài khoản">
                            <button class="av2-tabs-trigger av2-chip is-active" type="button" data-filter="ALL">Tất cả</button>
                            <button class="av2-tabs-trigger av2-chip" type="button" data-filter="CUSTOMER">Khách hàng</button>
                            <button class="av2-tabs-trigger av2-chip" type="button" data-filter="ADMIN">Quản trị viên</button>
                            <button class="av2-tabs-trigger av2-chip" type="button" data-filter="LOCKED">Bị khóa</button>
                        </div>
                        <div style="display:flex; align-items:center; gap:8px; flex:1 1 220px; justify-content:flex-end; flex-wrap:wrap; min-width:0;">
                            <input class="av2-input" id="userSearch" type="search" placeholder="Tìm theo tên hoặc email" style="flex:1 1 180px; max-width:280px; min-width:0;">
                            <button class="av2-btn av2-btn-outline" id="userColumnToggleBtn" type="button">
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                    <path d="M12 3h7a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2h-7m0-18H5a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h7m0-18v18"/>
                                </svg>
                                <span>Cột</span>
                            </button>
                        </div>
                    </div>

                    <div class="av2-table-wrap">
                        <table class="av2-table" id="userTable">
                            <thead>
                            <tr>
                                <th style="width:48px;">ID</th>
                                <th>Thông tin tài khoản</th>
                                <th>Vai trò</th>
                                <th style="text-align:center;">Số đơn hàng</th>
                                <th style="text-align:right;">Tổng chi tiêu (LTV)</th>
                                <th>Ngày gia nhập</th>
                                <th>Trạng thái</th>
                                <th style="text-align:right;">Thao tác</th>
                            </tr>
                            </thead>
                            <tbody id="userTableBody">
                            <tr aria-hidden="true"><td><span class="av2-skeleton av2-sk-line-sm" style="width:28px;"></span></td><td><div class="av2-sk-cell-media"><span class="av2-skeleton av2-sk-avatar"></span><div class="av2-sk-stack"><span class="av2-skeleton av2-sk-line" style="width:112px;"></span><span class="av2-skeleton av2-sk-line-sm" style="width:140px;"></span></div></div></td><td><span class="av2-skeleton av2-sk-badge"></span></td><td style="text-align:center;"><span class="av2-skeleton av2-sk-line-sm" style="width:28px; margin:0 auto;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-line" style="width:84px; margin-left:auto;"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:88px;"></span></td><td><span class="av2-skeleton av2-sk-badge"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-btn" style="margin-left:auto;"></span></td></tr>
                            <tr aria-hidden="true"><td><span class="av2-skeleton av2-sk-line-sm" style="width:28px;"></span></td><td><div class="av2-sk-cell-media"><span class="av2-skeleton av2-sk-avatar"></span><div class="av2-sk-stack"><span class="av2-skeleton av2-sk-line" style="width:96px;"></span><span class="av2-skeleton av2-sk-line-sm" style="width:132px;"></span></div></div></td><td><span class="av2-skeleton av2-sk-badge"></span></td><td style="text-align:center;"><span class="av2-skeleton av2-sk-line-sm" style="width:28px; margin:0 auto;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-line" style="width:84px; margin-left:auto;"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:88px;"></span></td><td><span class="av2-skeleton av2-sk-badge"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-btn" style="margin-left:auto;"></span></td></tr>
                            <tr aria-hidden="true"><td><span class="av2-skeleton av2-sk-line-sm" style="width:28px;"></span></td><td><div class="av2-sk-cell-media"><span class="av2-skeleton av2-sk-avatar"></span><div class="av2-sk-stack"><span class="av2-skeleton av2-sk-line" style="width:124px;"></span><span class="av2-skeleton av2-sk-line-sm" style="width:148px;"></span></div></div></td><td><span class="av2-skeleton av2-sk-badge"></span></td><td style="text-align:center;"><span class="av2-skeleton av2-sk-line-sm" style="width:28px; margin:0 auto;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-line" style="width:84px; margin-left:auto;"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:88px;"></span></td><td><span class="av2-skeleton av2-sk-badge"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-btn" style="margin-left:auto;"></span></td></tr>
                            <tr aria-hidden="true"><td><span class="av2-skeleton av2-sk-line-sm" style="width:28px;"></span></td><td><div class="av2-sk-cell-media"><span class="av2-skeleton av2-sk-avatar"></span><div class="av2-sk-stack"><span class="av2-skeleton av2-sk-line" style="width:104px;"></span><span class="av2-skeleton av2-sk-line-sm" style="width:128px;"></span></div></div></td><td><span class="av2-skeleton av2-sk-badge"></span></td><td style="text-align:center;"><span class="av2-skeleton av2-sk-line-sm" style="width:28px; margin:0 auto;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-line" style="width:84px; margin-left:auto;"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:88px;"></span></td><td><span class="av2-skeleton av2-sk-badge"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-btn" style="margin-left:auto;"></span></td></tr>
                            </tbody>
                        </table>
                    </div>
                </div>
            </section>
        </div>
    </main>
</div>

<jsp:include page="/WEB-INF/views/administrator/layout/js.jsp" />
<script src="${env}/js/admin/pages/users.js"></script>
</body>
</html>
