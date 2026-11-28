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
                    <div class="av2-eyebrow">
                        <span class="av2-eyebrow-dot"></span>
                        <span>GROWTH ENGINE / PROMOTIONS & REWARDS</span>
                    </div>
                    <h1 class="av2-page-title">Quản lý Mã Giảm Giá</h1>
                    <p class="av2-page-subtitle">Kiểm soát chiến dịch khuyến mãi, tỷ lệ chiết khấu và giới hạn lượt sử dụng toàn hệ thống.</p>
                </div>
                <div style="display:flex; align-items:center; gap:10px;">
                    <button class="av2-btn av2-btn-primary" id="openCreateCouponBtn" type="button">
                        <span>+ Tạo mã ưu đãi</span>
                    </button>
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
                        <div class="av2-kpi-sub">Số mã được thiết lập trong hệ thống</div>
                    </div>
                </div>
                <div class="av2-bezel">
                    <div class="av2-bezel-core av2-kpi-card">
                        <div class="av2-kpi-header"><span class="av2-kpi-label">Đang kích hoạt</span></div>
                        <div class="av2-kpi-value" id="kpiActiveCoupons" style="color:var(--av2-status-success);">0</div>
                        <div class="av2-kpi-sub">Mã đang mở cho khách hàng áp dụng</div>
                    </div>
                </div>
                <div class="av2-bezel">
                    <div class="av2-bezel-core av2-kpi-card">
                        <div class="av2-kpi-header"><span class="av2-kpi-label">Tạm dừng / Hết hạn</span></div>
                        <div class="av2-kpi-value" id="kpiInactiveCoupons" style="color:var(--av2-status-warn);">0</div>
                        <div class="av2-kpi-sub">Mã đã khóa hoặc quá hạn hiệu lực</div>
                    </div>
                </div>
                <div class="av2-bezel">
                    <div class="av2-bezel-core av2-kpi-card">
                        <div class="av2-kpi-header"><span class="av2-kpi-label">Tổng lượt đã dùng</span></div>
                        <div class="av2-kpi-value" id="kpiTotalUsage">0</div>
                        <div class="av2-kpi-sub">Số lần khách hàng đã redeem thành công</div>
                    </div>
                </div>
            </section>

            <!-- Table Deck in Double-Bezel -->
            <section class="av2-bezel">
                <div class="av2-bezel-core" style="display:flex; flex-direction:column; gap:20px;">
                    <div style="display:flex; align-items:center; justify-content:space-between; flex-wrap:wrap; gap:12px;">
                        <div>
                            <h3 style="margin:0; font-family:var(--av2-font-heading); font-size:1.15rem; font-weight:700;">Danh sách mã ưu đãi & chiến dịch</h3>
                            <p style="margin:4px 0 0; font-size:0.82rem; color:var(--av2-ink-500);">Chuyển đổi trạng thái kích hoạt hoặc xóa mã tức thì mà không cần tải lại trang.</p>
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
                                <th>LOẠI & MỨC GIẢM</th>
                                <th>ĐIỀU KIỆN ĐƠN</th>
                                <th>HIỆU LỰC</th>
                                <th style="text-align:center;">LƯỢT DÙNG</th>
                                <th>TRẠNG THÁI</th>
                                <th style="text-align:right;">THAO TÁC</th>
                            </tr>
                            </thead>
                            <tbody id="couponTableBody">
                            <tr>
                                <td colspan="7" style="text-align:center; padding:36px 0; color:var(--av2-ink-500);">Đang tải dữ liệu mã giảm giá...</td>
                            </tr>
                            </tbody>
                        </table>
                    </div>
                </div>
            </section>
        </div>
    </main>
</div>

<!-- Slide-over Drawer for Creating Coupon -->
<aside class="av2-drawer-backdrop" id="couponDrawerBackdrop">
    <div class="av2-drawer" id="couponDrawer" style="max-width:520px;">
        <div class="av2-drawer-header">
            <div>
                <h3 class="av2-drawer-title">Tạo Mã Giảm Giá Mới</h3>
                <div class="av2-drawer-sub">Thiết lập thông số chiến dịch khuyến mãi Nike</div>
            </div>
            <button class="av2-drawer-close" id="couponDrawerCloseBtn" type="button">&times;</button>
        </div>
        <div class="av2-drawer-body">
            <form id="createCouponForm" style="display:flex; flex-direction:column; gap:16px;">
                <div style="display:flex; flex-direction:column; gap:6px;">
                    <label style="font-size:0.8rem; font-weight:700; text-transform:uppercase; color:var(--av2-ink-700);">Mã ưu đãi (Code) *</label>
                    <input class="av2-input" id="formCouponCode" type="text" placeholder="Ví dụ: NIKEVIP20" style="text-transform:uppercase; font-family:var(--av2-font-mono); font-weight:700;" required />
                </div>

                <div style="display:flex; flex-direction:column; gap:6px;">
                    <label style="font-size:0.8rem; font-weight:700; text-transform:uppercase; color:var(--av2-ink-700);">Mô tả chiến dịch</label>
                    <input class="av2-input" id="formCouponDesc" type="text" placeholder="Ví dụ: Giảm 20% cho thành viên mới" />
                </div>

                <div style="display:grid; grid-template-columns:1fr 1fr; gap:12px;">
                    <div style="display:flex; flex-direction:column; gap:6px;">
                        <label style="font-size:0.8rem; font-weight:700; text-transform:uppercase; color:var(--av2-ink-700);">Loại chiết khấu *</label>
                        <select class="av2-input" id="formDiscountType">
                            <option value="PERCENTAGE">Phần trăm (%)</option>
                            <option value="FIXED_AMOUNT">Số tiền cố định (₫)</option>
                        </select>
                    </div>
                    <div style="display:flex; flex-direction:column; gap:6px;">
                        <label style="font-size:0.8rem; font-weight:700; text-transform:uppercase; color:var(--av2-ink-700);">Giá trị giảm *</label>
                        <input class="av2-input" id="formDiscountValue" type="number" step="any" min="0" placeholder="10 hoặc 50000" required />
                    </div>
                </div>

                <div style="display:grid; grid-template-columns:1fr 1fr; gap:12px;">
                    <div style="display:flex; flex-direction:column; gap:6px;">
                        <label style="font-size:0.8rem; font-weight:700; text-transform:uppercase; color:var(--av2-ink-700);">Đơn tối thiểu (₫)</label>
                        <input class="av2-input" id="formMinOrder" type="number" step="any" min="0" placeholder="0" />
                    </div>
                    <div style="display:flex; flex-direction:column; gap:6px;">
                        <label style="font-size:0.8rem; font-weight:700; text-transform:uppercase; color:var(--av2-ink-700);">Giảm tối đa (₫)</label>
                        <input class="av2-input" id="formMaxDiscount" type="number" step="any" min="0" placeholder="Không bắt buộc" />
                    </div>
                </div>

                <div style="display:grid; grid-template-columns:1fr 1fr; gap:12px;">
                    <div style="display:flex; flex-direction:column; gap:6px;">
                        <label style="font-size:0.8rem; font-weight:700; text-transform:uppercase; color:var(--av2-ink-700);">Bắt đầu từ *</label>
                        <input class="av2-input" id="formStartDate" type="datetime-local" required />
                    </div>
                    <div style="display:flex; flex-direction:column; gap:6px;">
                        <label style="font-size:0.8rem; font-weight:700; text-transform:uppercase; color:var(--av2-ink-700);">Hết hạn lúc *</label>
                        <input class="av2-input" id="formEndDate" type="datetime-local" required />
                    </div>
                </div>

                <div style="display:flex; flex-direction:column; gap:6px;">
                    <label style="font-size:0.8rem; font-weight:700; text-transform:uppercase; color:var(--av2-ink-700);">Giới hạn lượt dùng</label>
                    <input class="av2-input" id="formUsageLimit" type="number" min="1" placeholder="Để trống nếu không giới hạn" />
                </div>
            </form>
        </div>
        <div class="av2-drawer-footer">
            <button class="av2-btn av2-btn-outline" id="couponDrawerCancelBtn" type="button">Hủy</button>
            <button class="av2-btn av2-btn-primary" id="couponDrawerSubmitBtn" type="button">
                <span>Khởi tạo mã</span>
            </button>
        </div>
    </div>
</aside>

<jsp:include page="/WEB-INF/views/administrator/layout/js.jsp" />
<script src="${env}/js/admin/pages/coupons.js"></script>
</body>
</html>
