<%@ include file="/WEB-INF/views/common/variables.jsp" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Nike Direct — Tổng quan vận hành</title>
    <jsp:include page="/WEB-INF/views/administrator/layout/css.jsp" />
    <style>
        .av2-dash-card-fill {
            height: 100%;
            display: flex;
            flex-direction: column;
        }
        .av2-dash-hero-row {
            display: flex;
            align-items: baseline;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 12px;
            margin-bottom: 16px;
        }
        .av2-dash-hero-metric {
            display: inline-flex;
            align-items: baseline;
            flex-wrap: wrap;
            gap: 8px;
        }
        .av2-dash-hero-number {
            font-family: var(--av2-font-display);
            font-size: 1.5rem;
            font-weight: 600;
            letter-spacing: -0.025em;
            line-height: 1.15;
            color: var(--av2-ink-950);
            font-variant-numeric: tabular-nums;
        }
        .av2-dash-hero-sub {
            font-size: 0.8125rem;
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
            grid-template-columns: 44px minmax(0, 1fr);
            gap: 8px;
            align-items: stretch;
        }
        .av2-spline-yaxis {
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            padding: 4px 0;
            font-family: var(--av2-font-mono);
            font-size: 0.75rem;
            color: var(--av2-ink-500);
            text-align: right;
            user-select: none;
            font-variant-numeric: tabular-nums;
        }
        .av2-spline-canvas {
            position: relative;
            height: 240px;
            width: 100%;
            min-width: 0;
        }
        .av2-spline-svg {
            width: 100%;
            height: 100%;
            display: block;
            overflow: visible;
        }
        .av2-spline-xaxis {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding-left: 52px;
            padding-top: 8px;
            font-family: var(--av2-font-mono);
            font-size: 0.75rem;
            color: var(--av2-ink-500);
            user-select: none;
            overflow: hidden;
        }
        .av2-spline-dot {
            position: absolute;
            width: 8px;
            height: 8px;
            border-radius: 50%;
            background: var(--av2-surface-core);
            border: 2px solid var(--av2-accent);
            transform: translate(-50%, -50%);
            pointer-events: none;
            display: none;
            z-index: 4;
        }
        .av2-chart-popover {
            position: absolute;
            display: none;
            background: var(--av2-popover);
            color: var(--av2-popover-fg);
            border: 1px solid var(--av2-hairline-strong);
            border-radius: var(--av2-radius-control);
            padding: 8px 12px;
            font-size: 0.75rem;
            line-height: 1.45;
            pointer-events: none;
            z-index: 20;
            box-shadow: var(--av2-shadow-ambient-lg);
            white-space: nowrap;
            font-variant-numeric: tabular-nums;
        }
        .av2-dash-table-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 12px;
            margin-bottom: 16px;
        }
        .av2-dash-table-controls {
            display: flex;
            align-items: center;
            flex-wrap: wrap;
            gap: 8px;
            min-width: 0;
        }
        .av2-dash-search-box {
            position: relative;
            width: 220px;
            min-width: 0;
        }
        .av2-dash-search-icon {
            position: absolute;
            left: 10px;
            top: 50%;
            transform: translateY(-50%);
            width: 16px;
            height: 16px;
            color: var(--av2-ink-500);
            pointer-events: none;
        }
        .av2-dash-search-box .av2-input {
            padding-left: 34px;
            width: 100%;
        }
        .av2-dash-filter-select {
            width: auto;
            min-width: 144px;
        }
        .av2-avatar-sm {
            width: 28px;
            height: 28px;
            border-radius: 6px;
            background: var(--av2-surface-subtle);
            border: 1px solid var(--av2-hairline);
            color: var(--av2-ink-700);
            font-size: 0.75rem;
            font-weight: 500;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            flex-shrink: 0;
        }
        .av2-sold-track {
            width: 64px;
            height: 4px;
            background: var(--av2-surface-subtle);
            border-radius: 2px;
            overflow: hidden;
            flex-shrink: 0;
        }
        .av2-sold-fill {
            height: 100%;
            background: var(--av2-accent);
            border-radius: 2px;
        }
        .av2-order-mix-head {
            display: flex;
            align-items: baseline;
            gap: 8px;
            margin-bottom: 12px;
        }
        .av2-sr-only {
            position: absolute;
            width: 1px;
            height: 1px;
            padding: 0;
            margin: -1px;
            overflow: hidden;
            clip: rect(0, 0, 0, 0);
            border: 0;
        }
        @media (max-width: 639px) {
            .av2-dash-table-controls,
            .av2-dash-search-box {
                width: 100%;
            }
            .av2-spline-grid {
                grid-template-columns: 36px minmax(0, 1fr);
            }
            .av2-spline-xaxis {
                padding-left: 44px;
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
            <!-- Page Header -->
            <header class="av2-page-header">
                <div class="av2-page-header-left">
                    <h1 class="av2-page-title">Tổng quan vận hành</h1>
                </div>
                <div class="av2-page-header-actions">
                    <button class="av2-btn av2-btn-outline" id="dateRangePickerBtn" type="button" aria-label="Chuyển chu kỳ thống kê">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <rect width="18" height="18" x="3" y="4" rx="2" ry="2"></rect>
                            <line x1="16" y1="2" x2="16" y2="6"></line>
                            <line x1="8" y1="2" x2="8" y2="6"></line>
                            <line x1="3" y1="10" x2="21" y2="10"></line>
                        </svg>
                        <span class="av2-btn-label-collapse" id="dateRangeLabel">30 ngày gần nhất</span>
                    </button>
                    <div class="av2-export-dropdown" style="position:relative; display:inline-flex;">
                        <button class="av2-btn av2-btn-primary" id="exportDashboardDropdownBtn" type="button" aria-haspopup="menu" aria-expanded="false" aria-label="Xuất báo cáo">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"></path>
                                <polyline points="7 10 12 15 17 10"></polyline>
                                <line x1="12" y1="15" x2="12" y2="3"></line>
                            </svg>
                            <span class="av2-btn-label-collapse">Xuất báo cáo</span>
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                <path d="m6 9 6 6 6-6"></path>
                            </svg>
                        </button>
                        <div id="exportDashboardMenu" role="menu" hidden style="position:absolute; right:0; top:calc(100% + 8px); min-width:216px; background:var(--av2-popover); border:1px solid var(--av2-hairline-strong); border-radius:var(--av2-radius-control); box-shadow:var(--av2-shadow-ambient-lg); padding:4px; z-index:40;">
                            <button type="button" role="menuitem" id="exportDashboardXlsxBtn" class="av2-dropdown-item">
                                <span>Xuất Excel (.xlsx)</span>
                            </button>
                            <button type="button" role="menuitem" id="exportDashboardReportBtn" class="av2-dropdown-item">
                                <span>Xuất CSV nhanh</span>
                            </button>
                        </div>
                    </div>
                </div>
            </header>

            <!-- ROW 1: 4 Compact Stat Cards (Frame-0 Skeletons -> Real DB Facts) -->
            <section class="av2-kpi-grid" id="dashboardKpiGrid" aria-label="Chỉ số vận hành cốt lõi">
                <article class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <span class="av2-kpi-label">Doanh thu thuần</span>
                        <div class="av2-kpi-value" id="kpiNetRevenue"><span class="av2-skeleton av2-sk-kpi" aria-hidden="true"></span></div>
                        <div class="av2-kpi-sub">
                            <span id="kpiGrossSub"><span class="av2-skeleton av2-sk-sub" aria-hidden="true"></span></span>
                        </div>
                    </div>
                </article>

                <article class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <span class="av2-kpi-label">Giá trị đơn trung bình</span>
                        <div class="av2-kpi-value" id="kpiAov"><span class="av2-skeleton av2-sk-kpi" aria-hidden="true"></span></div>
                        <div class="av2-kpi-sub">
                            <span id="kpiAovSub"><span class="av2-skeleton av2-sk-sub" aria-hidden="true"></span></span>
                        </div>
                    </div>
                </article>

                <article class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <span class="av2-kpi-label">Tổng đơn hàng</span>
                        <div class="av2-kpi-value" id="kpiActiveOrders"><span class="av2-skeleton av2-sk-kpi-sm" aria-hidden="true"></span></div>
                        <div class="av2-kpi-sub">
                            <span id="kpiPendingBadge"><span class="av2-skeleton av2-sk-sub" aria-hidden="true"></span></span>
                        </div>
                    </div>
                </article>

                <article class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <span class="av2-kpi-label">Tổng tồn kho</span>
                        <div class="av2-kpi-value" id="kpiTotalStock"><span class="av2-skeleton av2-sk-kpi-sm" aria-hidden="true"></span></div>
                        <div class="av2-kpi-sub">
                            <span id="kpiLowStockBadge"><span class="av2-skeleton av2-sk-sub" aria-hidden="true"></span></span>
                        </div>
                    </div>
                </article>
            </section>

            <!-- ROW 2: 8:4 Asymmetric Hierarchy (One Dominant Revenue Chart + Compact Order Status Share) -->
            <section class="av2-bento-grid" aria-label="Xu hướng doanh thu và trạng thái đơn hàng">
                <!-- Left (8 col): Dominant Revenue Trend Chart -->
                <article class="av2-card av2-col-8">
                    <div class="av2-card-body av2-dash-card-fill">
                        <div class="av2-card-header">
                            <div>
                                <h2 class="av2-card-title">Doanh thu theo thời gian</h2>
                                <p class="av2-card-desc">Tổng giá trị đơn hợp lệ ghi nhận trong hệ thống</p>
                            </div>
                            <div class="av2-tabs-list" role="tablist" aria-label="Chu kỳ biểu đồ">
                                <button type="button" class="av2-tabs-trigger" id="chartTab7D" role="tab" aria-selected="false">7 ngày</button>
                                <button type="button" class="av2-tabs-trigger is-active" id="chartTab30D" role="tab" aria-selected="true">30 ngày</button>
                                <button type="button" class="av2-tabs-trigger" id="chartTab12M" role="tab" aria-selected="false">12 tháng</button>
                            </div>
                        </div>

                        <div class="av2-dash-hero-row">
                            <div class="av2-dash-hero-metric">
                                <span class="av2-dash-hero-number" id="revenueSeriesTotal"><span class="av2-skeleton av2-sk-kpi" aria-hidden="true"></span></span>
                                <span class="av2-dash-hero-sub" id="revenueSeriesMeta"><span class="av2-skeleton av2-sk-sub" aria-hidden="true"></span></span>
                            </div>
                        </div>

                        <div class="av2-chart-stage" id="revenueChartWrap">
                            <div id="revenueChartSkeleton" class="av2-skeleton av2-sk-chart" style="position:absolute; inset:0; z-index:5;" aria-hidden="true"></div>
                            <div class="av2-spline-grid">
                                <div class="av2-spline-yaxis" aria-hidden="true">
                                    <span id="revYTick4">--</span>
                                    <span id="revYTick3">--</span>
                                    <span id="revYTick2">--</span>
                                    <span id="revYTick1">0</span>
                                </div>
                                <div class="av2-spline-canvas" id="revenueSplineCanvas">
                                    <svg id="revenueChartSvg" class="av2-spline-svg" viewBox="0 0 640 240" preserveAspectRatio="none" aria-label="Biểu đồ doanh thu theo thời gian">
                                        <defs>
                                            <linearGradient id="revAccentArea" x1="0" y1="0" x2="0" y2="1">
                                                <stop offset="0%" style="stop-color:var(--av2-accent); stop-opacity:0.16;" />
                                                <stop offset="100%" style="stop-color:var(--av2-accent); stop-opacity:0;" />
                                            </linearGradient>
                                        </defs>

                                        <g stroke="var(--av2-hairline)" stroke-width="1" stroke-dasharray="3,3">
                                            <line x1="0" y1="16" x2="640" y2="16" vector-effect="non-scaling-stroke"></line>
                                            <line x1="0" y1="88" x2="640" y2="88" vector-effect="non-scaling-stroke"></line>
                                            <line x1="0" y1="160" x2="640" y2="160" vector-effect="non-scaling-stroke"></line>
                                            <line x1="0" y1="232" x2="640" y2="232" vector-effect="non-scaling-stroke"></line>
                                        </g>

                                        <path id="revAreaFill" d="" fill="url(#revAccentArea)"></path>
                                        <path id="revSplineLine" d="" fill="none" stroke="var(--av2-accent)" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" vector-effect="non-scaling-stroke"></path>

                                        <line id="revHoverRule" x1="0" y1="8" x2="0" y2="232" stroke="var(--av2-hairline-strong)" stroke-width="1" stroke-dasharray="3,3" vector-effect="non-scaling-stroke" style="display:none;"></line>
                                    </svg>

                                    <span class="av2-spline-dot" id="revHoverDot"></span>
                                    <div class="av2-chart-popover" id="revenueChartTooltip" role="tooltip"></div>
                                </div>
                            </div>
                            <div class="av2-spline-xaxis" id="revenueXAxis" aria-hidden="true"></div>
                        </div>
                    </div>
                </article>

                <!-- Right (4 col): Order Mix Stacked Share Bar + Ranked Breakdown -->
                <article class="av2-card av2-col-4">
                    <div class="av2-card-body av2-dash-card-fill">
                        <div class="av2-card-header">
                            <div>
                                <h2 class="av2-card-title">Trạng thái đơn hàng</h2>
                                <p class="av2-card-desc">Phân bổ đơn hiện có trong kho vận</p>
                            </div>
                            <a href="${env}/admin/order/list" class="av2-btn av2-btn-outline av2-btn-sm">Xem đơn</a>
                        </div>

                        <div class="av2-order-mix-head">
                            <span class="av2-donut-total" id="donutTotalOrders"><span class="av2-skeleton av2-sk-kpi-sm" aria-hidden="true"></span></span>
                            <span class="av2-donut-caption" id="donutCenterCaption">đơn hàng</span>
                        </div>

                        <div class="av2-share-stack" id="orderMixShareBar" role="img" aria-label="Tỷ trọng trạng thái đơn hàng">
                            <span class="av2-skeleton av2-sk-bar" aria-hidden="true"></span>
                        </div>

                        <div class="av2-donut-legend" id="orderMixLegend" style="margin-top:4px;">
                            <div class="av2-donut-legend-row" aria-hidden="true"><span class="av2-skeleton av2-sk-line-sm" style="width:96px;"></span><span class="av2-skeleton av2-sk-line-sm" style="width:52px;"></span></div>
                            <div class="av2-donut-legend-row" aria-hidden="true"><span class="av2-skeleton av2-sk-line-sm" style="width:80px;"></span><span class="av2-skeleton av2-sk-line-sm" style="width:52px;"></span></div>
                            <div class="av2-donut-legend-row" aria-hidden="true"><span class="av2-skeleton av2-sk-line-sm" style="width:88px;"></span><span class="av2-skeleton av2-sk-line-sm" style="width:52px;"></span></div>
                            <div class="av2-donut-legend-row" aria-hidden="true"><span class="av2-skeleton av2-sk-line-sm" style="width:108px;"></span><span class="av2-skeleton av2-sk-line-sm" style="width:52px;"></span></div>
                            <div class="av2-donut-legend-row" aria-hidden="true"><span class="av2-skeleton av2-sk-line-sm" style="width:72px;"></span><span class="av2-skeleton av2-sk-line-sm" style="width:52px;"></span></div>
                        </div>
                    </div>
                </article>
            </section>

            <!-- ROW 3: 4:8 Ranked Locations + Best Selling Products (No Search Wrap, No Clipping) -->
            <section class="av2-bento-grid" aria-label="Khu vực giao hàng và sản phẩm bán chạy">
                <!-- Left (4 col): Ranked Locations (Real DB orders) -->
                <article class="av2-card av2-col-4">
                    <div class="av2-card-body av2-dash-card-fill">
                        <div class="av2-card-header" style="flex-wrap:nowrap;">
                            <div style="min-width:0;">
                                <h2 class="av2-card-title">Doanh thu theo khu vực</h2>
                                <p class="av2-card-desc">Theo địa chỉ nhận hàng thực tế</p>
                            </div>
                            <button type="button" class="av2-btn av2-btn-outline av2-btn-sm" id="exportLocationSalesBtn" style="flex-shrink:0;">Xuất CSV</button>
                        </div>

                        <div class="av2-loc-list" id="salesByLocationList">
                            <div class="av2-loc-bar-row" aria-hidden="true"><div class="av2-loc-row-head"><span class="av2-skeleton av2-sk-line-sm" style="width:88px;"></span><span class="av2-skeleton av2-sk-line-sm" style="width:96px;"></span></div><div class="av2-loc-track"><span class="av2-skeleton av2-sk-line" style="height:4px;"></span></div></div>
                            <div class="av2-loc-bar-row" aria-hidden="true"><div class="av2-loc-row-head"><span class="av2-skeleton av2-sk-line-sm" style="width:72px;"></span><span class="av2-skeleton av2-sk-line-sm" style="width:84px;"></span></div><div class="av2-loc-track"><span class="av2-skeleton av2-sk-line" style="height:4px;"></span></div></div>
                            <div class="av2-loc-bar-row" aria-hidden="true"><div class="av2-loc-row-head"><span class="av2-skeleton av2-sk-line-sm" style="width:96px;"></span><span class="av2-skeleton av2-sk-line-sm" style="width:76px;"></span></div><div class="av2-loc-track"><span class="av2-skeleton av2-sk-line" style="height:4px;"></span></div></div>
                        </div>
                    </div>
                </article>

                <!-- Right (8 col): Best Selling Products -->
                <article class="av2-card av2-col-8">
                    <div class="av2-card-body av2-dash-card-fill">
                        <div class="av2-dash-table-header">
                            <div>
                                <h2 class="av2-card-title">Sản phẩm bán chạy</h2>
                                <p class="av2-card-desc">Xếp hạng theo doanh thu đơn hợp lệ</p>
                            </div>
                            <div class="av2-dash-table-controls">
                                <div class="av2-dash-search-box">
                                    <svg class="av2-dash-search-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                        <circle cx="11" cy="11" r="8"></circle>
                                        <line x1="21" y1="21" x2="16.65" y2="16.65"></line>
                                    </svg>
                                    <input type="search" class="av2-input" id="dashProductSearch" placeholder="Tìm sản phẩm hoặc mã" aria-label="Tìm tên hoặc mã sản phẩm" />
                                </div>
                                <a href="${env}/admin/product/list" class="av2-btn av2-btn-outline av2-btn-sm">Xem kho</a>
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
                                <tr aria-hidden="true"><td><div class="av2-sk-cell-media"><span class="av2-skeleton av2-sk-thumb"></span><div class="av2-sk-stack"><span class="av2-skeleton av2-sk-line" style="width:68%;"></span><span class="av2-skeleton av2-sk-line-sm" style="width:36%;"></span></div></div></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:80px;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-line" style="width:84px; margin-left:auto;"></span></td></tr>
                                <tr aria-hidden="true"><td><div class="av2-sk-cell-media"><span class="av2-skeleton av2-sk-thumb"></span><div class="av2-sk-stack"><span class="av2-skeleton av2-sk-line" style="width:56%;"></span><span class="av2-skeleton av2-sk-line-sm" style="width:32%;"></span></div></div></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:80px;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-line" style="width:84px; margin-left:auto;"></span></td></tr>
                                <tr aria-hidden="true"><td><div class="av2-sk-cell-media"><span class="av2-skeleton av2-sk-thumb"></span><div class="av2-sk-stack"><span class="av2-skeleton av2-sk-line" style="width:74%;"></span><span class="av2-skeleton av2-sk-line-sm" style="width:38%;"></span></div></div></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:80px;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-line" style="width:84px; margin-left:auto;"></span></td></tr>
                                <tr aria-hidden="true"><td><div class="av2-sk-cell-media"><span class="av2-skeleton av2-sk-thumb"></span><div class="av2-sk-stack"><span class="av2-skeleton av2-sk-line" style="width:62%;"></span><span class="av2-skeleton av2-sk-line-sm" style="width:34%;"></span></div></div></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:80px;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-line" style="width:84px; margin-left:auto;"></span></td></tr>
                                <tr aria-hidden="true"><td><div class="av2-sk-cell-media"><span class="av2-skeleton av2-sk-thumb"></span><div class="av2-sk-stack"><span class="av2-skeleton av2-sk-line" style="width:50%;"></span><span class="av2-skeleton av2-sk-line-sm" style="width:30%;"></span></div></div></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:80px;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-line" style="width:84px; margin-left:auto;"></span></td></tr>
                                </tbody>
                            </table>
                        </div>

                        <div class="av2-table-footer">
                            <span id="dashProductsPageInfo"><span class="av2-skeleton av2-sk-sub" style="width:96px;" aria-hidden="true"></span></span>
                            <div class="av2-pagination">
                                <button type="button" class="av2-page-btn" id="dashProductsPrevBtn" aria-label="Trang sản phẩm trước">
                                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m15 18-6-6 6-6"/></svg>
                                </button>
                                <button type="button" class="av2-page-btn" id="dashProductsNextBtn" aria-label="Trang sản phẩm tiếp">
                                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m9 18 6-6-6-6"/></svg>
                                </button>
                            </div>
                        </div>
                    </div>
                </article>
            </section>

            <!-- ROW 4: Full-width Recent Orders Ledger -->
            <section class="av2-bento-grid" aria-label="Đơn hàng gần đây">
                <article class="av2-card av2-col-12">
                    <div class="av2-card-body av2-dash-card-fill">
                        <div class="av2-dash-table-header">
                            <div>
                                <h2 class="av2-card-title">Đơn hàng gần đây</h2>
                                <p class="av2-card-desc">Danh sách giao dịch mới nhất trong hệ thống</p>
                            </div>
                            <div class="av2-dash-table-controls">
                                <div class="av2-dash-search-box">
                                    <svg class="av2-dash-search-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                        <circle cx="11" cy="11" r="8"></circle>
                                        <line x1="21" y1="21" x2="16.65" y2="16.65"></line>
                                    </svg>
                                    <input type="search" class="av2-input" id="dashOrderSearch" placeholder="Tìm mã đơn, khách hàng" aria-label="Tìm mã đơn hoặc tên khách hàng" />
                                </div>
                                <select class="av2-select av2-dash-filter-select" id="dashOrderStatusFilter" aria-label="Lọc trạng thái đơn hàng">
                                    <option value="ALL">Tất cả trạng thái</option>
                                    <option value="DELIVERED">Đã giao</option>
                                    <option value="SHIPPING">Đang giao</option>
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
                                    <th>Mã đơn</th>
                                    <th>Thời gian</th>
                                    <th>Khách hàng</th>
                                    <th>Trạng thái</th>
                                    <th style="text-align:right;">Tổng tiền</th>
                                    <th style="text-align:right; width:96px;"><span class="av2-sr-only">Thao tác</span></th>
                                </tr>
                                </thead>
                                <tbody id="recentOrdersBody">
                                <tr aria-hidden="true"><td><span class="av2-skeleton av2-sk-line" style="width:40px;"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:104px;"></span></td><td><div class="av2-sk-cell-media"><span class="av2-skeleton av2-sk-avatar"></span><span class="av2-skeleton av2-sk-line" style="width:120px;"></span></div></td><td><span class="av2-skeleton av2-sk-badge"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-line" style="width:84px; margin-left:auto;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-btn" style="margin-left:auto;"></span></td></tr>
                                <tr aria-hidden="true"><td><span class="av2-skeleton av2-sk-line" style="width:40px;"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:104px;"></span></td><td><div class="av2-sk-cell-media"><span class="av2-skeleton av2-sk-avatar"></span><span class="av2-skeleton av2-sk-line" style="width:104px;"></span></div></td><td><span class="av2-skeleton av2-sk-badge"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-line" style="width:84px; margin-left:auto;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-btn" style="margin-left:auto;"></span></td></tr>
                                <tr aria-hidden="true"><td><span class="av2-skeleton av2-sk-line" style="width:40px;"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:104px;"></span></td><td><div class="av2-sk-cell-media"><span class="av2-skeleton av2-sk-avatar"></span><span class="av2-skeleton av2-sk-line" style="width:136px;"></span></div></td><td><span class="av2-skeleton av2-sk-badge"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-line" style="width:84px; margin-left:auto;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-btn" style="margin-left:auto;"></span></td></tr>
                                <tr aria-hidden="true"><td><span class="av2-skeleton av2-sk-line" style="width:40px;"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:104px;"></span></td><td><div class="av2-sk-cell-media"><span class="av2-skeleton av2-sk-avatar"></span><span class="av2-skeleton av2-sk-line" style="width:112px;"></span></div></td><td><span class="av2-skeleton av2-sk-badge"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-line" style="width:84px; margin-left:auto;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-btn" style="margin-left:auto;"></span></td></tr>
                                <tr aria-hidden="true"><td><span class="av2-skeleton av2-sk-line" style="width:40px;"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:104px;"></span></td><td><div class="av2-sk-cell-media"><span class="av2-skeleton av2-sk-avatar"></span><span class="av2-skeleton av2-sk-line" style="width:128px;"></span></div></td><td><span class="av2-skeleton av2-sk-badge"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-line" style="width:84px; margin-left:auto;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-btn" style="margin-left:auto;"></span></td></tr>
                                </tbody>
                            </table>
                        </div>

                        <div class="av2-table-footer">
                            <span id="dashOrdersPageInfo"><span class="av2-skeleton av2-sk-sub" style="width:112px;" aria-hidden="true"></span></span>
                            <div class="av2-pagination">
                                <button type="button" class="av2-page-btn" id="dashOrdersPrevBtn" aria-label="Trang đơn hàng trước">
                                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m15 18-6-6 6-6"/></svg>
                                </button>
                                <button type="button" class="av2-page-btn" id="dashOrdersNextBtn" aria-label="Trang đơn hàng tiếp">
                                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m9 18 6-6-6-6"/></svg>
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
<script src="${env}/js/admin/pages/dashboard.js?v=20261212c"></script>
</body>
</html>
