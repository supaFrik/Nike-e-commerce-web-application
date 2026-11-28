<%@ include file="/WEB-INF/views/common/variables.jsp" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Nike Promotions — Quản lý Mã Giảm Giá</title>
    <jsp:include page="/WEB-INF/views/administrator/layout/css.jsp" />
</head>
<body data-admin-v2 data-page="coupons">
<div class="av2-shell">
    <jsp:include page="/WEB-INF/views/administrator/layout/sidebar.jsp">
        <jsp:param name="activeNav" value="coupons" />
    </jsp:include>

    <main class="av2-main">
        <!-- Top Global Header (Shadcn style) -->
        <jsp:include page="/WEB-INF/views/administrator/layout/header.jsp" />

        <header class="av2-topbar">
            <div class="av2-topbar-inner">
                <div>
                    <h1 class="av2-page-title">Quản lý Mã Giảm Giá</h1>
                    <p class="av2-page-subtitle">Chiến dịch khuyến mãi, mức chiết khấu và giới hạn sử dụng.</p>
                </div>
                <div style="display:flex; align-items:center; gap:10px;">
                    <a class="av2-btn av2-btn-primary" id="openCreateCouponBtn" href="${env}/admin/coupon/add">
                        <span>+ Tạo mã ưu đãi</span>
                    </a>
                </div>
            </div>
        </header>

        <div class="av2-content-wrap">
            <!-- 4 Double-Bezel KPI Cards -->
            <section class="av2-kpi-grid">
                <div class="av2-bezel">
                    <div class="av2-bezel-core av2-kpi-card">
                        <div class="av2-kpi-header"><span class="av2-kpi-label">Tổng Coupon</span></div>
                        <div class="av2-kpi-value" id="kpiTotalCoupons">0</div>
                    </div>
                </div>
                <div class="av2-bezel">
                    <div class="av2-bezel-core av2-kpi-card">
                        <div class="av2-kpi-header"><span class="av2-kpi-label">Đang kích hoạt</span></div>
                        <div class="av2-kpi-value" id="kpiActiveCoupons" style="color:var(--av2-status-success);">0</div>
                    </div>
                </div>
                <div class="av2-bezel">
                    <div class="av2-bezel-core av2-kpi-card">
                        <div class="av2-kpi-header"><span class="av2-kpi-label">Tạm dừng / Hết hạn</span></div>
                        <div class="av2-kpi-value" id="kpiInactiveCoupons" style="color:var(--av2-status-warn);">0</div>
                    </div>
                </div>
                <div class="av2-bezel">
                    <div class="av2-bezel-core av2-kpi-card">
                        <div class="av2-kpi-header"><span class="av2-kpi-label">Tổng lượt đã dùng</span></div>
                        <div class="av2-kpi-value" id="kpiTotalUsage">0</div>
                    </div>
                </div>
            </section>

            <!-- Table Deck in Double-Bezel -->
            <section class="av2-bezel">
                <div class="av2-bezel-core" style="display:flex; flex-direction:column; gap:16px;">
                    <div style="display:flex; align-items:center; justify-content:space-between; flex-wrap:wrap; gap:12px;">
                        <div>
                            <h3 style="margin:0; font-family:var(--av2-font-heading); font-size:1.1rem; font-weight:700;">Danh sách mã ưu đãi</h3>
                        </div>
                        <span class="av2-badge av2-badge-neutral" id="couponCountBadge">Đang tải...</span>
                    </div>

                    <div class="av2-toolbar">
                        <div class="av2-chip-row" id="couponStatusFilter">
                            <button class="av2-chip is-active" type="button" data-filter="ALL">Tất cả</button>
                            <button class="av2-chip" type="button" data-filter="ACTIVE">Đang hoạt động</button>
                            <button class="av2-chip" type="button" data-filter="INACTIVE">Tạm dừng / Khóa</button>
                        </div>
                        <input class="av2-input" id="couponSearch" type="search" placeholder="Tìm theo mã hoặc mô tả..." style="min-width:300px;">
                    </div>

                    <div class="av2-table-wrap" style="box-shadow:none; border:none; padding:0;">
                        <table class="av2-table">
                            <thead>
                            <tr>
                                <th>MÃ CODE</th>
                                <th>MÔ TẢ CHIẾN DỊCH</th>
                                <th>MỨC GIẢM</th>
                                <th>ĐIỀU KIỆN ĐƠN</th>
                                <th>HIỆU LỰC</th>
                                <th style="text-align:center;">LƯỢT DÙNG</th>
                                <th>TRẠNG THÁI</th>
                                <th style="text-align:right;">THAO TÁC</th>
                            </tr>
                            </thead>
                            <tbody id="couponTableBody">
                            <tr>
                                <td colspan="8" style="text-align:center; padding:36px 0; color:var(--av2-ink-500);">Đang tải dữ liệu mã giảm giá...</td>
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

<jsp:include page="/WEB-INF/views/administrator/layout/js.jsp" />
<script src="${env}/js/admin/pages/coupons.js"></script>
</body>
</html>
