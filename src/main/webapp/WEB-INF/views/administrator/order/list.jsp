<%@ include file="/WEB-INF/views/common/variables.jsp" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Nike Direct — Quản lý Đơn hàng</title>
    <jsp:include page="/WEB-INF/views/administrator/layout/css.jsp" />
</head>
<body data-admin-v2 data-page="orders">
<div class="av2-shell">
    <jsp:include page="/WEB-INF/views/administrator/layout/sidebar.jsp">
        <jsp:param name="activeNav" value="orders" />
    </jsp:include>

    <main class="av2-main">
        <jsp:include page="/WEB-INF/views/administrator/layout/header.jsp">
            <jsp:param name="pageTitle" value="Quản lý Đơn hàng" />
        </jsp:include>

        <div class="av2-content-wrap">
            <!-- Standardized Shadcn Page Header -->
            <div class="av2-page-header">
                <div>
                    <h1 class="av2-page-title">Đơn hàng</h1>
                </div>
                <div class="av2-page-header-actions">
                    <button class="av2-btn av2-btn-outline" id="exportOrdersXlsxBtn" type="button" title="Xuất danh sách đơn hàng ra Excel (.xlsx)">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="7 10 12 15 17 10"/><line x1="12" y1="15" x2="12" y2="3"/>
                        </svg>
                        <span id="exportOrdersXlsxLabel">Xuất Excel (.xlsx)</span>
                    </button>
                    <a class="av2-btn av2-btn-outline" href="${env}/admin/product/list">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <path d="m7.5 4.27 9 5.15"/><path d="M21 8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16Z"/><path d="m3.3 7 8.7 5 8.7-5"/><path d="M12 22V12"/>
                        </svg>
                        <span>Kho hàng</span>
                    </a>
                    <a class="av2-btn av2-btn-primary" href="${env}/admin">Về Dashboard</a>
                </div>
            </div>

            <!-- Unified Divided 4-Stat KPI Strip (shadcnuikit Order List Parity) -->
            <section class="av2-kpi-strip" id="orderKpiGrid" aria-label="Thống kê nhanh đơn hàng">
                <div class="av2-kpi-strip-cell">
                    <div class="av2-kpi-header">
                        <span class="av2-kpi-label">Tổng đơn hàng</span>
                        <svg class="av2-kpi-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <path d="M6 2 3 6v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V6l-3-4Z"/><path d="M3 6h18"/><path d="M16 10a4 4 0 0 1-8 0"/>
                        </svg>
                    </div>
                    <div class="av2-kpi-value" id="kpiTotalOrders">0</div>
                </div>

                <div class="av2-kpi-strip-cell">
                    <div class="av2-kpi-header">
                        <span class="av2-kpi-label">Chờ thanh toán</span>
                        <svg class="av2-kpi-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/>
                        </svg>
                    </div>
                    <div class="av2-kpi-value" id="kpiPendingOrders" style="color:var(--av2-status-warn);">0</div>
                </div>

                <div class="av2-kpi-strip-cell">
                    <div class="av2-kpi-header">
                        <span class="av2-kpi-label">Đang xử lý &amp; Giao</span>
                        <svg class="av2-kpi-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <path d="M14 18V6a2 2 0 0 0-2-2H4a2 2 0 0 0-2 2v11a1 1 0 0 0 1 1h2"/><path d="M15 18H9"/><path d="M19 18h2a1 1 0 0 0 1-1v-3.65a1 1 0 0 0-.22-.624l-3.48-4.35A1 1 0 0 0 17.52 8H14"/><circle cx="17" cy="18" r="2"/><circle cx="7" cy="18" r="2"/>
                        </svg>
                    </div>
                    <div class="av2-kpi-value" id="kpiProcessingOrders" style="color:var(--av2-status-info);">0</div>
                </div>

                <div class="av2-kpi-strip-cell">
                    <div class="av2-kpi-header">
                        <span class="av2-kpi-label">Đã giao</span>
                        <svg class="av2-kpi-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"/><path d="m9 11 3 3L22 4"/>
                        </svg>
                    </div>
                    <div class="av2-kpi-value" id="kpiDeliveredOrders" style="color:var(--av2-status-success);">0</div>
                </div>
            </section>

            <!-- Main Orders Table Card -->
            <section class="av2-card">
                <div class="av2-card-body" style="display:flex; flex-direction:column; gap:14px;">
                    <div class="av2-card-header" style="margin-bottom:0;">
                        <h2 class="av2-card-title">Hàng đợi đơn hàng</h2>
                        <span class="av2-badge av2-badge-neutral" id="orderCountBadge">Đang tải...</span>
                    </div>

                    <!-- Responsive Toolbar: Segmented Tabs + Search + Columns -->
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
                            <input class="av2-input" id="orderSearchInput" type="search" placeholder="Tìm mã đơn, khách hàng, SĐT..." style="flex:1 1 200px; max-width:280px; width:100%;">
                            <button class="av2-btn av2-btn-outline" id="orderColumnToggleBtn" type="button">
                                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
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

<!-- Slide-over Sheet Drawer: Order Inspector -->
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
        <a class="av2-btn av2-btn-primary" id="viewFullOrderDetailBtn" href="${env}/admin/order/1">
            <span>Xem chi tiết đầy đủ</span>
            <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M7 17 17 7"/><path d="M7 7h10v10"/></svg>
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
