<%@ include file="/WEB-INF/views/common/variables.jsp" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Nike Direct - Tổng quan E-Commerce</title>
    <jsp:include page="/WEB-INF/views/administrator/layout/css.jsp" />
    <style>
        /* Scoped Shadcn Ecommerce Dashboard Enhancements (100% Token-Driven) */
        .av2-dash-card-fill {
            height: 100%;
            display: flex;
            flex-direction: column;
        }
        .av2-dash-hero-row {
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 10px;
            margin-bottom: 12px;
        }
        .av2-dash-hero-metric {
            display: inline-flex;
            align-items: baseline;
            flex-wrap: wrap;
            gap: 8px;
        }
        .av2-dash-hero-number {
            font-family: var(--av2-font-display);
            font-size: 1.4rem;
            font-weight: 700;
            letter-spacing: -0.025em;
            line-height: 1.15;
            color: var(--av2-ink-950);
            font-variant-numeric: tabular-nums;
        }
        .av2-dash-hero-sub {
            font-size: 0.75rem;
            color: var(--av2-ink-500);
            font-variant-numeric: tabular-nums;
        }
        .av2-chart-stage {
            position: relative;
            flex: 1;
            display: flex;
            flex-direction: column;
            justify-content: flex-end;
            min-width: 0;
        }
        .av2-spline-grid {
            display: grid;
            grid-template-columns: 38px minmax(0, 1fr);
            gap: 8px;
            align-items: stretch;
        }
        .av2-spline-yaxis {
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            padding: 4px 0 2px;
            font-family: var(--av2-font-mono);
            font-size: 0.68rem;
            color: var(--av2-ink-500);
            text-align: right;
            user-select: none;
            font-variant-numeric: tabular-nums;
        }
        .av2-spline-canvas {
            position: relative;
            height: 168px;
            width: 100%;
            min-width: 0;
        }
        .av2-spline-svg {
            width: 100%;
            height: 100%;
            display: block;
            overflow: hidden;
        }
        .av2-spline-xaxis {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding-left: 46px;
            padding-top: 8px;
            font-family: var(--av2-font-mono);
            font-size: 0.68rem;
            color: var(--av2-ink-500);
            user-select: none;
            overflow: hidden;
        }
        .av2-spline-dot {
            position: absolute;
            width: 9px;
            height: 9px;
            border-radius: 50%;
            background: var(--av2-surface-core);
            border: 2px solid var(--av2-chart-emerald);
            transform: translate(-50%, -50%);
            pointer-events: none;
            display: none;
            z-index: 4;
        }
        .av2-spline-dot.is-secondary {
            border-color: var(--av2-chart-amber);
        }
        .av2-chart-popover {
            position: absolute;
            display: none;
            background: var(--av2-surface-core);
            color: var(--av2-ink-950);
            border: 1px solid var(--av2-hairline-strong);
            border-radius: var(--av2-radius-control);
            padding: 8px 10px;
            font-size: 0.75rem;
            line-height: 1.4;
            pointer-events: none;
            z-index: 20;
            box-shadow: var(--av2-shadow-toast);
            white-space: nowrap;
            font-variant-numeric: tabular-nums;
        }
        .av2-bar-group {
            cursor: pointer;
            outline: none;
        }
        .av2-bar-group.is-hovered .av2-bar-col-desktop {
            opacity: 1;
        }
        .av2-bar-group.is-hovered .av2-bar-col-mobile {
            opacity: 0.85;
        }
        .av2-loc-name {
            min-width: 0;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
            margin-right: 8px;
        }
        .av2-loc-metrics {
            flex-shrink: 0;
            font-size: 0.78rem;
        }
        .av2-dash-table-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 10px;
            margin-bottom: 12px;
        }
        .av2-dash-table-controls {
            display: flex;
            align-items: center;
            flex-wrap: wrap;
            gap: 8px;
            min-width: 0;
            flex: 1 1 auto;
            justify-content: flex-end;
        }
        .av2-dash-search-box {
            position: relative;
            flex: 1 1 140px;
            max-width: 220px;
            min-width: 0;
        }
        .av2-dash-search-icon {
            position: absolute;
            left: 9px;
            top: 50%;
            transform: translateY(-50%);
            width: 14px;
            height: 14px;
            color: var(--av2-ink-500);
            pointer-events: none;
        }
        .av2-dash-search-box .av2-input {
            padding-left: 30px;
            width: 100%;
            min-width: 0;
        }
        .av2-dash-filter-select {
            width: auto;
            min-width: 0;
            max-width: 100%;
            flex: 0 1 auto;
        }
        .av2-avatar-sm {
            width: 26px;
            height: 26px;
            border-radius: 50%;
            background: var(--av2-surface-subtle);
            border: 1px solid var(--av2-hairline);
            color: var(--av2-ink-900);
            font-size: 0.72rem;
            font-weight: 600;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            flex-shrink: 0;
        }
        .av2-prod-thumb-32 {
            width: 32px;
            height: 32px;
        }
        .av2-sold-track {
            width: 56px;
            height: 4px;
            background: var(--av2-surface-subtle);
            border-radius: var(--av2-radius-pill);
            overflow: hidden;
            flex-shrink: 0;
        }
        .av2-sold-fill {
            height: 100%;
            background: var(--av2-primary);
            border-radius: var(--av2-radius-pill);
            transition: width 0.35s var(--av2-ease-fluid);
        }
        @media (max-width: 639px) {
            .av2-dash-table-controls {
                width: 100%;
                justify-content: stretch;
            }
            .av2-dash-search-box {
                max-width: 100%;
                flex: 1 1 100%;
            }
            .av2-dash-filter-select {
                flex: 1 1 auto;
            }
            .av2-spline-grid {
                grid-template-columns: 32px minmax(0, 1fr);
                gap: 6px;
            }
            .av2-spline-xaxis {
                padding-left: 38px;
            }
        }
    </style>
</head>
<body data-admin-v2 data-page="dashboard">
<div class="av2-shell">
    <jsp:include page="/WEB-INF/views/administrator/layout/sidebar.jsp">
        <jsp:param name="activeNav" value="dashboard" />
    </jsp:include>

    <main class="av2-main">
        <jsp:include page="/WEB-INF/views/administrator/layout/header.jsp" />

        <div class="av2-content-wrap">
            <!-- Top Page Action Bar (Shadcn Ecommerce Header) -->
            <header class="av2-page-header">
                <div class="av2-page-header-left">
                    <h1 class="av2-page-title">Tổng quan E-Commerce</h1>
                </div>
                <div class="av2-page-header-actions">
                    <button class="av2-btn av2-btn-outline" id="dateRangePickerBtn" type="button" aria-label="Chọn chu kỳ thời gian">
                        <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <rect width="18" height="18" x="3" y="4" rx="2" ry="2"></rect>
                            <line x1="16" y1="2" x2="16" y2="6"></line>
                            <line x1="8" y1="2" x2="8" y2="6"></line>
                            <line x1="3" y1="10" x2="21" y2="10"></line>
                        </svg>
                        <span class="av2-btn-label-collapse" id="dateRangeLabel">10 Th11 2026 - 07 Th12 2026</span>
                    </button>
                    <div class="av2-export-dropdown" style="position:relative; display:inline-flex;">
                        <button class="av2-btn av2-btn-primary" id="exportDashboardDropdownBtn" type="button" aria-haspopup="menu" aria-expanded="false" aria-label="Xuất báo cáo">
                            <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"></path>
                                <polyline points="7 10 12 15 17 10"></polyline>
                                <line x1="12" y1="15" x2="12" y2="3"></line>
                            </svg>
                            <span class="av2-btn-label-collapse">Xuất báo cáo</span>
                            <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                <path d="m6 9 6 6 6-6"></path>
                            </svg>
                        </button>
                        <div id="exportDashboardMenu" role="menu" hidden style="position:absolute; right:0; top:calc(100% + 6px); min-width:210px; background:var(--av2-surface-core); border:1px solid var(--av2-hairline-strong); border-radius:var(--av2-radius-control); box-shadow:var(--av2-shadow-md, 0 10px 30px rgba(0,0,0,0.12)); padding:4px; z-index:40;">
                            <button type="button" role="menuitem" id="exportDashboardXlsxBtn" style="width:100%; display:flex; align-items:center; gap:8px; padding:8px 10px; border:none; background:transparent; color:var(--av2-ink-950); font-size:0.82rem; font-weight:600; border-radius:6px; cursor:pointer; text-align:left;">
                                <span>Xuất Excel (.xlsx — 4 sheet)</span>
                            </button>
                            <button type="button" role="menuitem" id="exportDashboardReportBtn" style="width:100%; display:flex; align-items:center; gap:8px; padding:8px 10px; border:none; background:transparent; color:var(--av2-ink-700); font-size:0.82rem; font-weight:500; border-radius:6px; cursor:pointer; text-align:left;">
                                <span>Xuất CSV nhanh</span>
                            </button>
                        </div>
                    </div>
                </div>
            </header>

            <!-- ROW 1: 4 Compact Shadcn KPI Cards (Zero Sparklines) -->
            <section class="av2-kpi-grid" id="dashboardKpiGrid" aria-label="Chỉ số vận hành cốt lõi">
                <!-- KPI 1: Net Revenue -->
                <article class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <div class="av2-kpi-header">
                            <span class="av2-kpi-label">Doanh thu thuần</span>
                            <svg class="av2-kpi-icon" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                <line x1="12" y1="2" x2="12" y2="22"></line>
                                <path d="M17 5H9.5a3.5 3.5 0 0 0 0 7h5a3.5 3.5 0 0 1 0 7H6"></path>
                            </svg>
                        </div>
                        <div class="av2-kpi-value" id="kpiNetRevenue">248.650.000₫</div>
                        <div class="av2-kpi-sub">
                            <span class="av2-delta-up">+18.4%</span>
                            <span>so với tháng trước</span>
                            <span id="kpiGrossSub" style="color:var(--av2-ink-400);">· Gộp 264.200.000₫</span>
                        </div>
                    </div>
                </article>

                <!-- KPI 2: Average Order Value (AOV) -->
                <article class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <div class="av2-kpi-header">
                            <span class="av2-kpi-label">Giá trị đơn TB (AOV)</span>
                            <svg class="av2-kpi-icon" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                <rect width="20" height="14" x="2" y="5" rx="2"></rect>
                                <line x1="2" y1="10" x2="22" y2="10"></line>
                            </svg>
                        </div>
                        <div class="av2-kpi-value" id="kpiAov">2.180.000₫</div>
                        <div class="av2-kpi-sub">
                            <span class="av2-delta-up">+6.1%</span>
                            <span>so với tháng trước</span>
                        </div>
                    </div>
                </article>

                <!-- KPI 3: Active Orders -->
                <article class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <div class="av2-kpi-header">
                            <span class="av2-kpi-label">Đơn hàng hoạt động</span>
                            <svg class="av2-kpi-icon" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                <path d="M6 2 3 6v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V6l-3-4Z"></path>
                                <path d="M3 6h18"></path>
                                <path d="M16 10a4 4 0 0 1-8 0"></path>
                            </svg>
                        </div>
                        <div class="av2-kpi-value" id="kpiActiveOrders">148</div>
                        <div class="av2-kpi-sub">
                            <span class="av2-delta-up">+19.2%</span>
                            <span>·</span>
                            <span id="kpiPendingBadge" style="color:var(--av2-ink-700); font-weight:500;">3 chờ xử lý</span>
                        </div>
                    </div>
                </article>

                <!-- KPI 4: Growth & Inventory -->
                <article class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <div class="av2-kpi-header">
                            <span class="av2-kpi-label">Tăng trưởng &amp; Tồn kho</span>
                            <svg class="av2-kpi-icon" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                <path d="M21 8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16Z"></path>
                                <path d="m3.3 7 8.7 5 8.7-5"></path>
                                <path d="M12 22V12"></path>
                            </svg>
                        </div>
                        <div class="av2-kpi-value" id="kpiTotalStock">11.372</div>
                        <div class="av2-kpi-sub">
                            <span id="kpiStockDelta" class="av2-delta-down">-1.2%</span>
                            <span>·</span>
                            <span id="kpiLowStockBadge" style="color:var(--av2-ink-700); font-weight:500;">2 mã sắp hết</span>
                        </div>
                    </div>
                </article>
            </section>

            <!-- ROW 2: 50/50 Primary Charts (Total Revenue by Device + Returning Rate Spline) -->
            <section class="av2-bento-grid" aria-label="Biểu đồ phân tích doanh thu và khách hàng">
                <!-- Left (6 col): Total Revenue Desktop vs Mobile -->
                <article class="av2-card av2-col-6">
                    <div class="av2-card-body av2-dash-card-fill">
                        <div class="av2-card-header">
                            <div>
                                <h2 class="av2-card-title">Tổng doanh thu theo thiết bị</h2>
                                <p class="av2-card-desc">So sánh doanh thu Desktop và Mobile 6 tháng gần nhất</p>
                            </div>
                            <div class="av2-chart-legend">
                                <span class="av2-legend-item">
                                    <span class="av2-legend-dot" style="background:var(--av2-chart-primary);"></span>
                                    <span>Desktop</span>
                                    <strong id="revDesktopTotal" style="color:var(--av2-ink-950); font-weight:600;">412,5Tr ₫</strong>
                                </span>
                                <span class="av2-legend-item">
                                    <span class="av2-legend-dot" style="background:var(--av2-chart-secondary);"></span>
                                    <span>Mobile</span>
                                    <strong id="revMobileTotal" style="color:var(--av2-ink-950); font-weight:600;">298,4Tr ₫</strong>
                                </span>
                            </div>
                        </div>

                        <div class="av2-chart-stage" id="deviceRevenueStage">
                            <div class="av2-grouped-bars" id="deviceRevenueBars" role="img" aria-label="Biểu đồ cột doanh thu Desktop và Mobile từ T7 đến T12">
                                <!-- Populated dynamically by dashboard.js -->
                            </div>
                            <div class="av2-chart-popover" id="deviceBarTooltip" role="tooltip"></div>
                        </div>
                    </div>
                </article>

                <!-- Right (6 col): Returning Rate Dual Smooth Bezier Spline -->
                <article class="av2-card av2-col-6">
                    <div class="av2-card-body av2-dash-card-fill">
                        <div class="av2-card-header">
                            <div>
                                <h2 class="av2-card-title">Tỷ lệ khách quay lại &amp; Xu hướng</h2>
                                <p class="av2-card-desc">Động lượng mua lặp lại so với tệp khách hàng mới</p>
                            </div>
                            <div class="av2-tabs-list" role="tablist" aria-label="Chu kỳ biểu đồ">
                                <button type="button" class="av2-tabs-trigger" id="chartTab7D" role="tab" aria-selected="false">7 ngày</button>
                                <button type="button" class="av2-tabs-trigger is-active" id="chartTab30D" role="tab" aria-selected="true">30 ngày</button>
                                <button type="button" class="av2-tabs-trigger" id="chartTab12M" role="tab" aria-selected="false">12 tháng</button>
                            </div>
                        </div>

                        <div class="av2-dash-hero-row">
                            <div class="av2-dash-hero-metric">
                                <span class="av2-dash-hero-number" id="returningHeroVal">42,8%</span>
                                <span class="av2-delta-up" id="returningHeroDelta" style="font-size:0.8125rem;">+2.5%</span>
                                <span class="av2-dash-hero-sub" id="returningPeriodSub">· 248.650.000₫ kỳ này</span>
                            </div>
                            <div class="av2-chart-legend">
                                <span class="av2-legend-item">
                                    <span class="av2-legend-dot" style="background:var(--av2-chart-emerald); border-radius:50%;"></span>
                                    <span>Khách quay lại</span>
                                </span>
                                <span class="av2-legend-item">
                                    <span class="av2-legend-dot" style="background:var(--av2-chart-amber); border-radius:50%;"></span>
                                    <span>Khách mới</span>
                                </span>
                            </div>
                        </div>

                        <div class="av2-chart-stage" id="returningChartWrap">
                            <div class="av2-spline-grid">
                                <div class="av2-spline-yaxis" aria-hidden="true">
                                    <span id="retYTick4">12M</span>
                                    <span id="retYTick3">8M</span>
                                    <span id="retYTick2">4M</span>
                                    <span id="retYTick1">0</span>
                                </div>
                                <div class="av2-spline-canvas" id="returningSplineCanvas">
                                    <svg id="returningChartSvg" class="av2-spline-svg" viewBox="0 0 600 168" preserveAspectRatio="none" aria-label="Biểu đồ đường đôi khách quay lại và khách mới">
                                        <defs>
                                            <linearGradient id="returningEmeraldGrad" x1="0" y1="0" x2="0" y2="1">
                                                <stop offset="0%" style="stop-color:var(--av2-chart-emerald); stop-opacity:0.20;" />
                                                <stop offset="100%" style="stop-color:var(--av2-chart-emerald); stop-opacity:0;" />
                                            </linearGradient>
                                            <linearGradient id="returningAmberGrad" x1="0" y1="0" x2="0" y2="1">
                                                <stop offset="0%" style="stop-color:var(--av2-chart-amber); stop-opacity:0.12;" />
                                                <stop offset="100%" style="stop-color:var(--av2-chart-amber); stop-opacity:0;" />
                                            </linearGradient>
                                        </defs>

                                        <!-- Dashed Hairline Grid -->
                                        <g stroke="var(--av2-hairline)" stroke-width="1" stroke-dasharray="3,3">
                                            <line x1="0" y1="10" x2="600" y2="10" vector-effect="non-scaling-stroke"></line>
                                            <line x1="0" y1="60" x2="600" y2="60" vector-effect="non-scaling-stroke"></line>
                                            <line x1="0" y1="110" x2="600" y2="110" vector-effect="non-scaling-stroke"></line>
                                            <line x1="0" y1="160" x2="600" y2="160" vector-effect="non-scaling-stroke"></line>
                                        </g>

                                        <!-- Area Fills & Smooth Bezier Spline Lines -->
                                        <path id="newCustAreaFill" d="" fill="url(#returningAmberGrad)"></path>
                                        <path id="retCustAreaFill" d="" fill="url(#returningEmeraldGrad)"></path>
                                        <path id="newCustSplineLine" d="" fill="none" stroke="var(--av2-chart-amber)" stroke-width="2" stroke-dasharray="5,4" stroke-linecap="round" stroke-linejoin="round" vector-effect="non-scaling-stroke"></path>
                                        <path id="retCustSplineLine" d="" fill="none" stroke="var(--av2-chart-emerald)" stroke-width="2.25" stroke-linecap="round" stroke-linejoin="round" vector-effect="non-scaling-stroke"></path>

                                        <!-- Interactive Vertical Hover Hairline -->
                                        <line id="returningHoverRule" x1="0" y1="6" x2="0" y2="162" stroke="var(--av2-hairline-strong)" stroke-width="1" stroke-dasharray="3,3" vector-effect="non-scaling-stroke" style="display:none;"></line>
                                    </svg>

                                    <span class="av2-spline-dot" id="retHoverDotPrimary"></span>
                                    <span class="av2-spline-dot is-secondary" id="retHoverDotSecondary"></span>
                                    <div class="av2-chart-popover" id="returningChartTooltip" role="tooltip"></div>
                                </div>
                            </div>
                            <div class="av2-spline-xaxis" id="returningXAxis" aria-hidden="true"></div>
                        </div>
                    </div>
                </article>
            </section>

            <!-- ROW 3: 3-Column Secondary Analytics (Sales by Location, Order Mix Donut, Customer Reviews) -->
            <section class="av2-bento-grid" aria-label="Phân tích khu vực, trạng thái đơn và đánh giá">
                <!-- Card 3.1 (4 col): Sales by Location -->
                <article class="av2-card av2-col-4">
                    <div class="av2-card-body av2-dash-card-fill">
                        <div class="av2-card-header">
                            <h2 class="av2-card-title">Doanh thu theo khu vực</h2>
                            <button type="button" class="av2-btn av2-btn-outline av2-btn-sm" id="exportLocationSalesBtn">Xuất</button>
                        </div>

                        <div class="av2-loc-list" id="salesByLocationList">
                            <!-- Populated dynamically by dashboard.js -->
                        </div>
                    </div>
                </article>

                <!-- Card 3.2 (4 col): Store Visits & Order Mix Donut -->
                <article class="av2-card av2-col-4">
                    <div class="av2-card-body av2-dash-card-fill">
                        <div class="av2-card-header">
                            <h2 class="av2-card-title">Trạng thái đơn hàng</h2>
                            <a href="${env}/admin/order/list" class="av2-btn av2-btn-outline av2-btn-sm">Xem đơn</a>
                        </div>

                        <div class="av2-donut-wrap" id="orderMixDonutWrap">
                            <svg id="orderMixDonutSvg" width="176" height="176" viewBox="0 0 168 168" role="img" aria-label="Biểu đồ tròn phân bổ đơn hàng">
                                <circle cx="84" cy="84" r="64" fill="none" stroke="var(--av2-surface-subtle)" stroke-width="18"></circle>
                                <g id="orderMixDonutSegments" transform="rotate(-90 84 84)"></g>
                            </svg>
                            <div class="av2-donut-center">
                                <div class="av2-donut-total" id="donutTotalOrders">148</div>
                                <div class="av2-donut-caption" id="donutCenterCaption">Đơn hàng</div>
                            </div>
                            <div class="av2-donut-popover" id="orderMixPopover" role="dialog" aria-label="Chi tiết trạng thái đơn hàng"></div>
                        </div>

                        <div class="av2-donut-legend" id="orderMixLegend">
                            <!-- Populated dynamically by dashboard.js -->
                        </div>
                    </div>
                </article>

                <!-- Card 3.3 (4 col): Customer Reviews -->
                <article class="av2-card av2-col-4">
                    <div class="av2-card-body av2-dash-card-fill">
                        <div class="av2-card-header">
                            <h2 class="av2-card-title">Đánh giá sản phẩm</h2>
                            <a href="${env}/admin/product/list" class="av2-btn av2-btn-outline av2-btn-sm">
                                <span>Xem kho</span>
                                <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                    <path d="M7 17 17 7"></path>
                                    <path d="M7 7h10v10"></path>
                                </svg>
                            </a>
                        </div>

                        <div class="av2-review-hero">
                            <span class="av2-review-score">4.8</span>
                            <span class="av2-stars-amber" aria-label="4.8 trên 5 sao">
                                <svg width="15" height="15" viewBox="0 0 24 24" fill="currentColor" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"/></svg>
                                <svg width="15" height="15" viewBox="0 0 24 24" fill="currentColor" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"/></svg>
                                <svg width="15" height="15" viewBox="0 0 24 24" fill="currentColor" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"/></svg>
                                <svg width="15" height="15" viewBox="0 0 24 24" fill="currentColor" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"/></svg>
                                <svg width="15" height="15" viewBox="0 0 24 24" fill="currentColor" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"/></svg>
                            </span>
                            <span style="font-size:0.75rem; color:var(--av2-ink-500);">trên 5 (1.284 đánh giá)</span>
                        </div>

                        <div>
                            <div class="av2-star-breakdown">
                                <span style="width:28px; display:inline-flex; align-items:center; gap:3px;">5 <svg width="11" height="11" viewBox="0 0 24 24" fill="var(--av2-chart-amber)" stroke="var(--av2-chart-amber)" stroke-width="1.75" aria-hidden="true"><polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"/></svg></span>
                                <div class="av2-star-bar"><div class="av2-star-bar-fill" style="width:76%;"></div></div>
                                <span style="width:32px; text-align:right;">76%</span>
                            </div>
                            <div class="av2-star-breakdown">
                                <span style="width:28px; display:inline-flex; align-items:center; gap:3px;">4 <svg width="11" height="11" viewBox="0 0 24 24" fill="var(--av2-chart-amber)" stroke="var(--av2-chart-amber)" stroke-width="1.75" aria-hidden="true"><polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"/></svg></span>
                                <div class="av2-star-bar"><div class="av2-star-bar-fill" style="width:16%;"></div></div>
                                <span style="width:32px; text-align:right;">16%</span>
                            </div>
                            <div class="av2-star-breakdown">
                                <span style="width:28px; display:inline-flex; align-items:center; gap:3px;">3 <svg width="11" height="11" viewBox="0 0 24 24" fill="var(--av2-chart-amber)" stroke="var(--av2-chart-amber)" stroke-width="1.75" aria-hidden="true"><polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"/></svg></span>
                                <div class="av2-star-bar"><div class="av2-star-bar-fill" style="width:5%;"></div></div>
                                <span style="width:32px; text-align:right;">5%</span>
                            </div>
                            <div class="av2-star-breakdown">
                                <span style="width:28px; display:inline-flex; align-items:center; gap:3px;">2 <svg width="11" height="11" viewBox="0 0 24 24" fill="var(--av2-chart-amber)" stroke="var(--av2-chart-amber)" stroke-width="1.75" aria-hidden="true"><polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"/></svg></span>
                                <div class="av2-star-bar"><div class="av2-star-bar-fill" style="width:2%;"></div></div>
                                <span style="width:32px; text-align:right;">2%</span>
                            </div>
                            <div class="av2-star-breakdown">
                                <span style="width:28px; display:inline-flex; align-items:center; gap:3px;">1 <svg width="11" height="11" viewBox="0 0 24 24" fill="var(--av2-chart-amber)" stroke="var(--av2-chart-amber)" stroke-width="1.75" aria-hidden="true"><polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"/></svg></span>
                                <div class="av2-star-bar"><div class="av2-star-bar-fill" style="width:1%;"></div></div>
                                <span style="width:32px; text-align:right;">1%</span>
                            </div>
                        </div>

                        <div class="av2-review-quote-card" style="margin-top:auto;">
                            <p style="margin:0 0 8px; color:var(--av2-ink-800);">“Đệm ZoomX trên Pegasus 41 cực kỳ êm và hoàn trả năng lượng rõ rệt ở cự ly 10km. Giao nội thành Quận 1 trong ngày, hộp giày nguyên vẹn.”</p>
                            <div style="display:flex; align-items:center; justify-content:space-between; flex-wrap:wrap; gap:6px; font-size:0.72rem; color:var(--av2-ink-500);">
                                <span style="font-weight:600; color:var(--av2-ink-900);">Trần Minh Khoa · Size 42</span>
                                <span style="display:inline-flex; align-items:center; gap:4px; color:var(--av2-status-success); font-weight:500;">
                                    <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                        <path d="M20 6 9 17l-5-5"></path>
                                    </svg>
                                    <span>Đã mua xác thực</span>
                                </span>
                            </div>
                        </div>
                    </div>
                </article>
            </section>

            <!-- ROW 4: 7:5 Data Tables (Recent Orders + Best Selling Products) -->
            <section class="av2-bento-grid" aria-label="Đơn hàng gần đây và sản phẩm bán chạy">
                <!-- Left (7 col): Recent Orders -->
                <article class="av2-card av2-col-7">
                    <div class="av2-card-body av2-dash-card-fill">
                        <div class="av2-dash-table-header">
                            <div>
                                <h2 class="av2-card-title">Đơn hàng gần đây</h2>
                                <p class="av2-card-desc">Theo dõi giao dịch phát sinh mới nhất</p>
                            </div>
                            <div class="av2-dash-table-controls">
                                <div class="av2-dash-search-box">
                                    <svg class="av2-dash-search-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                        <circle cx="11" cy="11" r="8"></circle>
                                        <line x1="21" y1="21" x2="16.65" y2="16.65"></line>
                                    </svg>
                                    <input type="search" class="av2-input" id="dashOrderSearch" placeholder="Tìm mã đơn, khách..." aria-label="Tìm mã đơn hoặc tên khách hàng" />
                                </div>
                                <select class="av2-select av2-dash-filter-select" id="dashOrderStatusFilter" aria-label="Lọc trạng thái đơn hàng">
                                    <option value="ALL">Tất cả</option>
                                    <option value="DELIVERED">Đã giao</option>
                                    <option value="PROCESSING">Đang xử lý</option>
                                    <option value="PENDING_PAYMENT">Chờ thanh toán</option>
                                    <option value="CANCELLED">Đã hủy</option>
                                </select>
                                <a href="${env}/admin/order/list" class="av2-btn av2-btn-outline av2-btn-sm">Xem tất cả</a>
                            </div>
                        </div>

                        <div class="av2-table-wrap" style="flex:1;">
                            <table class="av2-table">
                                <thead>
                                <tr>
                                    <th>Đơn hàng</th>
                                    <th>Khách hàng</th>
                                    <th>Trạng thái</th>
                                    <th style="text-align:right;">Tổng tiền</th>
                                    <th style="text-align:right; width:44px;" aria-label="Chi tiết">...</th>
                                </tr>
                                </thead>
                                <tbody id="recentOrdersBody">
                                <!-- Populated dynamically by dashboard.js -->
                                </tbody>
                            </table>
                        </div>

                        <div class="av2-table-footer">
                            <span id="dashOrdersPageInfo">Hiển thị 1 - 5 trên 8 đơn hàng</span>
                            <div class="av2-pagination">
                                <button type="button" class="av2-page-btn" id="dashOrdersPrevBtn" aria-label="Trang đơn hàng trước">
                                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m15 18-6-6 6-6"/></svg>
                                </button>
                                <button type="button" class="av2-page-btn" id="dashOrdersNextBtn" aria-label="Trang đơn hàng tiếp">
                                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m9 18 6-6-6-6"/></svg>
                                </button>
                            </div>
                        </div>
                    </div>
                </article>

                <!-- Right (5 col): Best Selling Products -->
                <article class="av2-card av2-col-5">
                    <div class="av2-card-body av2-dash-card-fill">
                        <div class="av2-dash-table-header">
                            <div>
                                <h2 class="av2-card-title">Sản phẩm bán chạy</h2>
                                <p class="av2-card-desc">Hiệu suất theo sản lượng xuất kho</p>
                            </div>
                            <div class="av2-dash-table-controls">
                                <div class="av2-dash-search-box">
                                    <svg class="av2-dash-search-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                        <circle cx="11" cy="11" r="8"></circle>
                                        <line x1="21" y1="21" x2="16.65" y2="16.65"></line>
                                    </svg>
                                    <input type="search" class="av2-input" id="dashProductSearch" placeholder="Tìm sản phẩm..." aria-label="Tìm tên hoặc SKU sản phẩm" />
                                </div>
                                <a href="${env}/admin/product/list" class="av2-btn av2-btn-outline av2-btn-sm">Xem tất cả</a>
                            </div>
                        </div>

                        <div class="av2-table-wrap" style="flex:1;">
                            <table class="av2-table">
                                <thead>
                                <tr>
                                    <th>Sản phẩm</th>
                                    <th>Đã bán</th>
                                    <th style="text-align:right;">Doanh thu</th>
                                </tr>
                                </thead>
                                <tbody id="topSellingProductsBody">
                                <!-- Populated dynamically by dashboard.js -->
                                </tbody>
                            </table>
                        </div>

                        <div class="av2-table-footer">
                            <span id="dashProductsPageInfo">1 - 5 sản phẩm</span>
                            <div class="av2-pagination">
                                <button type="button" class="av2-page-btn" id="dashProductsPrevBtn" aria-label="Trang sản phẩm trước">
                                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m15 18-6-6 6-6"/></svg>
                                </button>
                                <button type="button" class="av2-page-btn" id="dashProductsNextBtn" aria-label="Trang sản phẩm tiếp">
                                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m9 18 6-6-6-6"/></svg>
                                </button>
                            </div>
                        </div>
                    </div>
                </article>
            </section>
        </div>
    </main>
</div>

<jsp:include page="/WEB-INF/views/administrator/layout/js.jsp" />
<script src="${env}/js/admin/pages/dashboard.js?v=shadcn20261207"></script>
</body>
</html>
