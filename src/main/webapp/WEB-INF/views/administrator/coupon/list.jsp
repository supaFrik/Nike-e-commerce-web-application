<%@ include file="/WEB-INF/views/common/variables.jsp" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Nike Direct — Quản lý Mã Giảm Giá</title>
    <jsp:include page="/WEB-INF/views/administrator/layout/css.jsp" />
</head>
<body data-admin-v2 data-page="coupons">
<div class="av2-shell">
    <jsp:include page="/WEB-INF/views/administrator/layout/sidebar.jsp">
        <jsp:param name="activeNav" value="coupons" />
    </jsp:include>

    <main class="av2-main">
        <jsp:include page="/WEB-INF/views/administrator/layout/header.jsp">
            <jsp:param name="pageTitle" value="Mã ưu đãi" />
        </jsp:include>

        <div class="av2-content-wrap">
            <!-- Single Clean Page Action Header -->
            <div class="av2-page-header">
                <div class="av2-page-header-left">
                    <h1 class="av2-page-title">Mã Giảm Giá</h1>
                </div>
                <div class="av2-page-header-actions">
                    <a class="av2-btn av2-btn-primary" id="openCreateCouponBtn" href="${env}/admin/coupon/add">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <path d="M5 12h14"/><path d="M12 5v14"/>
                        </svg>
                        <span>Tạo mã ưu đãi</span>
                    </a>
                </div>
            </div>

            <!-- Compact 4-Card KPI Grid -->
            <section class="av2-kpi-grid" aria-label="Chỉ số mã ưu đãi">
                <div class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <div class="av2-kpi-header">
                            <span class="av2-kpi-label">Tổng Coupon</span>
                            <svg class="av2-kpi-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                <path d="M2 9a3 3 0 0 1 0 6v2a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2v-2a3 3 0 0 1 0-6V7a2 2 0 0 0-2-2H4a2 2 0 0 0-2 2Z"/><path d="M13 5v2"/><path d="M13 17v2"/><path d="M13 11v2"/>
                            </svg>
                        </div>
                        <div class="av2-kpi-value" id="kpiTotalCoupons">0</div>
                    </div>
                </div>

                <div class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <div class="av2-kpi-header">
                            <span class="av2-kpi-label">Đang kích hoạt</span>
                            <svg class="av2-kpi-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                <path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"/><path d="m9 11 3 3L22 4"/>
                            </svg>
                        </div>
                        <div class="av2-kpi-value" id="kpiActiveCoupons" style="color:var(--av2-status-success);">0</div>
                    </div>
                </div>

                <div class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <div class="av2-kpi-header">
                            <span class="av2-kpi-label">Tạm dừng / Hết hạn</span>
                            <svg class="av2-kpi-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                <circle cx="12" cy="12" r="10"/><line x1="10" x2="10" y1="15" y2="9"/><line x1="14" x2="14" y1="15" y2="9"/>
                            </svg>
                        </div>
                        <div class="av2-kpi-value" id="kpiInactiveCoupons" style="color:var(--av2-status-warn);">0</div>
                    </div>
                </div>

                <div class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <div class="av2-kpi-header">
                            <span class="av2-kpi-label">Lượt đã dùng</span>
                            <svg class="av2-kpi-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                <polyline points="22 7 13.5 15.5 8.5 10.5 2 17"/><polyline points="16 7 22 7 22 13"/>
                            </svg>
                        </div>
                        <div class="av2-kpi-value" id="kpiTotalUsage">0</div>
                    </div>
                </div>
            </section>

            <!-- Coupons Data Table Card -->
            <section class="av2-card">
                <div class="av2-card-body" style="display:flex; flex-direction:column; gap:14px;">
                    <div class="av2-card-header" style="margin-bottom:0;">
                        <div>
                            <h2 class="av2-card-title">Danh sách mã ưu đãi</h2>
                            <p class="av2-card-desc">Tìm kiếm, lọc trạng thái và bật/tắt hiệu lực mã giảm giá tức thì.</p>
                        </div>
                        <span class="av2-badge av2-badge-neutral" id="couponCountBadge">Đang tải...</span>
                    </div>

                    <div class="av2-toolbar">
                        <div class="av2-tabs-list" id="couponStatusFilter" role="tablist" aria-label="Lọc trạng thái mã giảm giá">
                            <button class="av2-tabs-trigger av2-chip is-active" type="button" data-filter="ALL">Tất cả</button>
                            <button class="av2-tabs-trigger av2-chip" type="button" data-filter="ACTIVE">Đang hoạt động</button>
                            <button class="av2-tabs-trigger av2-chip" type="button" data-filter="INACTIVE">Tạm dừng / Khóa</button>
                        </div>
                        <div style="flex:1 1 200px; max-width:300px; min-width:0;">
                            <input class="av2-input" id="couponSearch" type="search" placeholder="Tìm theo mã hoặc mô tả...">
                        </div>
                    </div>

                    <div class="av2-table-wrap">
                        <table class="av2-table">
                            <thead>
                            <tr>
                                <th>Mã code</th>
                                <th>Mô tả chiến dịch</th>
                                <th>Mức giảm</th>
                                <th>Điều kiện đơn</th>
                                <th>Hiệu lực</th>
                                <th style="text-align:center;">Lượt dùng</th>
                                <th>Trạng thái</th>
                                <th style="text-align:right;">Thao tác</th>
                            </tr>
                            </thead>
                            <tbody id="couponTableBody">
                            <tr>
                                <td colspan="8" style="text-align:center; padding:36px 12px; color:var(--av2-ink-500);">Đang tải dữ liệu mã giảm giá...</td>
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
<script src="${env}/js/admin/pages/coupons.js"></script>
</body>
</html>
