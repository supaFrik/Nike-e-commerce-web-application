<%@ include file="/WEB-INF/views/common/variables.jsp" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Nike Direct — Quản lý Đơn hàng</title>
    <jsp:include page="/WEB-INF/views/administrator/layout/css.jsp" />
    <style>
        #orderTable th,
        #orderTable td {
            padding: 10px 8px;
        }
    </style>
</head>
<body data-admin-v2 data-page="orders">
<div class="av2-shell">
    <jsp:include page="/WEB-INF/views/administrator/layout/sidebar.jsp">
        <jsp:param name="activeNav" value="orders" />
    </jsp:include>

    <main class="av2-main">
        <jsp:include page="/WEB-INF/views/administrator/layout/header.jsp">
            <jsp:param name="pageTitle" value="Đơn hàng" />
        </jsp:include>

        <div class="av2-content-wrap">
            <!-- Page Header -->
            <div class="av2-page-header">
                <div>
                    <h1 class="av2-page-title">Đơn hàng</h1>
                </div>
                <div class="av2-page-header-actions">
                    <a class="av2-btn av2-btn-outline" href="${env}/admin/product/list">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <path d="m7.5 4.27 9 5.15"/><path d="M21 8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16Z"/><path d="m3.3 7 8.7 5 8.7-5"/><path d="M12 22V12"/>
                        </svg>
                        <span>Kho hàng</span>
                    </a>
                    <button class="av2-btn av2-btn-primary" id="exportOrdersXlsxBtn" type="button" title="Xuất danh sách đơn hàng ra Excel (.xlsx)">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="7 10 12 15 17 10"/><line x1="12" y1="15" x2="12" y2="3"/>
                        </svg>
                        <span id="exportOrdersXlsxLabel">Xuất Excel (.xlsx)</span>
                    </button>
                </div>
            </div>

            <!-- Consistent 4-Card KPI Grid (Frame-0 Skeletons) -->
            <section class="av2-kpi-grid" id="orderKpiGrid" aria-label="Thống kê đơn hàng">
                <article class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <span class="av2-kpi-label">Tổng đơn hàng</span>
                        <div class="av2-kpi-value" id="kpiTotalOrders"><span class="av2-skeleton av2-sk-kpi-sm" aria-hidden="true"></span></div>
                    </div>
                </article>
                <article class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <span class="av2-kpi-label">Chờ thanh toán</span>
                        <div class="av2-kpi-value" id="kpiPendingOrders"><span class="av2-skeleton av2-sk-kpi-sm" aria-hidden="true"></span></div>
                    </div>
                </article>
                <article class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <span class="av2-kpi-label">Đang xử lý &amp; Giao</span>
                        <div class="av2-kpi-value" id="kpiProcessingOrders"><span class="av2-skeleton av2-sk-kpi-sm" aria-hidden="true"></span></div>
                    </div>
                </article>
                <article class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <span class="av2-kpi-label">Đã giao</span>
                        <div class="av2-kpi-value" id="kpiDeliveredOrders"><span class="av2-skeleton av2-sk-kpi-sm" aria-hidden="true"></span></div>
                    </div>
                </article>
            </section>

            <!-- Main Orders Table Card -->
            <section class="av2-card">
                <div class="av2-card-body" style="display:flex; flex-direction:column; gap:16px;">
                    <div class="av2-card-header" style="margin-bottom:0;">
                        <h2 class="av2-card-title">Hàng đợi đơn hàng</h2>
                        <span style="font-family:var(--av2-font-mono); font-size:0.75rem; color:var(--av2-ink-500);" id="orderCountBadge"><span class="av2-skeleton av2-sk-sub" style="width:88px;" aria-hidden="true"></span></span>
                    </div>

                    <!-- Responsive Toolbar -->
                    <div class="av2-toolbar">
                        <div class="av2-tabs-list" id="statusFilterTabs" role="tablist" aria-label="Bộ lọc trạng thái đơn hàng">
                            <button class="av2-tabs-trigger is-active" type="button" data-status="ALL">Tất cả</button>
                            <button class="av2-tabs-trigger" type="button" data-status="PENDING_PAYMENT">Chờ thanh toán</button>
                            <button class="av2-tabs-trigger" type="button" data-status="PROCESSING">Đang xử lý</button>
                            <button class="av2-tabs-trigger" type="button" data-status="SHIPPING">Đang giao</button>
                            <button class="av2-tabs-trigger" type="button" data-status="DELIVERED">Đã giao</button>
                            <button class="av2-tabs-trigger" type="button" data-status="CANCELLED">Đã hủy</button>
                        </div>

                        <div style="display:flex; align-items:center; gap:8px; flex-wrap:wrap; flex:1 1 220px; justify-content:flex-end;">
                            <input class="av2-input" id="orderSearchInput" type="search" placeholder="Tìm mã đơn, khách, SĐT" style="flex:1 1 200px; max-width:280px; width:100%;">
                            <button class="av2-btn av2-btn-outline" id="orderColumnToggleBtn" type="button">
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                    <rect width="18" height="18" x="3" y="3" rx="2"/><path d="M9 3v18"/><path d="M15 3v18"/>
                                </svg>
                                <span>Cột</span>
                            </button>
                        </div>
                    </div>

                    <!-- Data Table -->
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
                            <tr aria-hidden="true"><td><span class="av2-skeleton av2-sk-line" style="width:36px;"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:92px;"></span></td><td><div class="av2-sk-stack"><span class="av2-skeleton av2-sk-line" style="width:112px;"></span><span class="av2-skeleton av2-sk-line-sm" style="width:84px;"></span></div></td><td><span class="av2-skeleton av2-sk-badge"></span></td><td><span class="av2-skeleton av2-sk-line" style="width:84px;"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:96px;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-line-sm" style="width:24px; margin-left:auto;"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:80px;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-btn" style="margin-left:auto;"></span></td></tr>
                            <tr aria-hidden="true"><td><span class="av2-skeleton av2-sk-line" style="width:36px;"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:92px;"></span></td><td><div class="av2-sk-stack"><span class="av2-skeleton av2-sk-line" style="width:96px;"></span><span class="av2-skeleton av2-sk-line-sm" style="width:80px;"></span></div></td><td><span class="av2-skeleton av2-sk-badge"></span></td><td><span class="av2-skeleton av2-sk-line" style="width:84px;"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:88px;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-line-sm" style="width:24px; margin-left:auto;"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:72px;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-btn" style="margin-left:auto;"></span></td></tr>
                            <tr aria-hidden="true"><td><span class="av2-skeleton av2-sk-line" style="width:36px;"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:92px;"></span></td><td><div class="av2-sk-stack"><span class="av2-skeleton av2-sk-line" style="width:124px;"></span><span class="av2-skeleton av2-sk-line-sm" style="width:84px;"></span></div></td><td><span class="av2-skeleton av2-sk-badge"></span></td><td><span class="av2-skeleton av2-sk-line" style="width:84px;"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:104px;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-line-sm" style="width:24px; margin-left:auto;"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:88px;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-btn" style="margin-left:auto;"></span></td></tr>
                            <tr aria-hidden="true"><td><span class="av2-skeleton av2-sk-line" style="width:36px;"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:92px;"></span></td><td><div class="av2-sk-stack"><span class="av2-skeleton av2-sk-line" style="width:104px;"></span><span class="av2-skeleton av2-sk-line-sm" style="width:76px;"></span></div></td><td><span class="av2-skeleton av2-sk-badge"></span></td><td><span class="av2-skeleton av2-sk-line" style="width:84px;"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:92px;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-line-sm" style="width:24px; margin-left:auto;"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:76px;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-btn" style="margin-left:auto;"></span></td></tr>
                            <tr aria-hidden="true"><td><span class="av2-skeleton av2-sk-line" style="width:36px;"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:92px;"></span></td><td><div class="av2-sk-stack"><span class="av2-skeleton av2-sk-line" style="width:116px;"></span><span class="av2-skeleton av2-sk-line-sm" style="width:84px;"></span></div></td><td><span class="av2-skeleton av2-sk-badge"></span></td><td><span class="av2-skeleton av2-sk-line" style="width:84px;"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:96px;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-line-sm" style="width:24px; margin-left:auto;"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:84px;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-btn" style="margin-left:auto;"></span></td></tr>
                            </tbody>
                        </table>
                    </div>
                </div>
            </section>
        </div>
    </main>
</div>

<!-- Slide-over Sheet Drawer: Order Inspector -->
<aside class="av2-drawer" id="orderDetailDrawer" aria-hidden="true">
    <div class="av2-drawer-header">
        <div>
            <div class="av2-eyebrow" style="margin-bottom:8px;">
                <span class="av2-eyebrow-dot"></span>
                <span>Chi tiết đơn hàng</span>
            </div>
            <h2 class="av2-drawer-title" id="drawerOrderTitle">Đơn hàng #--</h2>
        </div>
        <button class="av2-drawer-close" type="button" aria-label="Đóng">&times;</button>
    </div>

    <div class="av2-drawer-body" id="drawerBody">
        <!-- Rendered dynamically by orders.js -->
    </div>

    <div class="av2-drawer-footer">
        <a class="av2-btn av2-btn-primary" id="viewFullOrderDetailBtn" href="${env}/admin/order/1">
            <span>Xem trang chi tiết</span>
        </a>
        <button class="av2-btn av2-btn-outline" id="printOrderBtn" type="button">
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
