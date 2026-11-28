<%@ include file="/WEB-INF/views/common/variables.jsp" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Nike Fulfillment — Quản lý đơn hàng</title>
    <jsp:include page="/WEB-INF/views/administrator/layout/css.jsp" />
</head>
<body data-admin-v2 data-page="orders">
<div class="av2-shell">
    <jsp:include page="/WEB-INF/views/administrator/layout/sidebar.jsp">
        <jsp:param name="activeNav" value="orders" />
    </jsp:include>

    <main class="av2-main">
        <!-- Top Global Header (Shadcn style) -->
        <jsp:include page="/WEB-INF/views/administrator/layout/header.jsp" />

        <header class="av2-topbar">
            <div class="av2-topbar-inner">
                <div>
                    <div class="av2-eyebrow">
                        <span class="av2-eyebrow-dot"></span>
                        <span>COMMERCE / FULFILLMENT PIPELINE</span>
                    </div>
                    <h1 class="av2-page-title">Quản lý Đơn hàng</h1>
                    <p class="av2-page-subtitle">Theo dõi hàng đợi đơn hàng, kiểm tra chi tiết và điều phối vận chuyển trực tiếp.</p>
                </div>
                <div style="display:flex; gap:10px;">
                    <a class="av2-btn av2-btn-outline" href="${env}/admin/product/list">Kho hàng</a>
                    <a class="av2-btn av2-btn-primary" href="${env}/admin">Về Dashboard</a>
                </div>
            </div>
        </header>

        <div class="av2-content-wrap">
            <!-- 4 Double-Bezel KPI Cards -->
            <section class="av2-kpi-grid" id="orderKpiGrid">
                <div class="av2-bezel">
                    <div class="av2-bezel-core av2-kpi-card">
                        <div class="av2-kpi-header">
                            <span class="av2-kpi-label">Tổng đơn hàng</span>
                        </div>
                        <div class="av2-kpi-value" id="kpiTotalOrders">0</div>
                        <div class="av2-kpi-sub">Số đơn đang lưu hành trong hệ thống</div>
                    </div>
                </div>
                <div class="av2-bezel">
                    <div class="av2-bezel-core av2-kpi-card">
                        <div class="av2-kpi-header">
                            <span class="av2-kpi-label">Chờ thanh toán</span>
                        </div>
                        <div class="av2-kpi-value" id="kpiPendingOrders" style="color:var(--av2-status-warn);">0</div>
                        <div class="av2-kpi-sub">Đơn chưa hoàn tất chuyển khoản/VNPay</div>
                    </div>
                </div>
                <div class="av2-bezel">
                    <div class="av2-bezel-core av2-kpi-card">
                        <div class="av2-kpi-header">
                            <span class="av2-kpi-label">Đang xử lý & Giao</span>
                        </div>
                        <div class="av2-kpi-value" id="kpiProcessingOrders" style="color:var(--av2-status-info);">0</div>
                        <div class="av2-kpi-sub">Đơn cần đóng gói và bàn giao đối tác</div>
                    </div>
                </div>
                <div class="av2-bezel">
                    <div class="av2-bezel-core av2-kpi-card">
                        <div class="av2-kpi-header">
                            <span class="av2-kpi-label">Đã giao thành công</span>
                        </div>
                        <div class="av2-kpi-value" id="kpiDeliveredOrders" style="color:var(--av2-status-success);">0</div>
                        <div class="av2-kpi-sub">Đơn hàng hoàn tất chu trình</div>
                    </div>
                </div>
            </section>

            <!-- Main Orders Table Deck in Double-Bezel -->
            <section class="av2-bezel">
                <div class="av2-bezel-core" style="display:flex; flex-direction:column; gap:20px;">
                    <div style="display:flex; align-items:center; justify-content:space-between; flex-wrap:wrap; gap:12px;">
                        <div>
                            <h3 style="margin:0; font-family:var(--av2-font-heading); font-size:1.15rem; font-weight:700;">Hàng đợi đơn hàng vận hành</h3>
                            <p style="margin:4px 0 0; font-size:0.82rem; color:var(--av2-ink-500);">Bấm vào từng đơn hàng để mở ngăn kéo chi tiết mặt hàng và cập nhật trạng thái.</p>
                        </div>
                        <span class="av2-badge av2-badge-neutral" id="orderCountBadge">Đang tải...</span>
                    </div>

                    <!-- Toolbar -->
                    <div class="av2-toolbar">
                        <div class="av2-chip-row" id="statusFilterTabs">
                            <button class="av2-chip is-active" type="button" data-status="ALL">Tất cả</button>
                            <button class="av2-chip" type="button" data-status="PENDING_PAYMENT">Chờ thanh toán</button>
                            <button class="av2-chip" type="button" data-status="PROCESSING">Đang xử lý</button>
                            <button class="av2-chip" type="button" data-status="SHIPPING">Đang giao</button>
                            <button class="av2-chip" type="button" data-status="DELIVERED">Đã giao</button>
                            <button class="av2-chip" type="button" data-status="CANCELLED">Đã hủy</button>
                        </div>
                        <div style="display:flex; align-items:center; gap:8px;">
                            <input class="av2-input" id="orderSearchInput" type="search" placeholder="Tìm theo mã đơn, khách hàng, SĐT..." style="min-width:320px;">
                            <button class="av2-btn av2-btn-outline" id="orderColumnToggleBtn" type="button" style="display:flex; align-items:center; gap:6px;">
                                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 3h7a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2h-7m0-18H5a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h7m0-18v18"/></svg>
                                <span>Cột ▾</span>
                            </button>
                        </div>
                    </div>

                    <!-- Table -->
                    <div class="av2-table-wrap">
                        <table class="av2-table" id="orderTable">
                            <thead>
                            <tr>
                                <th>Mã đơn</th>
                                <th>Thời gian</th>
                                <th>Khách hàng</th>
                                <th>Trạng thái</th>
                                <th>Tổng tiền</th>
                                <th>Vận chuyển</th>
                                <th>Số món</th>
                                <th>Điểm đến</th>
                                <th style="text-align:right;">Thao tác</th>
                            </tr>
                            </thead>
                            <tbody id="orderTableBody">
                            <tr>
                                <td colspan="9" style="text-align:center; padding:32px;">
                                    <div class="av2-skeleton" style="height:32px; max-width:400px; margin:0 auto;"></div>
                                </td>
                            </tr>
                            </tbody>
                        </table>
                    </div>
                </div>
            </section>
        </div>
    </main>
</div>

<!-- 540px Slide-over Sheet Drawer: Order Inspector -->
<aside class="av2-drawer" id="orderDetailDrawer" aria-hidden="true">
    <div class="av2-drawer-header">
        <div>
            <div class="av2-eyebrow" style="margin-bottom:6px;">
                <span class="av2-eyebrow-dot"></span>
                <span>ORDER INSPECTOR</span>
            </div>
            <h2 class="av2-drawer-title" id="drawerOrderTitle">Đơn hàng #--</h2>
        </div>
        <button class="av2-drawer-close" type="button" aria-label="Đóng">&times;</button>
    </div>

    <div class="av2-drawer-body" id="drawerBody">
        <!-- Rendered dynamically by orders.js -->
    </div>

    <div class="av2-drawer-footer">
        <button class="av2-btn av2-btn-outline" id="printOrderBtn" type="button">
            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" style="margin-right:4px;"><polyline points="6 9 6 2 18 2 18 9"></polyline><path d="M6 18H4a2 2 0 0 1-2-2v-5a2 2 0 0 1 2-2h16a2 2 0 0 1 2 2v5a2 2 0 0 1-2 2h-2"></path><rect x="6" y="14" width="12" height="8"></rect></svg>
            In hóa đơn
        </button>
        <button class="av2-btn av2-btn-secondary" id="closeDrawerBtn" type="button">Đóng</button>
    </div>
</aside>

<!-- Hidden print invoice mount container -->
<div id="invoicePrintMount" class="no-print" style="display:none;"></div>

<jsp:include page="/WEB-INF/views/administrator/layout/js.jsp" />
<script src="${env}/js/admin/pages/orders.js"></script>
</body>
</html>
