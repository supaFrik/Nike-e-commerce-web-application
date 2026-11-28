<%@ include file="/WEB-INF/views/common/variables.jsp" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Nike Customer 360 — Hồ sơ Thành viên #${userId}</title>
    <jsp:include page="/WEB-INF/views/administrator/layout/css.jsp" />
</head>
<body data-admin-v2 data-page="user-profile" data-user-id="${userId}">
<div class="av2-shell">
    <jsp:include page="/WEB-INF/views/administrator/layout/sidebar.jsp">
        <jsp:param name="activeNav" value="users" />
    </jsp:include>

    <main class="av2-main">
        <!-- Top Global Header -->
        <jsp:include page="/WEB-INF/views/administrator/layout/header.jsp" />

        <!-- Topbar -->
        <header class="av2-topbar">
            <div class="av2-topbar-inner">
                <div>
                    <div style="display:flex; align-items:center; gap:8px; margin-bottom:4px;">
                        <a class="av2-btn av2-btn-ghost" href="${env}/admin/users" style="padding:2px 8px; font-size:0.78rem;">
                            ← Quay lại danh sách
                        </a>
                        <div class="av2-eyebrow" style="margin-bottom:0;">
                            <span class="av2-eyebrow-dot"></span>
                            <span>CUSTOMER 360 / PROFILE INTELLIGENCE</span>
                        </div>
                    </div>
                    <div style="display:flex; align-items:center; gap:12px; margin-top:4px;">
                        <h1 class="av2-page-title" id="pageUserTitle">Hồ sơ Thành viên #${userId}</h1>
                        <span class="av2-badge av2-badge-obsidian" id="userRoleBadge">CUSTOMER</span>
                    </div>
                    <p class="av2-page-subtitle">Hồ sơ khách hàng đa chiều, lịch sử giao dịch và hành vi tiêu dùng.</p>
                </div>
                <div style="display:flex; gap:10px; align-items:center;">
                    <button class="av2-btn av2-btn-outline" id="toggleLockBtn" type="button">
                        <span id="lockBtnText">Khóa tài khoản</span>
                    </button>
                    <button class="av2-btn av2-btn-primary" id="changeRoleBtn" type="button">
                        <span>Đổi phân quyền</span>
                    </button>
                </div>
            </div>
        </header>

        <div class="av2-content-wrap">
            <!-- Navigation Sub-Tabs matching Shadcn Profile -->
            <div class="av2-chip-row" style="margin-bottom:20px;">
                <button class="av2-chip is-active" type="button">Tổng quan (Overview)</button>
                <button class="av2-chip" type="button">Lịch sử đơn hàng</button>
                <button class="av2-chip" type="button">Nhật ký hoạt động</button>
                <button class="av2-chip" type="button">Ưu đãi & Voucher</button>
            </div>

            <!-- 2-Column Grid (35% Left, 65% Right) -->
            <div class="av2-detail-grid">
                <!-- Left Column -->
                <div style="display:flex; flex-direction:column; gap:20px;">
                    <!-- User Identity Card -->
                    <section class="av2-bezel">
                        <div class="av2-bezel-core" style="text-align:center; padding:28px 20px;">
                            <div class="av2-avatar-lg" id="userAvatarLg" style="width:84px; height:84px; border-radius:50%; background:var(--av2-surface-sunken); border:2px solid var(--av2-hairline); display:flex; align-items:center; justify-content:center; margin:0 auto 16px; font-size:1.8rem; font-weight:800; font-family:var(--av2-font-heading); color:var(--av2-ink-950);">
                                --
                            </div>
                            <h2 style="margin:0; font-family:var(--av2-font-heading); font-size:1.25rem; font-weight:700; color:var(--av2-ink-950);" id="profileUsername">Đang tải...</h2>
                            <div style="display:flex; align-items:center; justify-content:center; gap:6px; margin:6px 0 16px;">
                                <span style="font-size:0.82rem; color:var(--av2-ink-500);" id="profileRoleText">Thành viên Nike Direct</span>
                                <span class="av2-badge av2-badge-obsidian" style="font-size:0.65rem; padding:1px 6px;">PRO</span>
                            </div>

                            <!-- 3 Stat Metrics Strip -->
                            <div style="display:grid; grid-template-columns:repeat(3, 1fr); gap:8px; padding:12px; background:var(--av2-surface-sunken); border-radius:var(--av2-radius-md); margin-bottom:20px; border:1px solid var(--av2-hairline);">
                                <div>
                                    <div style="font-size:1.15rem; font-weight:800; font-family:var(--av2-font-mono);" id="statOrderCount">0</div>
                                    <div style="font-size:0.7rem; color:var(--av2-ink-500); text-transform:uppercase;">Đơn hàng</div>
                                </div>
                                <div>
                                    <div style="font-size:1.15rem; font-weight:800; font-family:var(--av2-font-mono); color:var(--av2-accent-volt-dark);" id="statTotalSpent">0₫</div>
                                    <div style="font-size:0.7rem; color:var(--av2-ink-500); text-transform:uppercase;">Chi tiêu LTV</div>
                                </div>
                                <div>
                                    <div style="font-size:1.15rem; font-weight:800; font-family:var(--av2-font-mono);">6</div>
                                    <div style="font-size:0.7rem; color:var(--av2-ink-500); text-transform:uppercase;">Ưu đãi nhận</div>
                                </div>
                            </div>

                            <!-- Contact info with copy action -->
                            <div style="display:flex; flex-direction:column; gap:10px; text-align:left; border-top:1px solid var(--av2-hairline); padding-top:16px;">
                                <div style="display:flex; align-items:center; justify-content:space-between; font-size:0.82rem;">
                                    <div style="display:flex; align-items:center; gap:8px; color:var(--av2-ink-600);">
                                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M4 4h16c1.1 0 2 .9 2 2v12c0 1.1-.9 2-2 2H4c-1.1 0-2-.9-2-2V6c0-1.1.9-2 2-2z"/><polyline points="22,6 12,13 2,6"/></svg>
                                        <span id="profileEmail" style="word-break:break-all;">--</span>
                                    </div>
                                    <button class="av2-copy-btn" id="copyEmailBtn" type="button" title="Sao chép Email">⧉</button>
                                </div>

                                <div style="display:flex; align-items:center; justify-content:space-between; font-size:0.82rem;">
                                    <div style="display:flex; align-items:center; gap:8px; color:var(--av2-ink-600);">
                                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M22 16.92v3a2 2 0 0 1-2.18 2 19.79 19.79 0 0 1-8.63-3.07 19.5 19.5 0 0 1-6-6 19.79 19.79 0 0 1-3.07-8.67A2 2 0 0 1 4.11 2h3a2 2 0 0 1 2 1.72 12.84 12.84 0 0 0 .7 2.81 2 2 0 0 1-.45 2.11L8.09 9.91a16 16 0 0 0 6 6l1.27-1.27a2 2 0 0 1 2.11-.45 12.84 12.84 0 0 0 2.81.7A2 2 0 0 1 22 16.92z"/></svg>
                                        <span id="profilePhone">+84 988 123 456</span>
                                    </div>
                                    <button class="av2-copy-btn" id="copyPhoneBtn" type="button" title="Sao chép SĐT">⧉</button>
                                </div>

                                <div style="display:flex; align-items:center; gap:8px; font-size:0.82rem; color:var(--av2-ink-600);">
                                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20 10c0 6-8 12-8 12s-8-6-8-12a8 8 0 0 1 16 0Z"/><circle cx="12" cy="10" r="3"/></svg>
                                    <span>Hà Nội, Việt Nam</span>
                                </div>

                                <div style="display:flex; align-items:center; gap:8px; font-size:0.82rem; color:var(--av2-ink-600);">
                                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg>
                                    <span id="profileCreatedAt">Gia nhập: --</span>
                                </div>
                            </div>
                        </div>
                    </section>

                    <!-- Complete your profile Progress Card -->
                    <section class="av2-bezel">
                        <div class="av2-bezel-core" style="padding:20px;">
                            <div style="display:flex; align-items:center; justify-content:space-between; margin-bottom:8px;">
                                <h3 style="margin:0; font-size:0.95rem; font-weight:700;">Độ hoàn thiện hồ sơ</h3>
                                <span style="font-size:0.85rem; font-weight:800; font-family:var(--av2-font-mono); color:var(--av2-accent-volt-dark);">67%</span>
                            </div>
                            <div style="font-size:0.75rem; color:var(--av2-ink-500); margin-bottom:12px;">Đã hoàn thành 4 trên 6 hạng mục bảo mật</div>
                            
                            <div style="height:6px; background:var(--av2-surface-sunken); border-radius:3px; overflow:hidden; margin-bottom:16px;">
                                <div style="width:67%; height:100%; background:var(--av2-accent-volt-dark); border-radius:3px;"></div>
                            </div>

                            <div style="display:flex; flex-direction:column; gap:10px; font-size:0.8rem;">
                                <div style="display:flex; align-items:center; gap:8px; color:var(--av2-ink-950);">
                                    <span style="color:var(--av2-status-success); font-weight:bold;">✓</span>
                                    <span>Tạo tài khoản & xác minh Email</span>
                                </div>
                                <div style="display:flex; align-items:center; gap:8px; color:var(--av2-ink-950);">
                                    <span style="color:var(--av2-status-success); font-weight:bold;">✓</span>
                                    <span>Cập nhật họ tên khách hàng</span>
                                </div>
                                <div style="display:flex; align-items:center; gap:8px; color:var(--av2-ink-950);">
                                    <span style="color:var(--av2-status-success); font-weight:bold;">✓</span>
                                    <span>Lưu địa chỉ nhận hàng mặc định</span>
                                </div>
                                <div style="display:flex; align-items:center; gap:8px; color:var(--av2-ink-950);">
                                    <span style="color:var(--av2-status-success); font-weight:bold;">✓</span>
                                    <span>Hoàn tất đơn hàng đầu tiên</span>
                                </div>
                                <div style="display:flex; align-items:center; gap:8px; color:var(--av2-ink-400);">
                                    <span style="width:14px; height:14px; border-radius:50%; border:1px solid var(--av2-hairline); display:inline-block;"></span>
                                    <span>Xác thực số điện thoại OTP</span>
                                </div>
                                <div style="display:flex; align-items:center; gap:8px; color:var(--av2-ink-400);">
                                    <span style="width:14px; height:14px; border-radius:50%; border:1px solid var(--av2-hairline); display:inline-block;"></span>
                                    <span>Bật xác thực hai yếu tố (2FA)</span>
                                </div>
                            </div>
                        </div>
                    </section>

                    <!-- Preferred Categories / Interests -->
                    <section class="av2-bezel">
                        <div class="av2-bezel-core" style="padding:20px;">
                            <h3 style="margin:0 0 12px; font-size:0.95rem; font-weight:700;">Sở thích & Phân khúc</h3>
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

                <!-- Right Column -->
                <div style="display:flex; flex-direction:column; gap:20px;">
                    <!-- Latest Activity Timeline -->
                    <section class="av2-bezel">
                        <div class="av2-bezel-core" style="padding:20px;">
                            <div style="display:flex; align-items:center; justify-content:space-between; margin-bottom:16px;">
                                <div>
                                    <h3 style="margin:0; font-size:1.05rem; font-weight:700;">Dòng hoạt động gần nhất</h3>
                                    <p style="margin:2px 0 0; font-size:0.78rem; color:var(--av2-ink-500);">Lịch sử tương tác và các mốc sự kiện trong 3 tháng qua.</p>
                                </div>
                                <span class="av2-badge av2-badge-neutral">4 sự kiện</span>
                            </div>

                            <div class="av2-timeline">
                                <div class="av2-timeline-item">
                                    <div class="av2-timeline-point"></div>
                                    <div class="av2-timeline-content">
                                        <div style="display:flex; justify-content:space-between; align-items:center;">
                                            <div style="font-weight:700; font-size:0.85rem; color:var(--av2-ink-950);">Đặt đơn hàng thành công #84232</div>
                                            <span style="font-size:0.72rem; color:var(--av2-ink-500);">Hôm nay</span>
                                        </div>
                                        <div style="font-size:0.78rem; color:var(--av2-ink-600); margin-top:4px;">
                                            Đã hoàn tất thanh toán VNPay cho đơn hàng gồm 2 sản phẩm (Nike Air Max Plus).
                                        </div>
                                    </div>
                                </div>

                                <div class="av2-timeline-item">
                                    <div class="av2-timeline-point"></div>
                                    <div class="av2-timeline-content">
                                        <div style="display:flex; justify-content:space-between; align-items:center;">
                                            <div style="font-weight:700; font-size:0.85rem; color:var(--av2-ink-950);">Áp dụng mã ưu đãi NIKE20</div>
                                            <span style="font-size:0.72rem; color:var(--av2-ink-500);">5 ngày trước</span>
                                        </div>
                                        <div style="font-size:0.78rem; color:var(--av2-ink-600); margin-top:4px;">
                                            Đã áp dụng giảm giá 20% cho đơn hàng thời trang mùa hè.
                                        </div>
                                    </div>
                                </div>

                                <div class="av2-timeline-item">
                                    <div class="av2-timeline-point"></div>
                                    <div class="av2-timeline-content">
                                        <div style="display:flex; justify-content:space-between; align-items:center;">
                                            <div style="font-weight:700; font-size:0.85rem; color:var(--av2-ink-950);">Cập nhật địa chỉ nhận hàng</div>
                                            <span style="font-size:0.72rem; color:var(--av2-ink-500);">2 tuần trước</span>
                                        </div>
                                        <div style="font-size:0.78rem; color:var(--av2-ink-600); margin-top:4px;">
                                            Thay đổi địa chỉ giao hàng mặc định tại Hà Nội.
                                        </div>
                                    </div>
                                </div>

                                <div class="av2-timeline-item">
                                    <div class="av2-timeline-point"></div>
                                    <div class="av2-timeline-content">
                                        <div style="display:flex; justify-content:space-between; align-items:center;">
                                            <div style="font-weight:700; font-size:0.85rem; color:var(--av2-ink-950);">Gia nhập Nike Membership</div>
                                            <span style="font-size:0.72rem; color:var(--av2-ink-500);" id="timelineJoinedDate">3 tháng trước</span>
                                        </div>
                                        <div style="font-size:0.78rem; color:var(--av2-ink-600); margin-top:4px;">
                                            Tạo tài khoản và kích hoạt quyền lợi thành viên Nike Direct.
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </section>

                    <!-- Transaction History Table -->
                    <section class="av2-bezel">
                        <div class="av2-bezel-core" style="padding:20px;">
                            <div style="display:flex; align-items:center; justify-content:space-between; margin-bottom:16px;">
                                <div>
                                    <h3 style="margin:0; font-size:1.05rem; font-weight:700;">Lịch sử giao dịch & Đơn hàng</h3>
                                    <p style="margin:2px 0 0; font-size:0.78rem; color:var(--av2-ink-500);">Các khoản thanh toán và trạng thái xử lý gần nhất.</p>
                                </div>
                                <a class="av2-btn av2-btn-outline" href="${env}/admin/order/list" style="font-size:0.78rem; padding:4px 10px;">
                                    Tất cả đơn hàng ↗
                                </a>
                            </div>

                            <div class="av2-table-wrap" style="box-shadow:none; border:none; padding:0;">
                                <table class="av2-table">
                                    <thead>
                                    <tr>
                                        <th>MÃ ĐƠN HÀNG</th>
                                        <th>TRẠNG THÁI</th>
                                        <th style="text-align:right;">SỐ TIỀN</th>
                                        <th style="text-align:right;">THAO TÁC</th>
                                    </tr>
                                    </thead>
                                    <tbody id="userOrdersTableBody">
                                    <tr>
                                        <td colspan="4" style="text-align:center; padding:24px 0; color:var(--av2-ink-500);">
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
