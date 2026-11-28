<%@ include file="/WEB-INF/views/common/variables.jsp" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Nike Direct — Tổng quan</title>
    <jsp:include page="/WEB-INF/views/administrator/layout/css.jsp" />
</head>
<body data-admin-v2 data-page="dashboard">
<div class="av2-shell">
    <jsp:include page="/WEB-INF/views/administrator/layout/sidebar.jsp">
        <jsp:param name="activeNav" value="dashboard" />
    </jsp:include>

    <main class="av2-main">
        <jsp:include page="/WEB-INF/views/administrator/layout/header.jsp" />

        <div class="av2-content-wrap" style="padding:24px 28px;">
            <!-- Topbar Title & Actions -->
            <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:16px; margin-bottom:20px;">
                <div>
                    <h1 class="av2-page-title" style="margin:0; font-size:1.5rem; font-weight:700; letter-spacing:-0.02em;">Tổng quan</h1>
                </div>
                <div style="display:flex; align-items:center; gap:8px;">
                    <button class="av2-btn av2-btn-outline" id="dateRangePickerBtn" type="button" style="font-size:0.8rem; font-family:var(--av2-font-mono);">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect width="18" height="18" x="3" y="4" rx="2" ry="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/></svg>
                        <span>31 Th10 2026 - 27 Th11 2026</span>
                    </button>
                    <button class="av2-btn av2-btn-primary" id="exportDashboardReportBtn" type="button" style="font-size:0.8rem;">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="7 10 12 15 17 10"/><line x1="12" y1="15" x2="12" y2="3"/></svg>
                        <span>Xuất báo cáo</span>
                    </button>
                </div>
            </div>

            <!-- 4 Clean Standard KPI Cards -->
            <section class="av2-kpi-grid" id="dashboardKpiGrid" style="margin-bottom:20px;">
                <!-- KPI 1: Net Revenue -->
                <div class="av2-card">
                    <div class="av2-card-body av2-kpi-card" style="padding:16px 18px;">
                        <div class="av2-kpi-header">
                            <span class="av2-kpi-label">Doanh thu</span>
                            <span style="font-family:var(--av2-font-mono); color:var(--av2-ink-400); font-weight:600; font-size:0.85rem;">₫</span>
                        </div>
                        <div class="av2-kpi-value" id="kpiNetRevenue" style="font-size:1.85rem;">0 ₫</div>
                        <div style="display:flex; justify-content:space-between; align-items:center; font-size:0.75rem;">
                            <span id="kpiGrossSub" style="color:var(--av2-ink-500);">Tổng gộp: 0 ₫</span>
                            <span class="av2-badge av2-badge-success" style="padding:1px 6px; font-size:0.7rem;">+18.4%</span>
                        </div>
                    </div>
                </div>

                <!-- KPI 2: Average Order Value (AOV) -->
                <div class="av2-card">
                    <div class="av2-card-body av2-kpi-card" style="padding:16px 18px;">
                        <div class="av2-kpi-header">
                            <span class="av2-kpi-label">AOV</span>
                            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" style="color:var(--av2-ink-400);"><circle cx="8" cy="21" r="1"/><circle cx="19" cy="21" r="1"/><path d="M2.05 2.05h2l2.66 12.42a2 2 0 0 0 2 1.58h9.78a2 2 0 0 0 1.95-1.57l1.65-7.43H5.12"/></svg>
                        </div>
                        <div class="av2-kpi-value" id="kpiAov" style="font-size:1.85rem;">1.850.000 ₫</div>
                        <div style="display:flex; justify-content:space-between; align-items:center; font-size:0.75rem;">
                            <span style="color:var(--av2-ink-500);">Mục tiêu: 1.5M ₫</span>
                            <span class="av2-badge av2-badge-success" style="padding:1px 6px; font-size:0.7rem;">+8.2%</span>
                        </div>
                    </div>
                </div>

                <!-- KPI 3: Fulfillment SLA % -->
                <div class="av2-card">
                    <div class="av2-card-body av2-kpi-card" style="padding:16px 18px;">
                        <div class="av2-kpi-header">
                            <span class="av2-kpi-label">Tỷ lệ SLA</span>
                            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" style="color:var(--av2-ink-400);"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/><path d="m9 12 2 2 4-4"/></svg>
                        </div>
                        <div class="av2-kpi-value" id="kpiFulfillmentSla" style="font-size:1.85rem;">98.6%</div>
                        <div style="display:flex; justify-content:space-between; align-items:center; font-size:0.75rem;">
                            <span id="kpiPendingBadge" class="av2-badge av2-badge-warn" style="font-size:0.7rem; padding:1px 6px;">3 chờ xuất</span>
                            <span class="av2-badge av2-badge-success" style="padding:1px 6px; font-size:0.7rem;">≥95% chuẩn</span>
                        </div>
                    </div>
                </div>

                <!-- KPI 4: Units in Stock -->
                <div class="av2-card">
                    <div class="av2-card-body av2-kpi-card" style="padding:16px 18px;">
                        <div class="av2-kpi-header">
                            <span class="av2-kpi-label">Tồn kho</span>
                            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" style="color:var(--av2-ink-400);"><path d="M21 8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16Z"/><path d="m3.3 7 8.7 5 8.7-5"/><path d="M12 22V12"/></svg>
                        </div>
                        <div class="av2-kpi-value" id="kpiTotalStock" style="font-size:1.85rem;">11.372</div>
                        <div style="display:flex; justify-content:space-between; align-items:center; font-size:0.75rem;">
                            <span id="kpiLowStockBadge" class="av2-badge av2-badge-neutral" style="font-size:0.7rem; padding:1px 6px;">2 mã sắp hết</span>
                            <span style="color:var(--av2-ink-500);" id="kpiProductCount">48 sản phẩm</span>
                        </div>
                    </div>
                </div>
            </section>

            <!-- Row 1: Daily Dispatch Volume & Fulfillment Status Mix -->
            <section class="av2-bento-grid" style="margin-bottom:20px;">
                <!-- Daily Dispatch Volume with Interactive Y-Axis Tooltips -->
                <article class="av2-card av2-col-6">
                    <div class="av2-card-body" style="height:100%; display:flex; flex-direction:column; padding:18px 20px;">
                        <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:12px;">
                            <div>
                                <h3 style="margin:0; font-size:0.95rem; font-weight:600; color:var(--av2-ink-950);">Khối lượng xuất kho</h3>
                                <p style="margin:2px 0 0; font-size:0.75rem; color:var(--av2-ink-500);">7 ngày gần nhất · Tổng 418 kiện (+14%)</p>
                            </div>
                            <div style="display:flex; align-items:center; gap:12px; font-size:0.75rem;">
                                <span style="display:inline-flex; align-items:center; gap:6px;">
                                    <span style="width:8px; height:8px; border-radius:2px; background:var(--av2-ink-950);"></span>
                                    <span>Chuẩn (312)</span>
                                </span>
                                <span style="display:inline-flex; align-items:center; gap:6px;">
                                    <span style="width:8px; height:8px; border-radius:2px; background:#94a3b8;"></span>
                                    <span>Hỏa tốc (106)</span>
                                </span>
                            </div>
                        </div>

                        <!-- Bar Chart with Calibrated Y-Axis -->
                        <div class="av2-chart-with-yaxis" style="position:relative;" id="dispatchChartWrap">
                            <!-- Y-Axis Ticks -->
                            <div class="av2-chart-yaxis">
                                <span>100</span>
                                <span>75</span>
                                <span>50</span>
                                <span>25</span>
                                <span>0</span>
                            </div>

                            <!-- Plot Area with Gridlines and Columns -->
                            <div class="av2-chart-plot-area">
                                <div class="av2-chart-gridlines">
                                    <div class="av2-chart-gridline"></div>
                                    <div class="av2-chart-gridline"></div>
                                    <div class="av2-chart-gridline"></div>
                                    <div class="av2-chart-gridline"></div>
                                    <div class="av2-chart-gridline"></div>
                                </div>

                                <div class="av2-dispatch-bars" id="dispatchBarsContainer">
                                    <div class="av2-dispatch-col" data-day="Thứ 2" data-std="62" data-exp="22" style="cursor:pointer;">
                                        <div class="av2-dispatch-pair">
                                            <div class="av2-dispatch-bar-std" style="height:62%;"></div>
                                            <div class="av2-dispatch-bar-exp" style="height:22%;"></div>
                                        </div>
                                        <span class="av2-dispatch-day">T2</span>
                                    </div>
                                    <div class="av2-dispatch-col" data-day="Thứ 3" data-std="78" data-exp="28" style="cursor:pointer;">
                                        <div class="av2-dispatch-pair">
                                            <div class="av2-dispatch-bar-std" style="height:78%;"></div>
                                            <div class="av2-dispatch-bar-exp" style="height:28%;"></div>
                                        </div>
                                        <span class="av2-dispatch-day">T3</span>
                                    </div>
                                    <div class="av2-dispatch-col" data-day="Thứ 4" data-std="55" data-exp="18" style="cursor:pointer;">
                                        <div class="av2-dispatch-pair">
                                            <div class="av2-dispatch-bar-std" style="height:55%;"></div>
                                            <div class="av2-dispatch-bar-exp" style="height:18%;"></div>
                                        </div>
                                        <span class="av2-dispatch-day">T4</span>
                                    </div>
                                    <div class="av2-dispatch-col" data-day="Thứ 5" data-std="84" data-exp="35" style="cursor:pointer;">
                                        <div class="av2-dispatch-pair">
                                            <div class="av2-dispatch-bar-std" style="height:84%;"></div>
                                            <div class="av2-dispatch-bar-exp" style="height:35%;"></div>
                                        </div>
                                        <span class="av2-dispatch-day">T5</span>
                                    </div>
                                    <div class="av2-dispatch-col" data-day="Thứ 6" data-std="92" data-exp="40" style="cursor:pointer;">
                                        <div class="av2-dispatch-pair">
                                            <div class="av2-dispatch-bar-std" style="height:92%;"></div>
                                            <div class="av2-dispatch-bar-exp" style="height:40%;"></div>
                                        </div>
                                        <span class="av2-dispatch-day">T6</span>
                                    </div>
                                    <div class="av2-dispatch-col" data-day="Thứ 7" data-std="98" data-exp="45" style="cursor:pointer;">
                                        <div class="av2-dispatch-pair">
                                            <div class="av2-dispatch-bar-std" style="height:98%;"></div>
                                            <div class="av2-dispatch-bar-exp" style="height:45%;"></div>
                                        </div>
                                        <span class="av2-dispatch-day">T7</span>
                                    </div>
                                    <div class="av2-dispatch-col" data-day="Chủ nhật" data-std="70" data-exp="30" style="cursor:pointer;">
                                        <div class="av2-dispatch-pair">
                                            <div class="av2-dispatch-bar-std" style="height:70%;"></div>
                                            <div class="av2-dispatch-bar-exp" style="height:30%;"></div>
                                        </div>
                                        <span class="av2-dispatch-day">CN</span>
                                    </div>
                                </div>
                            </div>

                            <!-- Interactive Tooltip -->
                            <div id="dispatchTooltip" style="position:absolute; display:none; background:var(--av2-surface-obsidian); color:#ffffff; padding:6px 10px; border-radius:6px; font-size:0.75rem; pointer-events:none; z-index:30; box-shadow:var(--av2-shadow-toast); white-space:nowrap;"></div>
                        </div>
                    </div>
                </article>

                <!-- Fulfillment Status Mix -->
                <article class="av2-card av2-col-6">
                    <div class="av2-card-body" style="height:100%; display:flex; flex-direction:column; padding:18px 20px;">
                        <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:12px;">
                            <div>
                                <h3 style="margin:0; font-size:0.95rem; font-weight:600; color:var(--av2-ink-950);">Cơ cấu trạng thái</h3>
                                <p style="margin:2px 0 0; font-size:0.75rem; color:var(--av2-ink-500);">Phân bổ đơn theo chu kỳ xử lý</p>
                            </div>
                            <span class="av2-badge av2-badge-success" style="font-size:0.72rem; padding:1px 6px;">Đồng bộ</span>
                        </div>

                        <!-- Populated dynamically by dashboard.js -->
                        <div id="statusMixContainer" style="flex:1; display:flex; flex-direction:column; justify-content:center;">
                            <div style="display:flex; flex-direction:column; gap:10px;">
                                <div style="height:10px; background:var(--av2-surface-subtle); border-radius:4px;"></div>
                                <div style="height:10px; background:var(--av2-surface-subtle); border-radius:4px;"></div>
                                <div style="height:10px; background:var(--av2-surface-subtle); border-radius:4px;"></div>
                            </div>
                        </div>
                    </div>
                </article>
            </section>

            <!-- Row 2: Recent Orders Table (6 col) & Best Selling Products (6 col) -->
            <section class="av2-bento-grid">
                <!-- Recent Orders -->
                <article class="av2-card av2-col-6">
                    <div class="av2-card-body" style="padding:18px 20px; display:flex; flex-direction:column;">
                        <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:12px;">
                            <div>
                                <h3 style="margin:0; font-size:0.95rem; font-weight:600; color:var(--av2-ink-950);">Đơn hàng mới nhận</h3>
                                <p style="margin:2px 0 0; font-size:0.75rem; color:var(--av2-ink-500);">Đơn hàng phát sinh gần nhất trong hệ thống</p>
                            </div>
                            <a href="${env}/admin/order/list" class="av2-btn av2-btn-outline av2-btn-sm">Xem tất cả</a>
                        </div>

                        <div class="av2-table-wrap" style="box-shadow:none; border:1px solid var(--av2-hairline); border-radius:6px; flex:1;">
                            <table class="av2-table" style="font-size:0.8rem;">
                                <thead>
                                <tr>
                                    <th>MÃ ĐƠN</th>
                                    <th>KHÁCH HÀNG</th>
                                    <th>TRẠNG THÁI</th>
                                    <th style="text-align:right;">TỔNG TIỀN</th>
                                    <th style="text-align:right;">THAO TÁC</th>
                                </tr>
                                </thead>
                                <tbody id="recentOrdersBody">
                                <!-- Populated by dashboard.js -->
                                </tbody>
                            </table>
                        </div>
                    </div>
                </article>

                <!-- Best Selling Footwear -->
                <article class="av2-card av2-col-6">
                    <div class="av2-card-body" style="padding:18px 20px; display:flex; flex-direction:column;">
                        <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:12px;">
                            <div>
                                <h3 style="margin:0; font-size:0.95rem; font-weight:600; color:var(--av2-ink-950);">Sản phẩm bán chạy</h3>
                                <p style="margin:2px 0 0; font-size:0.75rem; color:var(--av2-ink-500);">Theo sản lượng xuất kho thực tế</p>
                            </div>
                            <a href="${env}/admin/product/list" class="av2-btn av2-btn-outline av2-btn-sm">Xem tất cả</a>
                        </div>

                        <div class="av2-table-wrap" style="box-shadow:none; border:1px solid var(--av2-hairline); border-radius:6px; flex:1;">
                            <table class="av2-table" style="font-size:0.8rem;">
                                <thead>
                                <tr>
                                    <th>SẢN PHẨM</th>
                                    <th style="text-align:center;">ĐÃ BÁN</th>
                                    <th style="text-align:right;">DOANH THU</th>
                                </tr>
                                </thead>
                                <tbody id="topSellingProductsBody">
                                <!-- Populated by dashboard.js -->
                                </tbody>
                            </table>
                        </div>
                    </div>
                </article>
            </section>
        </div>
    </main>
</div>

<jsp:include page="/WEB-INF/views/administrator/layout/js.jsp" />
<script src="${env}/js/admin/pages/dashboard.js"></script>
</body>
</html>
