<%@ include file="/WEB-INF/views/common/variables.jsp" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Nike Membership — Quản lý Khách hàng</title>
    <jsp:include page="/WEB-INF/views/administrator/layout/css.jsp" />
</head>
<body data-admin-v2 data-page="users">
<div class="av2-shell">
    <jsp:include page="/WEB-INF/views/administrator/layout/sidebar.jsp">
        <jsp:param name="activeNav" value="users" />
    </jsp:include>

    <main class="av2-main">
        <!-- Top Global Header (Shadcn style) -->
        <jsp:include page="/WEB-INF/views/administrator/layout/header.jsp" />

        <header class="av2-topbar">
            <div class="av2-topbar-inner">
                <div>
                    <div class="av2-eyebrow">
                        <span class="av2-eyebrow-dot"></span>
                        <span>CUSTOMER 360 / NIKE DIRECT MEMBERS</span>
                    </div>
                    <h1 class="av2-page-title">Quản lý Khách hàng & Thành viên</h1>
                    <p class="av2-page-subtitle">Theo dõi tài khoản khách hàng, lịch sử tích lũy chi tiêu LTV và kiểm soát phân quyền quản trị.</p>
                </div>
            </div>
        </header>

        <div class="av2-content-wrap">
            <!-- 4 Double-Bezel KPI Cards -->
            <section class="av2-kpi-grid">
                <div class="av2-bezel">
                    <div class="av2-bezel-core av2-kpi-card">
                        <div class="av2-kpi-header"><span class="av2-kpi-label">Tổng tài khoản</span></div>
                        <div class="av2-kpi-value" id="kpiTotalUsers">0</div>
                        <div class="av2-kpi-sub">Số tài khoản đăng ký trên hệ thống</div>
                    </div>
                </div>
                <div class="av2-bezel">
                    <div class="av2-bezel-core av2-kpi-card">
                        <div class="av2-kpi-header"><span class="av2-kpi-label">Thành viên Nike</span></div>
                        <div class="av2-kpi-value" id="kpiCustomerUsers" style="color:var(--av2-status-info);">0</div>
                        <div class="av2-kpi-sub">Khách hàng tiêu dùng thông thường</div>
                    </div>
                </div>
                <div class="av2-bezel">
                    <div class="av2-bezel-core av2-kpi-card">
                        <div class="av2-kpi-header"><span class="av2-kpi-label">Quản trị viên</span></div>
                        <div class="av2-kpi-value" id="kpiAdminUsers" style="color:var(--av2-status-success);">0</div>
                        <div class="av2-kpi-sub">Tài khoản có quyền vận hành Admin</div>
                    </div>
                </div>
                <div class="av2-bezel">
                    <div class="av2-bezel-core av2-kpi-card">
                        <div class="av2-kpi-header"><span class="av2-kpi-label">Tài khoản bị khóa</span></div>
                        <div class="av2-kpi-value" id="kpiLockedUsers" style="color:var(--av2-status-danger);">0</div>
                        <div class="av2-kpi-sub">Tài khoản bị hạn chế đăng nhập</div>
                    </div>
                </div>
            </section>

            <!-- Table Deck in Double-Bezel -->
            <section class="av2-bezel">
                <div class="av2-bezel-core" style="display:flex; flex-direction:column; gap:20px;">
                    <div style="display:flex; align-items:center; justify-content:space-between; flex-wrap:wrap; gap:12px;">
                        <div>
                            <h3 style="margin:0; font-family:var(--av2-font-heading); font-size:1.15rem; font-weight:700;">Hồ sơ khách hàng & quyền hạn</h3>
                            <p style="margin:4px 0 0; font-size:0.82rem; color:var(--av2-ink-500);">Khóa tài khoản hoặc điều chỉnh quyền quản trị viên trực tiếp.</p>
                        </div>
                        <span class="av2-badge av2-badge-neutral" id="userCountBadge">Đang tải...</span>
                    </div>

                    <div class="av2-toolbar">
                        <div class="av2-chip-row" id="userRoleFilter">
                            <button class="av2-chip is-active" type="button" data-filter="ALL">Tất cả</button>
                            <button class="av2-chip" type="button" data-filter="CUSTOMER">Khách hàng</button>
                            <button class="av2-chip" type="button" data-filter="ADMIN">Quản trị viên</button>
                            <button class="av2-chip" type="button" data-filter="LOCKED">Bị khóa</button>
                        </div>
                        <div style="display:flex; align-items:center; gap:8px;">
                            <input class="av2-input" id="userSearch" type="search" placeholder="Tìm theo username hoặc email..." style="min-width:280px;">
                            <button class="av2-btn av2-btn-outline" id="userColumnToggleBtn" type="button" style="display:flex; align-items:center; gap:6px;">
                                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 3h7a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2h-7m0-18H5a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h7m0-18v18"/></svg>
                                <span>Cột ▾</span>
                            </button>
                        </div>
                    </div>

                    <div class="av2-table-wrap" style="box-shadow:none; border:none; padding:0;">
                        <table class="av2-table" id="userTable">
                            <thead>
                            <tr>
                                <th style="width:40px;">ID</th>
                                <th>THÔNG TIN TÀI KHOẢN</th>
                                <th>VAI TRÒ</th>
                                <th style="text-align:center;">SỐ ĐƠN HÀNG</th>
                                <th style="text-align:right;">TỔNG CHI TIÊU (LTV)</th>
                                <th>NGÀY GIA NHẬP</th>
                                <th>TRẠNG THÁI</th>
                                <th style="text-align:right;">THAO TÁC</th>
                            </tr>
                            </thead>
                            <tbody id="userTableBody">
                            <tr>
                                <td colspan="8" style="text-align:center; padding:36px 0; color:var(--av2-ink-500);">Đang tải dữ liệu người dùng...</td>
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
