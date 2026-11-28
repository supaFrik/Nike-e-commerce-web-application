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
                        <span>7 ngày gần nhất</span>
                    </button>
                    <button class="av2-btn av2-btn-primary" id="exportDashboardReportBtn" type="button" style="font-size:0.8rem;">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="7 10 12 15 17 10"/><line x1="12" y1="15" x2="12" y2="3"/></svg>
                        <span>Xuất báo cáo</span>
                    </button>
                </div>
            </div>

            <!-- 4 Clean Standard KPI Cards with Mini Area Sparklines (Shadcn Stat Card 8) -->
            <section class="av2-kpi-grid" id="dashboardKpiGrid" style="margin-bottom:20px;">
                <!-- KPI 1: Net Revenue -->
                <div class="av2-card" style="overflow:hidden;">
                    <div class="av2-card-body" style="padding:16px 18px 10px; display:flex; flex-direction:column; justify-content:space-between; height:100%;">
                        <div>
                            <div style="display:flex; justify-content:space-between; align-items:flex-start; margin-bottom:8px;">
                                <span class="av2-kpi-label" style="font-size:0.8rem; font-weight:600; color:var(--av2-ink-600);">Doanh thu thực tế</span>
                                <span class="av2-badge av2-badge-success" style="padding:1px 7px; font-size:0.7rem; font-weight:700;">+18.4%</span>
                            </div>
                            <div class="av2-kpi-value" id="kpiNetRevenue" style="font-size:1.75rem; font-weight:800; letter-spacing:-0.03em; line-height:1.15; color:var(--av2-ink-950);">0 ₫</div>
                            <div style="font-size:0.72rem; color:var(--av2-ink-500); margin-top:4px;" id="kpiGrossSub">Tổng gộp: 0 ₫</div>
                        </div>
                        <!-- Area Sparkline -->
                        <div style="margin-top:10px; height:38px; width:100%;">
                            <svg viewBox="0 0 120 38" preserveAspectRatio="none" style="width:100%; height:100%; display:block;">
                                <defs>
                                    <linearGradient id="sparkNetRev" x1="0" y1="0" x2="0" y2="1">
                                        <stop offset="0%" stop-color="#16a34a" stop-opacity="0.25"/>
                                        <stop offset="100%" stop-color="#16a34a" stop-opacity="0.0"/>
                                    </linearGradient>
                                </defs>
                                <path d="M 0,30 Q 20,28 35,22 T 70,18 T 95,8 T 120,4 L 120,38 L 0,38 Z" fill="url(#sparkNetRev)" />
                                <path d="M 0,30 Q 20,28 35,22 T 70,18 T 95,8 T 120,4" fill="none" stroke="#16a34a" stroke-width="2" stroke-linecap="round"/>
                            </svg>
                        </div>
                    </div>
                </div>

                <!-- KPI 2: Average Order Value (AOV) -->
                <div class="av2-card" style="overflow:hidden;">
                    <div class="av2-card-body" style="padding:16px 18px 10px; display:flex; flex-direction:column; justify-content:space-between; height:100%;">
                        <div>
                            <div style="display:flex; justify-content:space-between; align-items:flex-start; margin-bottom:8px;">
                                <span class="av2-kpi-label" style="font-size:0.8rem; font-weight:600; color:var(--av2-ink-600);">Giá trị đơn TB (AOV)</span>
                                <span class="av2-badge av2-badge-success" style="padding:1px 7px; font-size:0.7rem; font-weight:700;">+8.2%</span>
                            </div>
                            <div class="av2-kpi-value" id="kpiAov" style="font-size:1.75rem; font-weight:800; letter-spacing:-0.03em; line-height:1.15; color:var(--av2-ink-950);">1.850.000 ₫</div>
                            <div style="font-size:0.72rem; color:var(--av2-ink-500); margin-top:4px;">Mục tiêu: 1.5M ₫ / đơn</div>
                        </div>
                        <!-- Area Sparkline -->
                        <div style="margin-top:10px; height:38px; width:100%;">
                            <svg viewBox="0 0 120 38" preserveAspectRatio="none" style="width:100%; height:100%; display:block;">
                                <defs>
                                    <linearGradient id="sparkAov" x1="0" y1="0" x2="0" y2="1">
                                        <stop offset="0%" stop-color="#2563eb" stop-opacity="0.25"/>
                                        <stop offset="100%" stop-color="#2563eb" stop-opacity="0.0"/>
                                    </linearGradient>
                                </defs>
                                <path d="M 0,25 Q 25,28 50,18 T 85,14 T 120,6 L 120,38 L 0,38 Z" fill="url(#sparkAov)" />
                                <path d="M 0,25 Q 25,28 50,18 T 85,14 T 120,6" fill="none" stroke="#2563eb" stroke-width="2" stroke-linecap="round"/>
                            </svg>
                        </div>
                    </div>
                </div>

                <!-- KPI 3: Fulfillment SLA % -->
                <div class="av2-card" style="overflow:hidden;">
                    <div class="av2-card-body" style="padding:16px 18px 10px; display:flex; flex-direction:column; justify-content:space-between; height:100%;">
                        <div>
                            <div style="display:flex; justify-content:space-between; align-items:flex-start; margin-bottom:8px;">
                                <span class="av2-kpi-label" style="font-size:0.8rem; font-weight:600; color:var(--av2-ink-600);">Tỷ lệ cam kết SLA</span>
                                <span class="av2-badge av2-badge-success" style="padding:1px 7px; font-size:0.7rem; font-weight:700;">≥95% chuẩn</span>
                            </div>
                            <div class="av2-kpi-value" id="kpiFulfillmentSla" style="font-size:1.75rem; font-weight:800; letter-spacing:-0.03em; line-height:1.15; color:var(--av2-ink-950);">98.6%</div>
                            <div style="display:flex; align-items:center; gap:6px; margin-top:4px;">
                                <span id="kpiPendingBadge" class="av2-badge av2-badge-warn" style="font-size:0.7rem; padding:1px 6px;">3 đơn chờ xuất</span>
                            </div>
                        </div>
                        <!-- Area Sparkline -->
                        <div style="margin-top:10px; height:38px; width:100%;">
                            <svg viewBox="0 0 120 38" preserveAspectRatio="none" style="width:100%; height:100%; display:block;">
                                <defs>
                                    <linearGradient id="sparkSla" x1="0" y1="0" x2="0" y2="1">
                                        <stop offset="0%" stop-color="#0f172a" stop-opacity="0.25"/>
                                        <stop offset="100%" stop-color="#0f172a" stop-opacity="0.0"/>
                                    </linearGradient>
                                </defs>
                                <path d="M 0,16 Q 30,12 60,14 T 95,8 T 120,6 L 120,38 L 0,38 Z" fill="url(#sparkSla)" />
                                <path d="M 0,16 Q 30,12 60,14 T 95,8 T 120,6" fill="none" stroke="#0f172a" stroke-width="2" stroke-linecap="round"/>
                            </svg>
                        </div>
                    </div>
                </div>

                <!-- KPI 4: Units in Stock -->
                <div class="av2-card" style="overflow:hidden;">
                    <div class="av2-card-body" style="padding:16px 18px 10px; display:flex; flex-direction:column; justify-content:space-between; height:100%;">
                        <div>
                            <div style="display:flex; justify-content:space-between; align-items:flex-start; margin-bottom:8px;">
                                <span class="av2-kpi-label" style="font-size:0.8rem; font-weight:600; color:var(--av2-ink-600);">Tổng lượng tồn kho</span>
                                <span id="kpiLowStockBadge" class="av2-badge av2-badge-danger" style="font-size:0.7rem; padding:1px 6px;">2 mã sắp hết</span>
                            </div>
                            <div class="av2-kpi-value" id="kpiTotalStock" style="font-size:1.75rem; font-weight:800; letter-spacing:-0.03em; line-height:1.15; color:var(--av2-ink-950);">11.372</div>
                            <div style="font-size:0.72rem; color:var(--av2-ink-500); margin-top:4px;" id="kpiProductCount">48 sản phẩm đang mở bán</div>
                        </div>
                        <!-- Area Sparkline -->
                        <div style="margin-top:10px; height:38px; width:100%;">
                            <svg viewBox="0 0 120 38" preserveAspectRatio="none" style="width:100%; height:100%; display:block;">
                                <defs>
                                    <linearGradient id="sparkStock" x1="0" y1="0" x2="0" y2="1">
                                        <stop offset="0%" stop-color="#d97706" stop-opacity="0.25"/>
                                        <stop offset="100%" stop-color="#d97706" stop-opacity="0.0"/>
                                    </linearGradient>
                                </defs>
                                <path d="M 0,10 Q 30,14 60,20 T 90,24 T 120,28 L 120,38 L 0,38 Z" fill="url(#sparkStock)" />
                                <path d="M 0,10 Q 30,14 60,20 T 90,24 T 120,28" fill="none" stroke="#d97706" stroke-width="2" stroke-linecap="round"/>
                            </svg>
                        </div>
                    </div>
                </div>
            </section>

            <!-- Row 1: 8/12 Smooth Area Chart (Left) + 4/12 Fulfillment Status Mix (Right) -->
            <section class="av2-bento-grid" style="margin-bottom:20px;">
                <!-- Smooth Area Chart (8 col) -->
                <article class="av2-card av2-col-8">
                    <div class="av2-card-body" style="height:100%; display:flex; flex-direction:column; padding:20px 24px;">
                        <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:16px; flex-wrap:wrap; gap:12px;">
                            <div>
                                <h3 style="margin:0; font-size:1rem; font-weight:700; color:var(--av2-ink-950);">Xu hướng Doanh thu Nike Direct</h3>
                                <p style="margin:3px 0 0; font-size:0.78rem; color:var(--av2-ink-500);">Biểu đồ diện tích biến thiên theo chu kỳ vận hành</p>
                            </div>
                            <div style="display:flex; align-items:center; gap:8px;">
                                <div style="display:inline-flex; padding:3px; background:var(--av2-surface-subtle); border-radius:6px; font-size:0.75rem;">
                                    <button type="button" class="av2-chart-tab is-active" id="chartTab7D" style="padding:4px 10px; border-radius:4px; font-weight:600; border:none; cursor:pointer; background:var(--av2-surface-core); color:var(--av2-ink-950); box-shadow:0 1px 2px rgba(0,0,0,0.05);">7 ngày</button>
                                    <button type="button" class="av2-chart-tab" id="chartTab30D" style="padding:4px 10px; border-radius:4px; font-weight:600; border:none; cursor:pointer; background:transparent; color:var(--av2-ink-500);">30 ngày</button>
                                </div>
                            </div>
                        </div>

                        <!-- Area Chart SVG Container -->
                        <div style="position:relative; flex:1; min-height:220px; width:100%;" id="mainAreaChartWrap">
                            <svg id="mainAreaChartSvg" viewBox="0 0 600 200" preserveAspectRatio="none" style="width:100%; height:200px; display:block; overflow:visible;">
                                <defs>
                                    <linearGradient id="areaChartGradient" x1="0" y1="0" x2="0" y2="1">
                                        <stop offset="0%" stop-color="#0f172a" stop-opacity="0.28"/>
                                        <stop offset="100%" stop-color="#0f172a" stop-opacity="0.01"/>
                                    </linearGradient>
                                </defs>

                                <!-- Grid lines -->
                                <g class="chart-gridlines" stroke="var(--av2-hairline)" stroke-width="1" stroke-dasharray="3,3">
                                    <line x1="40" y1="20" x2="590" y2="20" />
                                    <line x1="40" y1="65" x2="590" y2="65" />
                                    <line x1="40" y1="110" x2="590" y2="110" />
                                    <line x1="40" y1="155" x2="590" y2="155" />
                                </g>

                                <!-- Y Axis Labels -->
                                <g class="chart-yaxis-labels" font-size="10" fill="var(--av2-ink-400)" font-family="var(--av2-font-mono)">
                                    <text x="32" y="24" text-anchor="end" id="yTick4">3M</text>
                                    <text x="32" y="69" text-anchor="end" id="yTick3">2M</text>
                                    <text x="32" y="114" text-anchor="end" id="yTick2">1M</text>
                                    <text x="32" y="159" text-anchor="end" id="yTick1">0</text>
                                </g>

                                <!-- Smooth Area Fill & Line Path (Populated by JS) -->
                                <path id="chartAreaFill" d="" fill="url(#areaChartGradient)"></path>
                                <path id="chartAreaLine" d="" fill="none" stroke="#0f172a" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"></path>

                                <!-- Interactive Hover Group -->
                                <g id="chartHoverGroup" style="display:none;">
                                    <line id="chartHoverRule" x1="0" y1="10" x2="0" y2="160" stroke="#0f172a" stroke-width="1" stroke-dasharray="4,4"></line>
                                    <circle id="chartHoverDot" cx="0" cy="0" r="4.5" fill="#ffffff" stroke="#0f172a" stroke-width="2.5"></circle>
                                </g>

                                <!-- X Axis Labels (Populated by JS) -->
                                <g id="chartXAxisGroup" font-size="11" fill="var(--av2-ink-500)" font-family="var(--av2-font-mono)" text-anchor="middle">
                                    <!-- Dynamic -->
                                </g>
                            </svg>

                            <!-- Tooltip floating card -->
                            <div id="chartTooltip" style="position:absolute; display:none; background:var(--av2-surface-obsidian); color:#ffffff; padding:8px 12px; border-radius:6px; font-size:0.75rem; pointer-events:none; z-index:30; box-shadow:var(--av2-shadow-toast); white-space:nowrap;"></div>
                        </div>
                    </div>
                </article>

                <!-- Fulfillment Status Mix (4 col) -->
                <article class="av2-card av2-col-4">
                    <div class="av2-card-body" style="height:100%; display:flex; flex-direction:column; padding:20px;">
                        <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:14px;">
                            <div>
                                <h3 style="margin:0; font-size:1rem; font-weight:700; color:var(--av2-ink-950);">Trạng thái đơn hàng</h3>
                                <p style="margin:2px 0 0; font-size:0.75rem; color:var(--av2-ink-500);">Phân bổ chu kỳ xử lý fulfillment</p>
                            </div>
                            <span class="av2-badge av2-badge-success" style="font-size:0.72rem; padding:1px 6px;">Live</span>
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
