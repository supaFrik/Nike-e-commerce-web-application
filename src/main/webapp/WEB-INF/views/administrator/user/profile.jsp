<%@ include file="/WEB-INF/views/common/variables.jsp" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Nike Direct — Hồ sơ Thành viên #${userId}</title>
    <jsp:include page="/WEB-INF/views/administrator/layout/css.jsp" />
</head>
<body data-admin-v2 data-page="user-profile" data-user-id="${userId}">
<div class="av2-shell">
    <jsp:include page="/WEB-INF/views/administrator/layout/sidebar.jsp">
        <jsp:param name="activeNav" value="users" />
    </jsp:include>

    <main class="av2-main">
        <jsp:include page="/WEB-INF/views/administrator/layout/header.jsp">
            <jsp:param name="pageTitle" value="Hồ sơ thành viên" />
        </jsp:include>

        <div class="av2-content-wrap">
            <!-- Single Clean Page Action Header -->
            <div class="av2-page-header">
                <div class="av2-page-header-left" style="flex-wrap:wrap;">
                    <a class="av2-btn av2-btn-outline av2-btn-sm" href="${env}/admin/users" title="Quay lại danh sách khách hàng">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <path d="m15 18-6-6 6-6"/>
                        </svg>
                        <span>Danh sách</span>
                    </a>
                    <div style="min-width:0;">
                        <div style="display:flex; align-items:center; gap:8px; flex-wrap:wrap;">
                            <h1 class="av2-page-title" id="pageUserTitle">Hồ sơ Thành viên #${userId}</h1>
                            <span class="av2-badge av2-badge-obsidian" id="userRoleBadge">CUSTOMER</span>
                        </div>
                        <p class="av2-page-subtitle">Hồ sơ khách hàng đa chiều Customer 360, lịch sử giao dịch và hành vi tiêu dùng.</p>
                    </div>
                </div>
                <div class="av2-page-header-actions">
                    <button class="av2-btn av2-btn-outline" id="toggleLockBtn" type="button">
                        <span id="lockBtnText">Khóa tài khoản</span>
                    </button>
                    <button class="av2-btn av2-btn-primary" id="changeRoleBtn" type="button">
                        <span>Đổi phân quyền</span>
                    </button>
                </div>
            </div>

            <!-- Segmented Profile Sub-Tabs -->
            <div>
                <div class="av2-tabs-list" id="profileSubTabs" role="tablist" aria-label="Phân mục hồ sơ khách hàng">
                    <button class="av2-tabs-trigger is-active" type="button" data-profile-tab="overview">Tổng quan (Overview)</button>
                    <button class="av2-tabs-trigger" type="button" data-profile-tab="orders">Lịch sử đơn hàng</button>
                    <button class="av2-tabs-trigger" type="button" data-profile-tab="activity">Nhật ký hoạt động</button>
                    <button class="av2-tabs-trigger" type="button" data-profile-tab="vouchers">Ưu đãi &amp; Voucher</button>
                </div>
            </div>

            <!-- 2-Column Detail Grid (340px 1fr on desktop, 1fr on <1024px) -->
            <div class="av2-detail-grid">
                <!-- Left Column: Identity, Security Completion & Segments -->
                <div style="display:flex; flex-direction:column; gap:16px; min-width:0;">
                    <!-- User Identity Card -->
                    <section class="av2-card">
                        <div class="av2-card-body" style="text-align:center; padding:24px 18px;">
                            <div id="userAvatarLg" style="width:76px; height:76px; border-radius:50%; background:var(--av2-surface-subtle); border:1.5px solid var(--av2-hairline-strong); display:flex; align-items:center; justify-content:center; margin:0 auto 14px; font-size:1.5rem; font-weight:700; font-family:var(--av2-font-heading); color:var(--av2-ink-950);">
                                --
                            </div>
                            <h2 style="margin:0; font-family:var(--av2-font-heading); font-size:1.125rem; font-weight:600; color:var(--av2-ink-950); overflow-wrap:anywhere;" id="profileUsername">Đang tải...</h2>
                            <div style="display:flex; align-items:center; justify-content:center; gap:6px; margin:4px 0 16px; flex-wrap:wrap;">
                                <span style="font-size:0.78rem; color:var(--av2-ink-500);" id="profileRoleText">Thành viên Nike Direct</span>
                                <span class="av2-badge av2-badge-obsidian" style="font-size:0.65rem; padding:1px 6px;">PRO</span>
                            </div>

                            <!-- 3 Stat Metrics Strip -->
                            <div style="display:grid; grid-template-columns:repeat(3, minmax(0, 1fr)); gap:6px; padding:10px 8px; background:var(--av2-surface-subtle); border-radius:var(--av2-radius-control); margin-bottom:18px; border:1px solid var(--av2-hairline);">
                                <div style="min-width:0;">
                                    <div style="font-size:0.95rem; font-weight:700; font-family:var(--av2-font-mono); color:var(--av2-ink-950);" id="statOrderCount">0</div>
                                    <div style="font-size:0.68rem; color:var(--av2-ink-500);">Đơn hàng</div>
                                </div>
                                <div style="min-width:0;">
                                    <div style="font-size:0.95rem; font-weight:700; font-family:var(--av2-font-mono); color:var(--av2-status-success); overflow-wrap:anywhere;" id="statTotalSpent">0₫</div>
                                    <div style="font-size:0.68rem; color:var(--av2-ink-500);">Chi tiêu LTV</div>
                                </div>
                                <div style="min-width:0;">
                                    <div style="font-size:0.95rem; font-weight:700; font-family:var(--av2-font-mono); color:var(--av2-ink-950);">6</div>
                                    <div style="font-size:0.68rem; color:var(--av2-ink-500);">Ưu đãi nhận</div>
                                </div>
                            </div>

                            <!-- Contact info with crisp 14x14 copy SVG icons -->
                            <div style="display:flex; flex-direction:column; gap:10px; text-align:left; border-top:1px solid var(--av2-hairline); padding-top:14px;">
                                <div style="display:flex; align-items:center; justify-content:space-between; gap:8px; font-size:0.8125rem;">
                                    <div style="display:flex; align-items:center; gap:8px; color:var(--av2-ink-700); min-width:0;">
                                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" style="flex-shrink:0;" aria-hidden="true">
                                            <rect width="20" height="16" x="2" y="4" rx="2"/><path d="m22 7-8.97 5.7a1.94 1.94 0 0 1-2.06 0L2 7"/>
                                        </svg>
                                        <span id="profileEmail" style="overflow-wrap:anywhere;">--</span>
                                    </div>
                                    <button class="av2-copy-btn" id="copyEmailBtn" type="button" title="Sao chép Email" aria-label="Sao chép Email" style="flex-shrink:0;">
                                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                            <rect width="14" height="14" x="8" y="8" rx="2" ry="2"/><path d="M4 16c-1.1 0-2-.9-2-2V4c0-1.1.9-2 2-2h10c1.1 0 2 .9 2 2"/>
                                        </svg>
                                    </button>
                                </div>

                                <div style="display:flex; align-items:center; justify-content:space-between; gap:8px; font-size:0.8125rem;">
                                    <div style="display:flex; align-items:center; gap:8px; color:var(--av2-ink-700); min-width:0;">
                                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" style="flex-shrink:0;" aria-hidden="true">
                                            <path d="M22 16.92v3a2 2 0 0 1-2.18 2 19.79 19.79 0 0 1-8.63-3.07 19.5 19.5 0 0 1-6-6 19.79 19.79 0 0 1-3.07-8.67A2 2 0 0 1 4.11 2h3a2 2 0 0 1 2 1.72 12.84 12.84 0 0 0 .7 2.81 2 2 0 0 1-.45 2.11L8.09 9.91a16 16 0 0 0 6 6l1.27-1.27a2 2 0 0 1 2.11-.45 12.84 12.84 0 0 0 2.81.7A2 2 0 0 1 22 16.92z"/>
                                        </svg>
                                        <span id="profilePhone">+84 988 123 456</span>
                                    </div>
                                    <button class="av2-copy-btn" id="copyPhoneBtn" type="button" title="Sao chép SĐT" aria-label="Sao chép SĐT" style="flex-shrink:0;">
                                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                            <rect width="14" height="14" x="8" y="8" rx="2" ry="2"/><path d="M4 16c-1.1 0-2-.9-2-2V4c0-1.1.9-2 2-2h10c1.1 0 2 .9 2 2"/>
                                        </svg>
                                    </button>
                                </div>

                                <div style="display:flex; align-items:center; gap:8px; font-size:0.8125rem; color:var(--av2-ink-700);">
                                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" style="flex-shrink:0;" aria-hidden="true">
                                        <path d="M20 10c0 6-8 12-8 12s-8-6-8-12a8 8 0 0 1 16 0Z"/><circle cx="12" cy="10" r="3"/>
                                    </svg>
                                    <span>Hà Nội, Việt Nam</span>
                                </div>

                                <div style="display:flex; align-items:center; gap:8px; font-size:0.8125rem; color:var(--av2-ink-700);">
                                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" style="flex-shrink:0;" aria-hidden="true">
                                        <circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/>
                                    </svg>
                                    <span id="profileCreatedAt">Gia nhập: --</span>
                                </div>
                            </div>
                        </div>
                    </section>

                    <!-- Profile Security Completion Card -->
                    <section class="av2-card">
                        <div class="av2-card-body">
                            <div style="display:flex; align-items:center; justify-content:space-between; margin-bottom:4px;">
                                <h2 class="av2-card-title">Độ hoàn thiện hồ sơ</h2>
                                <span style="font-size:0.8125rem; font-weight:700; font-family:var(--av2-font-mono); color:var(--av2-status-success);">67%</span>
                            </div>
                            <p class="av2-card-desc" style="margin-bottom:12px;">Đã hoàn thành 4 trên 6 hạng mục bảo mật tài khoản.</p>

                            <div style="height:6px; background:var(--av2-surface-subtle); border-radius:9999px; overflow:hidden; margin-bottom:14px;">
                                <div style="width:67%; height:100%; background:var(--av2-status-success-dot); border-radius:9999px;"></div>
                            </div>

                            <div style="display:flex; flex-direction:column; gap:9px; font-size:0.78rem;">
                                <div style="display:flex; align-items:center; gap:8px; color:var(--av2-ink-900);">
                                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="var(--av2-status-success)" stroke-width="2.25" stroke-linecap="round" stroke-linejoin="round" style="flex-shrink:0;" aria-hidden="true"><path d="M20 6 9 17l-5-5"/></svg>
                                    <span>Tạo tài khoản &amp; xác minh Email</span>
                                </div>
                                <div style="display:flex; align-items:center; gap:8px; color:var(--av2-ink-900);">
                                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="var(--av2-status-success)" stroke-width="2.25" stroke-linecap="round" stroke-linejoin="round" style="flex-shrink:0;" aria-hidden="true"><path d="M20 6 9 17l-5-5"/></svg>
                                    <span>Cập nhật họ tên khách hàng</span>
                                </div>
                                <div style="display:flex; align-items:center; gap:8px; color:var(--av2-ink-900);">
                                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="var(--av2-status-success)" stroke-width="2.25" stroke-linecap="round" stroke-linejoin="round" style="flex-shrink:0;" aria-hidden="true"><path d="M20 6 9 17l-5-5"/></svg>
                                    <span>Lưu địa chỉ nhận hàng mặc định</span>
                                </div>
                                <div style="display:flex; align-items:center; gap:8px; color:var(--av2-ink-900);">
                                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="var(--av2-status-success)" stroke-width="2.25" stroke-linecap="round" stroke-linejoin="round" style="flex-shrink:0;" aria-hidden="true"><path d="M20 6 9 17l-5-5"/></svg>
                                    <span>Hoàn tất đơn hàng đầu tiên</span>
                                </div>
                                <div style="display:flex; align-items:center; gap:8px; color:var(--av2-ink-500);">
                                    <span style="width:13px; height:13px; border-radius:50%; border:1.5px solid var(--av2-hairline-strong); display:inline-block; flex-shrink:0;"></span>
                                    <span>Xác thực số điện thoại OTP</span>
                                </div>
                                <div style="display:flex; align-items:center; gap:8px; color:var(--av2-ink-500);">
                                    <span style="width:13px; height:13px; border-radius:50%; border:1.5px solid var(--av2-hairline-strong); display:inline-block; flex-shrink:0;"></span>
                                    <span>Bật xác thực hai yếu tố (2FA)</span>
                                </div>
                            </div>
                        </div>
                    </section>

                    <!-- Preferred Categories & Member Vouchers -->
                    <section class="av2-card" id="profileVouchersSection">
                        <div class="av2-card-body">
                            <h2 class="av2-card-title" style="margin-bottom:10px;">Sở thích &amp; Phân khúc ưu đãi</h2>
                            <div style="display:flex; flex-wrap:wrap; gap:6px;">
                                <span class="av2-badge av2-badge-neutral">Running</span>
                                <span class="av2-badge av2-badge-neutral">Air Jordan</span>
                                <span class="av2-badge av2-badge-neutral">Lifestyle</span>
                                <span class="av2-badge av2-badge-neutral">Basketball</span>
                                <span class="av2-badge av2-badge-neutral">Nike Pegasus</span>
                                <span class="av2-badge av2-badge-obsidian">Nike Member Pass</span>
                            </div>
                        </div>
                    </section>
                </div>

                <!-- Right Column: Activity Timeline & Order Transaction History -->
                <div style="display:flex; flex-direction:column; gap:16px; min-width:0;">
                    <!-- Latest Activity Timeline -->
                    <section class="av2-card" id="profileActivitySection">
                        <div class="av2-card-body">
                            <div class="av2-card-header">
                                <div>
                                    <h2 class="av2-card-title">Dòng hoạt động gần nhất</h2>
                                    <p class="av2-card-desc">Lịch sử tương tác và các mốc sự kiện trong 3 tháng qua.</p>
                                </div>
                                <span class="av2-badge av2-badge-neutral">4 sự kiện</span>
                            </div>

                            <div class="av2-timeline">
                                <div class="av2-timeline-item">
                                    <div class="av2-timeline-point"></div>
                                    <div class="av2-timeline-content">
                                        <div style="display:flex; justify-content:space-between; align-items:center; gap:8px; flex-wrap:wrap;">
                                            <div style="font-weight:600; font-size:0.8125rem; color:var(--av2-ink-950);">Đặt đơn hàng thành công #84232</div>
                                            <span style="font-size:0.72rem; color:var(--av2-ink-500);">Hôm nay</span>
                                        </div>
                                        <div style="font-size:0.78rem; color:var(--av2-ink-600); margin-top:3px;">
                                            Đã hoàn tất thanh toán VNPay cho đơn hàng gồm 2 sản phẩm (Nike Air Max Plus).
                                        </div>
                                    </div>
                                </div>

                                <div class="av2-timeline-item">
                                    <div class="av2-timeline-point"></div>
                                    <div class="av2-timeline-content">
                                        <div style="display:flex; justify-content:space-between; align-items:center; gap:8px; flex-wrap:wrap;">
                                            <div style="font-weight:600; font-size:0.8125rem; color:var(--av2-ink-950);">Áp dụng mã ưu đãi NIKE20</div>
                                            <span style="font-size:0.72rem; color:var(--av2-ink-500);">5 ngày trước</span>
                                        </div>
                                        <div style="font-size:0.78rem; color:var(--av2-ink-600); margin-top:3px;">
                                            Đã áp dụng giảm giá 20% cho đơn hàng thời trang mùa hè.
                                        </div>
                                    </div>
                                </div>

                                <div class="av2-timeline-item">
                                    <div class="av2-timeline-point"></div>
                                    <div class="av2-timeline-content">
                                        <div style="display:flex; justify-content:space-between; align-items:center; gap:8px; flex-wrap:wrap;">
                                            <div style="font-weight:600; font-size:0.8125rem; color:var(--av2-ink-950);">Cập nhật địa chỉ nhận hàng</div>
                                            <span style="font-size:0.72rem; color:var(--av2-ink-500);">2 tuần trước</span>
                                        </div>
                                        <div style="font-size:0.78rem; color:var(--av2-ink-600); margin-top:3px;">
                                            Thay đổi địa chỉ giao hàng mặc định tại Hà Nội.
                                        </div>
                                    </div>
                                </div>

                                <div class="av2-timeline-item">
                                    <div class="av2-timeline-point"></div>
                                    <div class="av2-timeline-content">
                                        <div style="display:flex; justify-content:space-between; align-items:center; gap:8px; flex-wrap:wrap;">
                                            <div style="font-weight:600; font-size:0.8125rem; color:var(--av2-ink-950);">Gia nhập Nike Membership</div>
                                            <span style="font-size:0.72rem; color:var(--av2-ink-500);" id="timelineJoinedDate">3 tháng trước</span>
                                        </div>
                                        <div style="font-size:0.78rem; color:var(--av2-ink-600); margin-top:3px;">
                                            Tạo tài khoản và kích hoạt quyền lợi thành viên Nike Direct.
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </section>

                    <!-- Transaction History Table -->
                    <section class="av2-card" id="profileOrdersSection">
                        <div class="av2-card-body">
                            <div class="av2-card-header">
                                <div>
                                    <h2 class="av2-card-title">Lịch sử giao dịch &amp; Đơn hàng</h2>
                                    <p class="av2-card-desc">Các khoản thanh toán và trạng thái xử lý gần nhất.</p>
                                </div>
                                <a class="av2-btn av2-btn-outline av2-btn-sm" href="${env}/admin/order/list">
                                    <span>Tất cả đơn hàng</span>
                                    <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M7 17 17 7"/><path d="M7 7h10v10"/></svg>
                                </a>
                            </div>

                            <div class="av2-table-wrap">
                                <table class="av2-table">
                                    <thead>
                                    <tr>
                                        <th>Mã đơn hàng</th>
                                        <th>Trạng thái</th>
                                        <th style="text-align:right;">Số tiền</th>
                                        <th style="text-align:right;">Thao tác</th>
                                    </tr>
                                    </thead>
                                    <tbody id="userOrdersTableBody">
                                    <tr>
                                        <td colspan="4" style="text-align:center; padding:24px 12px; color:var(--av2-ink-500);">
                                            Đang tải dữ liệu giao dịch...
                                        </td>
                                    </tr>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </section>
                </div>
            </div>
        </div>
    </main>
</div>

<jsp:include page="/WEB-INF/views/administrator/layout/js.jsp" />
<script src="${env}/js/admin/pages/user-profile.js"></script>
</body>
</html>
