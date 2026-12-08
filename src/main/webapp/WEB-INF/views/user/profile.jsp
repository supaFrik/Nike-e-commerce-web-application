<%@ include file="/WEB-INF/views/common/variables.jsp" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="cfmt" uri="/WEB-INF/tlds/currency.tld" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Hồ sơ thành viên | Nike</title>
    <meta name="description" content="Hồ sơ thành viên Nike - Quản lý sở thích, đơn hàng, hộp thư, danh sách yêu thích và cài đặt tài khoản">
    <c:if test="${not empty _csrf}">
        <meta name="_csrf" content="${_csrf.token}">
        <meta name="_csrf_header" content="${_csrf.headerName}">
    </c:if>

    <jsp:include page="/WEB-INF/views/user/layout/css.jsp" />
    <link rel="stylesheet" href="${env}/css/customer/profile/profile.css">
</head>

<body class="nike-profile-page" data-user-id="${profile.id}" data-active-tab="${activeTab}" data-env="${env}">
    <header role="banner" aria-label="Site header">
        <jsp:include page="/WEB-INF/views/user/layout/header.jsp" />
    </header>

    <main class="nike-profile-main" role="main" aria-label="Hồ sơ thành viên Nike">
        <!-- Nike Official Member Sub-Navigation Bar -->
        <div class="profile-subnav-wrap">
            <nav class="profile-subnav" role="navigation" aria-label="Điều hướng thành viên Nike">
                <a href="${env}/profile?tab=profile"
                   class="profile-subnav__link ${activeTab == 'profile' ? 'is-active' : ''}"
                   data-profile-tab="profile"
                   aria-current="${activeTab == 'profile' ? 'page' : 'false'}">Hồ sơ</a>
                <a href="${env}/profile?tab=inbox"
                   class="profile-subnav__link ${activeTab == 'inbox' ? 'is-active' : ''}"
                   data-profile-tab="inbox"
                   aria-current="${activeTab == 'inbox' ? 'page' : 'false'}">
                    Hộp thư
                    <span class="profile-subnav__badge" id="inboxCountBadge">${inboxMessages.size()}</span>
                </a>
                <a href="${env}/profile?tab=orders"
                   class="profile-subnav__link ${activeTab == 'orders' ? 'is-active' : ''}"
                   data-profile-tab="orders"
                   aria-current="${activeTab == 'orders' ? 'page' : 'false'}">
                    Đơn hàng
                    <c:if test="${orderCount > 0}">
                        <span class="profile-subnav__badge">${orderCount}</span>
                    </c:if>
                </a>
                <a href="${env}/favourites" class="profile-subnav__link">Yêu thích</a>
                <a href="${env}/profile?tab=settings"
                   class="profile-subnav__link ${activeTab == 'settings' ? 'is-active' : ''}"
                   data-profile-tab="settings"
                   aria-current="${activeTab == 'settings' ? 'page' : 'false'}">Cài đặt</a>
            </nav>
        </div>

        <div class="nike-profile-container">
            <!-- Member Identity Header -->
            <section class="member-hero" aria-label="Thông tin hội viên">
                <div class="member-hero__identity">
                    <div class="member-hero__avatar" aria-hidden="true">
                        <span id="memberAvatarInitials"><c:out value="${profile.initials}" /></span>
                    </div>
                    <div class="member-hero__copy">
                        <h1 class="member-hero__name" id="memberDisplayName"><c:out value="${profile.name}" /></h1>
                        <p class="member-hero__since">Thành viên Nike từ <c:out value="${profile.memberSince}" /></p>
                    </div>
                </div>
                <div class="member-hero__actions">
                    <a href="${env}/profile?tab=settings" class="nike-pill-btn nike-pill-btn--outline" data-profile-tab="settings">Chỉnh sửa hồ sơ</a>
                </div>
            </section>

            <!-- =========================================================
                 TAB 1: HỒ SƠ (PROFILE OVERVIEW)
                 ========================================================= -->
            <div class="profile-panel ${activeTab == 'profile' ? 'is-active' : ''}" id="panel-profile" data-tab-panel="profile">
                <!-- Interests Section -->
                <section class="profile-section" aria-labelledby="interests-heading">
                    <div class="profile-section__header">
                        <h2 id="interests-heading" class="profile-section__title">Sở thích</h2>
                        <button type="button" class="profile-text-btn" id="openInterestsModalBtn">Chỉnh sửa</button>
                    </div>

                    <div class="interests-tabs" role="tablist" aria-label="Danh mục sở thích">
                        <button type="button" class="interests-tab is-active" role="tab" aria-selected="true" data-interest-cat="all">Tất cả</button>
                        <button type="button" class="interests-tab" role="tab" aria-selected="false" data-interest-cat="sports">Thể thao</button>
                        <button type="button" class="interests-tab" role="tab" aria-selected="false" data-interest-cat="products">Sản phẩm</button>
                        <button type="button" class="interests-tab" role="tab" aria-selected="false" data-interest-cat="teams">Đội tuyển</button>
                        <button type="button" class="interests-tab" role="tab" aria-selected="false" data-interest-cat="athletes">Vận động viên</button>
                        <button type="button" class="interests-tab" role="tab" aria-selected="false" data-interest-cat="cities">Thành phố</button>
                    </div>

                    <p class="interests-desc">
                        Thêm sở thích của bạn để mua sắm các bộ sưu tập được chọn lọc theo phong cách và môn thể thao bạn yêu thích.
                    </p>

                    <div class="interests-grid" id="interestsGrid">
                        <!-- Rendered dynamically by profile.js -->
                    </div>
                </section>

                <!-- Favourites Preview Section -->
                <section class="profile-section" aria-labelledby="favourites-heading">
                    <div class="profile-section__header">
                        <h2 id="favourites-heading" class="profile-section__title">Yêu thích</h2>
                        <a href="${env}/favourites" class="profile-text-btn">Xem tất cả</a>
                    </div>
                    <div id="profileFavouritesContainer" class="profile-favourites-strip">
                        <!-- Synced with NikeWishlist / localStorage via profile.js -->
                    </div>
                </section>

                <!-- Member Benefits 4:5 Portrait Carousel (Nike.com Baseline) -->
                <section class="profile-section" aria-labelledby="benefits-heading">
                    <div class="profile-section__header">
                        <h2 id="benefits-heading" class="profile-section__title">Quyền lợi thành viên</h2>
                        <div class="carousel-controls">
                            <button type="button" class="carousel-circle-btn" id="benefitsPrevBtn" aria-label="Quyền lợi trước">
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><polyline points="15 18 9 12 15 6"></polyline></svg>
                            </button>
                            <button type="button" class="carousel-circle-btn" id="benefitsNextBtn" aria-label="Quyền lợi tiếp theo">
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><polyline points="9 18 15 12 9 6"></polyline></svg>
                            </button>
                        </div>
                    </div>

                    <div class="benefits-track" id="benefitsTrack">
                        <article class="benefit-card">
                            <img src="${env}/images/member/member-home-carousel-1.jpg" alt="Sản phẩm dành riêng cho thành viên" loading="lazy">
                            <div class="benefit-card__scrim" aria-hidden="true"></div>
                            <div class="benefit-card__content">
                                <span class="benefit-card__eyebrow">Sản phẩm thành viên</span>
                                <h3 class="benefit-card__title">Quyền truy cập sớm các phiên bản độc quyền</h3>
                                <a href="${env}/products/list" class="nike-pill-btn nike-pill-btn--light">Mua ngay</a>
                            </div>
                        </article>

                        <article class="benefit-card">
                            <img src="${env}/images/member/member-home-carousel-2.jpg" alt="Nike By You" loading="lazy">
                            <div class="benefit-card__scrim" aria-hidden="true"></div>
                            <div class="benefit-card__content">
                                <span class="benefit-card__eyebrow">Nike By You</span>
                                <h3 class="benefit-card__title">Cá nhân hóa đôi giày mang dấu ấn riêng</h3>
                                <a href="${env}/products/list" class="nike-pill-btn nike-pill-btn--light">Tùy chỉnh</a>
                            </div>
                        </article>

                        <article class="benefit-card">
                            <img src="${env}/images/member/member-home-carousel-3.jpg" alt="Ưu đãi thành viên" loading="lazy">
                            <div class="benefit-card__scrim" aria-hidden="true"></div>
                            <div class="benefit-card__content">
                                <span class="benefit-card__eyebrow">Ưu đãi thành viên</span>
                                <h3 class="benefit-card__title">Quà sinh nhật &amp; ưu đãi đặc biệt quanh năm</h3>
                                <a href="${env}/products/list" class="nike-pill-btn nike-pill-btn--light">Khám phá</a>
                            </div>
                        </article>

                        <article class="benefit-card">
                            <img src="${env}/images/member/member-home-carousel-4.jpg" alt="Thể thao &amp; Sức khỏe" loading="lazy">
                            <div class="benefit-card__scrim" aria-hidden="true"></div>
                            <div class="benefit-card__content">
                                <span class="benefit-card__eyebrow">Thể thao &amp; Sức khỏe</span>
                                <h3 class="benefit-card__title">Tập luyện mỗi ngày cùng huấn luyện viên Nike</h3>
                                <a href="${env}/products/list" class="nike-pill-btn nike-pill-btn--light">Bắt đầu</a>
                            </div>
                        </article>

                        <article class="benefit-card">
                            <img src="${env}/images/member/member-home-carousel-5.jpg" alt="Giao hàng miễn phí" loading="lazy">
                            <div class="benefit-card__scrim" aria-hidden="true"></div>
                            <div class="benefit-card__content">
                                <span class="benefit-card__eyebrow">Đặc quyền vận chuyển</span>
                                <h3 class="benefit-card__title">Giao hàng tiêu chuẩn miễn phí cho hội viên</h3>
                                <a href="${env}/products/list" class="nike-pill-btn nike-pill-btn--light">Tìm hiểu</a>
                            </div>
                        </article>
                    </div>
                </section>

                <!-- Nike Apps Section (3-col Desktop / 1-col Mobile) -->
                <section class="profile-section" aria-labelledby="apps-heading">
                    <div class="profile-section__header">
                        <h2 id="apps-heading" class="profile-section__title">Kết nối qua ứng dụng Nike</h2>
                    </div>

                    <div class="nike-apps-grid">
                        <article class="nike-app-card">
                            <div class="nike-app-card__badge nike-app-card__badge--light" aria-hidden="true">
                                <svg width="44" height="16" viewBox="0 0 69 25" fill="#111111"><path d="M21.4 24.4c-6.3 2.5-11.5 2.4-15.1-.5-4.4-3.5-5-10.2-1.4-16.4 1.6-2.7 4-5.5 6.4-7.5-1.9 3.4-3.1 7.6-1.4 10.6 1.5 2.6 5.1 3.3 9.7 2L69 0 21.4 24.4z"/></svg>
                            </div>
                            <h3 class="nike-app-card__title">Nike App</h3>
                            <p class="nike-app-card__desc">Mua sắm bộ sưu tập mới nhất, nhận gợi ý cá nhân hóa và quyền truy cập sớm dành riêng cho bạn.</p>
                            <a href="${env}/products/list" class="nike-underline-link">Khám phá</a>
                        </article>

                        <article class="nike-app-card">
                            <div class="nike-app-card__badge nike-app-card__badge--dark" aria-hidden="true">
                                <span class="nike-app-card__mark">NRC</span>
                            </div>
                            <h3 class="nike-app-card__title">Nike Run Club</h3>
                            <p class="nike-app-card__desc">Theo dõi cự ly, nhịp độ và chinh phục mục tiêu chạy bộ với các bài chạy có hướng dẫn.</p>
                            <a href="${env}/products/list" class="nike-underline-link">Khám phá</a>
                        </article>

                        <article class="nike-app-card">
                            <div class="nike-app-card__badge nike-app-card__badge--light" aria-hidden="true">
                                <span class="nike-app-card__mark nike-app-card__mark--dark">NTC</span>
                            </div>
                            <h3 class="nike-app-card__title">Nike Training Club</h3>
                            <p class="nike-app-card__desc">Hàng trăm bài tập thể lực, yoga và phục hồi từ các huấn luyện viên hàng đầu của Nike.</p>
                            <a href="${env}/products/list" class="nike-underline-link">Khám phá</a>
                        </article>
                    </div>
                </section>
            </div>

            <!-- =========================================================
                 TAB 2: HỘP THƯ (INBOX)
                 ========================================================= -->
            <div class="profile-panel ${activeTab == 'inbox' ? 'is-active' : ''}" id="panel-inbox" data-tab-panel="inbox">
                <section class="profile-section" aria-labelledby="inbox-heading">
                    <div class="profile-section__header">
                        <h2 id="inbox-heading" class="profile-section__title">Hộp thư</h2>
                        <div class="inbox-filters">
                            <button type="button" class="inbox-filter-pill is-active" data-inbox-filter="all">Tất cả</button>
                            <button type="button" class="inbox-filter-pill" data-inbox-filter="unread">Chưa đọc</button>
                        </div>
                    </div>

                    <div class="inbox-list" id="inboxList">
                        <c:forEach var="msg" items="${inboxMessages}">
                            <article class="inbox-card ${msg.unread ? 'is-unread' : ''}" data-msg-id="${msg.id}">
                                <div class="inbox-card__meta">
                                    <span class="inbox-card__category"><c:out value="${msg.category}" /></span>
                                    <span class="inbox-card__date"><c:out value="${msg.date}" /></span>
                                </div>
                                <h3 class="inbox-card__title"><c:out value="${msg.title}" /></h3>
                                <p class="inbox-card__body"><c:out value="${msg.body}" /></p>
                                <div class="inbox-card__actions">
                                    <a href="${env}${msg.ctaUrl}" class="nike-underline-link"><c:out value="${msg.ctaLabel}" /></a>
                                    <c:if test="${msg.unread}">
                                        <button type="button" class="inbox-read-btn" data-mark-read="${msg.id}">Đánh dấu đã đọc</button>
                                    </c:if>
                                </div>
                            </article>
                        </c:forEach>
                    </div>
                </section>
            </div>

            <!-- =========================================================
                 TAB 3: ĐƠN HÀNG (ORDERS — BACKED BY MYSQL)
                 ========================================================= -->
            <div class="profile-panel ${activeTab == 'orders' ? 'is-active' : ''}" id="panel-orders" data-tab-panel="orders">
                <section class="profile-section" aria-labelledby="orders-heading">
                    <div class="profile-section__header">
                        <h2 id="orders-heading" class="profile-section__title">Đơn hàng của bạn (${orderCount})</h2>
                    </div>

                    <c:choose>
                        <c:when test="${empty orders}">
                            <div class="profile-empty-state">
                                <h3 class="profile-empty-state__title">Bạn chưa có đơn hàng nào</h3>
                                <p class="profile-empty-state__desc">Khi bạn đặt mua sản phẩm, trạng thái giao hàng và lịch sử đơn hàng sẽ hiển thị tại đây.</p>
                                <a href="${env}/products/list" class="nike-pill-btn nike-pill-btn--dark">Khám phá sản phẩm</a>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="orders-list">
                                <c:forEach var="ord" items="${orders}">
                                    <article class="order-history-card">
                                        <div class="order-history-card__top">
                                            <div>
                                                <span class="order-history-card__code">#<c:out value="${ord.code}" /></span>
                                                <span class="order-history-card__date">Ngày đặt: <c:out value="${ord.date}" /></span>
                                            </div>
                                            <span class="order-status-pill order-status-pill--${ord.statusTone}">
                                                <c:out value="${ord.statusLabel}" />
                                            </span>
                                        </div>
                                        <div class="order-history-card__body">
                                            <div class="order-history-card__summary">
                                                <p class="order-history-card__item-name">
                                                    <c:out value="${ord.firstItemName}" />
                                                    <c:if test="${ord.extraItemsCount > 0}">
                                                        <span class="order-history-card__extra"> + ${ord.extraItemsCount} sản phẩm khác</span>
                                                    </c:if>
                                                </p>
                                                <p class="order-history-card__qty">Tổng số lượng: ${ord.itemCount} sản phẩm</p>
                                            </div>
                                            <div class="order-history-card__right">
                                                <span class="order-history-card__total">${cfmt:format(ord.total)}</span>
                                                <a href="${env}/api/orders/${ord.id}/receipt.pdf" download="nike-direct-order-${ord.id}.pdf" class="nike-pill-btn nike-pill-btn--outline" title="Tải biên nhận PDF">Tải PDF</a>
                                                <a href="${env}/orders/${ord.id}" class="nike-pill-btn nike-pill-btn--outline">Xem chi tiết</a>
                                            </div>
                                        </div>
                                    </article>
                                </c:forEach>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </section>
            </div>

            <!-- =========================================================
                 TAB 4: CÀI ĐẶT TÀI KHOẢN (SETTINGS — BACKED BY MYSQL)
                 ========================================================= -->
            <div class="profile-panel ${activeTab == 'settings' ? 'is-active' : ''}" id="panel-settings" data-tab-panel="settings">
                <section class="profile-section" aria-labelledby="settings-heading">
                    <div class="profile-section__header">
                        <h2 id="settings-heading" class="profile-section__title">Cài đặt tài khoản</h2>
                    </div>

                    <div class="settings-layout">
                        <aside class="settings-nav" aria-label="Mục cài đặt">
                            <button type="button" class="settings-nav__btn is-active" data-settings-pane="account">Thông tin tài khoản</button>
                            <button type="button" class="settings-nav__btn" data-settings-pane="address">Địa chỉ giao hàng</button>
                            <button type="button" class="settings-nav__btn" data-settings-pane="security">Bảo mật &amp; Mật khẩu</button>
                        </aside>

                        <div class="settings-content">
                            <!-- Account Details Form -->
                            <form class="settings-card is-active" id="profileDetailsForm" data-settings-panel="account" novalidate>
                                <h3 class="settings-card__title">Thông tin cá nhân</h3>
                                <p class="settings-card__desc">Cập nhật họ tên và ngày sinh để nhận ưu đãi sinh nhật từ Nike.</p>

                                <div class="settings-form-grid">
                                    <div class="nike-form-group">
                                        <label for="settingsEmail" class="nike-form-label">Email</label>
                                        <input type="email" id="settingsEmail" class="nike-form-input" value="<c:out value='${profile.email}'/>" readonly disabled>
                                    </div>
                                    <div class="nike-form-group">
                                        <label for="settingsDob" class="nike-form-label">Ngày sinh</label>
                                        <input type="date" id="settingsDob" name="dateOfBirth" class="nike-form-input" value="<c:out value='${profile.dateOfBirth}'/>">
                                    </div>
                                    <div class="nike-form-group">
                                        <label for="settingsFirstName" class="nike-form-label">Họ *</label>
                                        <input type="text" id="settingsFirstName" name="firstName" class="nike-form-input" value="<c:out value='${profile.firstName}'/>" required>
                                    </div>
                                    <div class="nike-form-group">
                                        <label for="settingsLastName" class="nike-form-label">Tên *</label>
                                        <input type="text" id="settingsLastName" name="lastName" class="nike-form-input" value="<c:out value='${profile.lastName}'/>" required>
                                    </div>
                                </div>

                                <div class="settings-feedback" id="detailsFeedback" role="status" aria-live="polite"></div>

                                <div class="settings-actions">
                                    <button type="submit" class="nike-pill-btn nike-pill-btn--dark">Lưu thay đổi</button>
                                </div>
                            </form>

                            <!-- Primary Address Form -->
                            <form class="settings-card" id="profileAddressForm" data-settings-panel="address" novalidate>
                                <h3 class="settings-card__title">Địa chỉ giao hàng mặc định</h3>
                                <p class="settings-card__desc">Địa chỉ này sẽ được điền sẵn khi bạn thanh toán đơn hàng Nike.</p>

                                <div class="settings-form-grid">
                                    <div class="nike-form-group">
                                        <label for="addrRecipient" class="nike-form-label">Người nhận *</label>
                                        <input type="text" id="addrRecipient" name="recipientName" class="nike-form-input" value="<c:out value='${primaryAddress != null ? primaryAddress.recipientName : profile.name}'/>" required>
                                    </div>
                                    <div class="nike-form-group">
                                        <label for="addrPhone" class="nike-form-label">Số điện thoại *</label>
                                        <input type="tel" id="addrPhone" name="phone" class="nike-form-input" value="<c:out value='${primaryAddress != null ? primaryAddress.phone : ""}'/>" required>
                                    </div>
                                    <div class="nike-form-group nike-form-group--full">
                                        <label for="addrLine1" class="nike-form-label">Địa chỉ chi tiết (Số nhà, tên đường) *</label>
                                        <input type="text" id="addrLine1" name="line1" class="nike-form-input" value="<c:out value='${primaryAddress != null ? primaryAddress.line1 : ""}'/>" required>
                                    </div>
                                    <div class="nike-form-group">
                                        <label for="addrCity" class="nike-form-label">Quận / Thành phố *</label>
                                        <input type="text" id="addrCity" name="city" class="nike-form-input" value="<c:out value='${primaryAddress != null ? primaryAddress.city : ""}'/>" required>
                                    </div>
                                    <div class="nike-form-group">
                                        <label for="addrProvince" class="nike-form-label">Tỉnh / Thành phố trực thuộc</label>
                                        <input type="text" id="addrProvince" name="province" class="nike-form-input" value="<c:out value='${primaryAddress != null ? primaryAddress.province : ""}'/>">
                                    </div>
                                    <div class="nike-form-group">
                                        <label for="addrPostal" class="nike-form-label">Mã bưu chính</label>
                                        <input type="text" id="addrPostal" name="postalCode" class="nike-form-input" value="<c:out value='${primaryAddress != null ? primaryAddress.postalCode : ""}'/>">
                                    </div>
                                </div>

                                <div class="settings-feedback" id="addressFeedback" role="status" aria-live="polite"></div>

                                <div class="settings-actions">
                                    <button type="submit" class="nike-pill-btn nike-pill-btn--dark">Lưu địa chỉ</button>
                                </div>
                            </form>

                            <!-- Password Form -->
                            <form class="settings-card" id="profilePasswordForm" data-settings-panel="security" novalidate>
                                <h3 class="settings-card__title">Đổi mật khẩu</h3>
                                <p class="settings-card__desc">Sử dụng mật khẩu tối thiểu 8 ký tự để bảo vệ tài khoản thành viên Nike của bạn.</p>

                                <div class="settings-form-grid">
                                    <div class="nike-form-group nike-form-group--full">
                                        <label for="currentPassword" class="nike-form-label">Mật khẩu hiện tại *</label>
                                        <input type="password" id="currentPassword" name="currentPassword" class="nike-form-input" autocomplete="current-password" required>
                                    </div>
                                    <div class="nike-form-group">
                                        <label for="newPassword" class="nike-form-label">Mật khẩu mới *</label>
                                        <input type="password" id="newPassword" name="newPassword" class="nike-form-input" autocomplete="new-password" minlength="8" required>
                                    </div>
                                    <div class="nike-form-group">
                                        <label for="confirmPassword" class="nike-form-label">Xác nhận mật khẩu mới *</label>
                                        <input type="password" id="confirmPassword" name="confirmPassword" class="nike-form-input" autocomplete="new-password" minlength="8" required>
                                    </div>
                                </div>

                                <div class="settings-feedback" id="passwordFeedback" role="status" aria-live="polite"></div>

                                <div class="settings-actions">
                                    <button type="submit" class="nike-pill-btn nike-pill-btn--dark">Cập nhật mật khẩu</button>
                                </div>
                            </form>
                        </div>
                    </div>
                </section>
            </div>
        </div>
    </main>

    <!-- Edit Interests Modal (Nike Official Style) -->
    <div class="interests-modal-backdrop" id="interestsModal" hidden aria-hidden="true">
        <div class="interests-modal" role="dialog" aria-modal="true" aria-labelledby="interestsModalTitle">
            <div class="interests-modal__header">
                <h2 id="interestsModalTitle" class="interests-modal__title">Chọn sở thích của bạn</h2>
                <button type="button" class="interests-modal__close" id="closeInterestsModalBtn" aria-label="Đóng">
                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><line x1="18" y1="6" x2="6" y2="18"></line><line x1="6" y1="6" x2="18" y2="18"></line></svg>
                </button>
            </div>
            <p class="interests-modal__desc">Chọn các môn thể thao, dòng giày và chủ đề bạn quan tâm.</p>
            <div class="interests-modal__body" id="interestsModalOptions">
                <!-- Populated by profile.js -->
            </div>
            <div class="interests-modal__footer">
                <button type="button" class="nike-pill-btn nike-pill-btn--outline" id="cancelInterestsBtn">Hủy</button>
                <button type="button" class="nike-pill-btn nike-pill-btn--dark" id="saveInterestsBtn">Lưu sở thích</button>
            </div>
        </div>
    </div>

    <jsp:include page="/WEB-INF/views/user/layout/footer.jsp" />
    <jsp:include page="/WEB-INF/views/user/layout/js.jsp" />
    <script src="${env}/js/customer/pages/profile.js" defer></script>
</body>
</html>
