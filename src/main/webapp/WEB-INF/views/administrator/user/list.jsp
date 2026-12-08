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
            <jsp:param name="pageTitle" value="Khách hàng 360" />
        </jsp:include>

        <div class="av2-content-wrap">
            <!-- Single Clean Page Action Header -->
            <div class="av2-page-header">
                <div class="av2-page-header-left">
                    <h1 class="av2-page-title">Khách hàng 360</h1>
                </div>
                <div class="av2-page-header-actions">
                    <span class="av2-badge av2-badge-neutral" id="userCountBadge">Đang tải...</span>
                </div>
            </div>

            <!-- Compact 4-Card KPI Grid -->
            <section class="av2-kpi-grid" aria-label="Chỉ số khách hàng & thành viên">
                <div class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <div class="av2-kpi-header">
                            <span class="av2-kpi-label">Tổng tài khoản</span>
                            <svg class="av2-kpi-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                <path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M22 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/>
                            </svg>
                        </div>
                        <div class="av2-kpi-value" id="kpiTotalUsers">0</div>
                    </div>
                </div>

                <div class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <div class="av2-kpi-header">
                            <span class="av2-kpi-label">Thành viên</span>
                            <svg class="av2-kpi-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                <path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><polyline points="16 11 18 13 22 9"/>
                            </svg>
                        </div>
                        <div class="av2-kpi-value" id="kpiCustomerUsers" style="color:var(--av2-status-info);">0</div>
                    </div>
                </div>

                <div class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <div class="av2-kpi-header">
                            <span class="av2-kpi-label">Quản trị viên</span>
                            <svg class="av2-kpi-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10"/><path d="m9 12 2 2 4-4"/>
                            </svg>
                        </div>
                        <div class="av2-kpi-value" id="kpiAdminUsers" style="color:var(--av2-status-success);">0</div>
                    </div>
                </div>

                <div class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <div class="av2-kpi-header">
                            <span class="av2-kpi-label">Bị khóa</span>
                            <svg class="av2-kpi-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                <rect width="18" height="11" x="3" y="11" rx="2" ry="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/>
                            </svg>
                        </div>
                        <div class="av2-kpi-value" id="kpiLockedUsers" style="color:var(--av2-status-danger);">0</div>
                    </div>
                </div>
            </section>

            <!-- Users Data Table Card -->
            <section class="av2-card">
                <div class="av2-card-body" style="display:flex; flex-direction:column; gap:14px;">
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
                            <input class="av2-input" id="userSearch" type="search" placeholder="Tìm theo username hoặc email..." style="flex:1 1 180px; max-width:280px; min-width:0;">
                            <button class="av2-btn av2-btn-outline" id="userColumnToggleBtn" type="button">
                                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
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
                            <tr>
                                <td colspan="8" style="text-align:center; padding:36px 12px; color:var(--av2-ink-500);">Đang tải dữ liệu người dùng...</td>
                            </tr>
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
