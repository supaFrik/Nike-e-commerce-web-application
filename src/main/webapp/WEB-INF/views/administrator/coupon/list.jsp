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
            <div class="av2-page-header">
                <div class="av2-page-header-left">
                    <h1 class="av2-page-title">Mã ưu đãi</h1>
                </div>
                <div class="av2-page-header-actions">
                    <a class="av2-btn av2-btn-primary" id="openCreateCouponBtn" href="${env}/admin/coupon/add">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <path d="M5 12h14"/><path d="M12 5v14"/>
                        </svg>
                        <span>Tạo mã ưu đãi</span>
                    </a>
                </div>
            </div>

            <!-- Compact 4-Card KPI Grid (Frame-0 Skeletons) -->
            <section class="av2-kpi-grid" aria-label="Chỉ số mã ưu đãi">
                <article class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <span class="av2-kpi-label">Tổng mã ưu đãi</span>
                        <div class="av2-kpi-value" id="kpiTotalCoupons"><span class="av2-skeleton av2-sk-kpi-sm" aria-hidden="true"></span></div>
                    </div>
                </article>
                <article class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <span class="av2-kpi-label">Đang kích hoạt</span>
                        <div class="av2-kpi-value" id="kpiActiveCoupons"><span class="av2-skeleton av2-sk-kpi-sm" aria-hidden="true"></span></div>
                    </div>
                </article>
                <article class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <span class="av2-kpi-label">Tạm dừng / Hết hạn</span>
                        <div class="av2-kpi-value" id="kpiInactiveCoupons"><span class="av2-skeleton av2-sk-kpi-sm" aria-hidden="true"></span></div>
                    </div>
                </article>
                <article class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <span class="av2-kpi-label">Lượt đã dùng</span>
                        <div class="av2-kpi-value" id="kpiTotalUsage"><span class="av2-skeleton av2-sk-kpi-sm" aria-hidden="true"></span></div>
                    </div>
                </article>
            </section>

            <!-- Coupons Data Table Card -->
            <section class="av2-card">
                <div class="av2-card-body" style="display:flex; flex-direction:column; gap:16px;">
                    <div class="av2-card-header" style="margin-bottom:0;">
                        <div>
                            <h2 class="av2-card-title">Danh sách mã ưu đãi</h2>
                            <p class="av2-card-desc">Lọc trạng thái và bật tắt hiệu lực mã giảm giá</p>
                        </div>
                        <span style="font-family:var(--av2-font-mono); font-size:0.75rem; color:var(--av2-ink-500);" id="couponCountBadge"><span class="av2-skeleton av2-sk-sub" style="width:76px;" aria-hidden="true"></span></span>
                    </div>

                    <div class="av2-toolbar">
                        <div class="av2-tabs-list" id="couponStatusFilter" role="tablist" aria-label="Lọc trạng thái mã giảm giá">
                            <button class="av2-tabs-trigger av2-chip is-active" type="button" data-filter="ALL">Tất cả</button>
                            <button class="av2-tabs-trigger av2-chip" type="button" data-filter="ACTIVE">Đang hoạt động</button>
                            <button class="av2-tabs-trigger av2-chip" type="button" data-filter="INACTIVE">Tạm dừng / Khóa</button>
                        </div>
                        <div style="flex:1 1 200px; max-width:300px; min-width:0;">
                            <input class="av2-input" id="couponSearch" type="search" placeholder="Tìm theo mã hoặc mô tả">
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
                            <tr aria-hidden="true"><td><span class="av2-skeleton av2-sk-line" style="width:88px;"></span></td><td><span class="av2-skeleton av2-sk-line" style="width:140px;"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:64px;"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:80px;"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:96px;"></span></td><td style="text-align:center;"><span class="av2-skeleton av2-sk-line-sm" style="width:48px; margin:0 auto;"></span></td><td><span class="av2-skeleton av2-sk-badge"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-btn" style="margin-left:auto;"></span></td></tr>
                            <tr aria-hidden="true"><td><span class="av2-skeleton av2-sk-line" style="width:80px;"></span></td><td><span class="av2-skeleton av2-sk-line" style="width:120px;"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:64px;"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:72px;"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:96px;"></span></td><td style="text-align:center;"><span class="av2-skeleton av2-sk-line-sm" style="width:48px; margin:0 auto;"></span></td><td><span class="av2-skeleton av2-sk-badge"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-btn" style="margin-left:auto;"></span></td></tr>
                            <tr aria-hidden="true"><td><span class="av2-skeleton av2-sk-line" style="width:92px;"></span></td><td><span class="av2-skeleton av2-sk-line" style="width:152px;"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:64px;"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:84px;"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:96px;"></span></td><td style="text-align:center;"><span class="av2-skeleton av2-sk-line-sm" style="width:48px; margin:0 auto;"></span></td><td><span class="av2-skeleton av2-sk-badge"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-btn" style="margin-left:auto;"></span></td></tr>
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
