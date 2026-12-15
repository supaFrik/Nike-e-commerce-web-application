<%@ include file="/WEB-INF/views/common/variables.jsp" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="cfmt" uri="/WEB-INF/tlds/currency.tld" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="_csrf" content="${_csrf.token}">
    <meta name="_csrf_header" content="${_csrf.headerName}">
    <title>Thanh toán - Nike</title>

    <jsp:include page="/WEB-INF/views/user/layout/css.jsp"/>
    <link rel="stylesheet" href="${env}/css/customer/checkout/checkout.css">
</head>
<body class="nike-checkout-body">

<!-- Distraction-free Minimal Checkout Header (Ref 2) -->
<header class="nike-checkout-nav">
    <div class="checkout-nav-container">
        <a href="${env}/" class="checkout-nav-logo" aria-label="Trang chủ Nike">
            <img src="${env}/images/icons/e0891c394d4f7b7c09e783e29df07505.png" alt="Nike" class="checkout-logo-img" width="60" height="22">
        </a>
        <div class="checkout-nav-actions">
            <a href="${env}/cart" class="checkout-nav-bag-link" aria-label="Xem giỏ hàng" title="Quay lại giỏ hàng">
                <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#111111" stroke-width="1.8">
                    <path d="M6 2L3 6v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V6l-3-4z"></path>
                    <line x1="3" y1="6" x2="21" y2="6"></line>
                    <path d="M16 10a4 4 0 0 1-8 0"></path>
                </svg>
                <c:if test="${cart.itemCount > 0}">
                    <span class="checkout-nav-bag-count">${cart.itemCount}</span>
                </c:if>
            </a>
        </div>
    </div>
</header>

<main class="checkout-main">
    <div class="container">
        <div class="checkout-content">
            <!-- Left Column: Delivery, Shipping, Payment -->
            <div class="checkout-left">
                <!-- SECTION 1: DELIVERY -->
                <section class="checkout-block checkout-block--first" aria-labelledby="deliveryHeading">
                    <h2 class="section-title" id="deliveryHeading">Giao hàng</h2>

                    <form class="shipping-form" id="completeCheckoutForm" novalidate>
                        <!-- Email Field -->
                        <div class="form-group nike-field delivery-email-field">
                            <label for="checkoutEmail">Email *</label>
                            <input type="email" id="checkoutEmail" value="${currentUser.email}" readonly>
                            <span class="field-valid-badge" aria-hidden="true">
                                <svg width="18" height="18" viewBox="0 0 24 24" fill="#007d48">
                                    <path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm-2 15l-5-5 1.41-1.41L10 14.17l7.59-7.59L19 8l-9 9z"/>
                                </svg>
                            </span>
                        </div>
                        <p class="field-helper-note">Email xác nhận sẽ được gửi sau khi hoàn tất đặt hàng.</p>

                        <!-- Address Prompt -->
                        <h3 class="form-subheading">Nhập tên và địa chỉ của bạn:</h3>

                        <!-- Name Row -->
                        <div class="form-row">
                            <div class="form-group nike-field">
                                <label for="firstNameInput">Tên *</label>
                                <input type="text" id="firstNameInput" placeholder="Tên" required
                                       value="${selectedAddress != null && not empty selectedAddress.recipientName ? selectedAddress.recipientName.split(' ')[0] : currentUser.username}">
                            </div>
                            <div class="form-group nike-field">
                                <label for="lastNameInput">Họ *</label>
                                <input type="text" id="lastNameInput" placeholder="Họ" required
                                       value="${selectedAddress != null && not empty selectedAddress.recipientName && selectedAddress.recipientName.contains(' ') ? selectedAddress.recipientName.substring(selectedAddress.recipientName.indexOf(' ') + 1) : 'Nike Member'}">
                            </div>
                        </div>

                        <!-- Hidden synced field for backend compatibility -->
                        <input type="hidden" id="recipientName" name="recipientName"
                               value="${selectedAddress != null && not empty selectedAddress.recipientName ? selectedAddress.recipientName : currentUser.username}">

                        <!-- Address Line 1 -->
                        <div class="form-group nike-field address-search-group">
                            <label for="line1">Địa chỉ nhận hàng (Số nhà, đường phố...) *</label>
                            <input type="text"
                                   id="line1"
                                   value="${selectedAddress != null ? selectedAddress.line1 : ''}"
                                   placeholder="Nhập địa chỉ nhận hàng hoặc mã bưu điện"
                                   required>
                            <span class="search-input-icon" aria-hidden="true">
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <circle cx="11" cy="11" r="8"></circle>
                                    <line x1="21" y1="21" x2="16.65" y2="16.65"></line>
                                </svg>
                            </span>
                        </div>
                        <p class="field-helper-note">Không hỗ trợ giao hàng tới hộp thư bưu điện (P.O. box)</p>

                        <button type="button" class="enter-address-manually-link" id="toggleManualAddressBtn">
                            Nhập địa chỉ chi tiết thủ công
                        </button>

                        <!-- Collapsible manual address details -->
                        <div id="manualAddressFields" class="manual-address-fields ${selectedAddress != null && not empty selectedAddress.city ? '' : 'is-visible'}">
                            <div class="form-group nike-field">
                                <label for="line2">Địa chỉ cụ thể 2 (Tùy chọn)</label>
                                <input type="text"
                                       id="line2"
                                       value="${selectedAddress != null ? selectedAddress.line2 : ''}"
                                       placeholder="Căn hộ, số phòng, tòa nhà, tầng...">
                            </div>

                            <div class="form-row">
                                <div class="form-group nike-field">
                                    <label for="city">Tỉnh / Thành phố *</label>
                                    <input type="text"
                                           id="city"
                                           value="${selectedAddress != null && not empty selectedAddress.city ? selectedAddress.city : 'TP. Hồ Chí Minh'}"
                                           placeholder="TP. Hồ Chí Minh"
                                           required>
                                </div>
                                <div class="form-group nike-field">
                                    <label for="province">Quận / Huyện</label>
                                    <input type="text"
                                           id="province"
                                           value="${selectedAddress != null ? selectedAddress.province : 'Quận 1'}"
                                           placeholder="Quận / Huyện">
                                </div>
                            </div>

                            <div class="form-row">
                                <div class="form-group nike-field">
                                    <label for="postalCode">Mã bưu điện</label>
                                    <input type="text"
                                           id="postalCode"
                                           value="${selectedAddress != null ? selectedAddress.postalCode : '700000'}"
                                           placeholder="700000">
                                </div>
                                <div class="form-group nike-field">
                                    <label for="country">Quốc gia *</label>
                                    <input type="text"
                                           id="country"
                                           value="${selectedAddress != null && not empty selectedAddress.country ? selectedAddress.country : 'Việt Nam'}"
                                           placeholder="Việt Nam"
                                           required>
                                </div>
                            </div>
                        </div>

                        <!-- Phone Number -->
                        <div class="form-group nike-field">
                            <label for="phone">Số điện thoại *</label>
                            <input type="text"
                                   id="phone"
                                   value="${selectedAddress != null ? selectedAddress.phone : ''}"
                                   placeholder="0901 234 567"
                                   required>
                        </div>
                        <p class="field-helper-note">Đơn vị vận chuyển có thể liên hệ để xác nhận giao hàng</p>

                        <!-- Hidden compatibility inputs (National ID removed per request 3) -->
                        <input type="checkbox" id="billingMatchesShipping" checked style="display:none;">

                        <!-- Saved Address Picker (Retained for users with saved addresses) -->
                        <c:if test="${not empty addresses}">
                            <div class="saved-addresses-drawer">
                                <button type="button" class="saved-address-toggle-btn" id="toggleSavedAddressesBtn">
                                    <span>Chọn từ sổ địa chỉ đã lưu (${addresses.size()})</span>
                                    <i class="fas fa-chevron-down"></i>
                                </button>
                                <div id="savedAddressesList" class="saved-addresses-list hidden">
                                    <c:forEach var="address" items="${addresses}">
                                        <button type="button"
                                                class="address-option-card ${selectedAddress != null && selectedAddress.id == address.id ? 'selected' : ''}"
                                                data-address-option
                                                data-address-id="${address.id}"
                                                data-recipient="<c:out value='${empty address.recipientName ? currentUser.username : address.recipientName}'/>"
                                                data-line1="<c:out value='${address.line1}'/>"
                                                data-line2="<c:out value='${address.line2}'/>"
                                                data-city="<c:out value='${address.city}'/>"
                                                data-province="<c:out value='${address.province}'/>"
                                                data-postal="<c:out value='${address.postalCode}'/>"
                                                data-country="<c:out value='${address.country}'/>"
                                                data-phone="<c:out value='${address.phone}'/>">
                                            <strong><c:out value="${empty address.recipientName ? currentUser.username : address.recipientName}"/></strong>
                                            <span><c:out value="${address.line1}"/>, <c:out value="${address.city}"/></span>
                                            <span class="phone-muted"><c:out value="${address.phone}"/></span>
                                        </button>
                                    </c:forEach>
                                </div>
                                <select id="addressId" name="addressId" class="sr-only-select" aria-label="Chọn địa chỉ nhận hàng" tabindex="-1">
                                    <option value="">Nhập địa chỉ mới</option>
                                    <c:forEach var="address" items="${addresses}">
                                        <option value="${address.id}"
                                                data-recipient="<c:out value='${empty address.recipientName ? currentUser.username : address.recipientName}'/>"
                                                data-line1="<c:out value='${address.line1}'/>"
                                                data-line2="<c:out value='${address.line2}'/>"
                                                data-city="<c:out value='${address.city}'/>"
                                                data-province="<c:out value='${address.province}'/>"
                                                data-postal="<c:out value='${address.postalCode}'/>"
                                                data-country="<c:out value='${address.country}'/>"
                                                data-phone="<c:out value='${address.phone}'/>"
                                                ${selectedAddress != null && selectedAddress.id == address.id ? 'selected' : ''}>
                                            <c:out value="${address.line1}"/>
                                        </option>
                                    </c:forEach>
                                </select>
                            </div>
                        </c:if>

                        <div class="form-group nike-field note-field">
                            <label for="note">Ghi chú đơn hàng (Tùy chọn)</label>
                            <textarea id="note" name="note" rows="2" maxlength="500" placeholder="Ghi chú thêm về đơn hàng..."></textarea>
                        </div>
                    </form>
                </section>

                <!-- SECTION 2: SHIPPING -->
                <section class="checkout-block" aria-labelledby="shippingHeading">
                    <h2 class="section-title" id="shippingHeading">Phương thức vận chuyển</h2>

                    <!-- Shipping methods container with explicit delivery-options class for gap spacing (Requirement 4) -->
                    <div class="shipping-methods-container delivery-options">
                        <c:forEach var="sm" items="${shippingMethods}">
                            <c:set var="checked" value="${selectedShippingMethod != null && selectedShippingMethod.name() == sm.name()}"/>
                            <div class="delivery-option ${checked ? 'selected' : ''}" data-shipping-type="${sm.name() == 'PICKUP' ? 'pickup' : 'delivery'}">
                                <label for="delivery-${sm.name()}" class="delivery-option-label">
                                    <input
                                            type="radio"
                                            name="shippingMethod"
                                            id="delivery-${sm.name()}"
                                            value="${sm.name()}"
                                            data-cost="${sm.cost}"
                                            class="radio"
                                            ${checked ? 'checked' : ''}>
                                    <div class="delivery-info">
                                        <span class="delivery-type">
                                            <c:choose>
                                                <c:when test="${sm.name() == 'STANDARD'}">
                                                    <c:choose>
                                                        <c:when test="${sm.cost == 0}">Miễn phí vận chuyển</c:when>
                                                        <c:otherwise>Giao hàng tiêu chuẩn</c:otherwise>
                                                    </c:choose>
                                                </c:when>
                                                <c:when test="${sm.name() == 'EXPRESS'}">Giao hàng hỏa tốc (Express)</c:when>
                                                <c:when test="${sm.name() == 'PICKUP'}">Nhận tại cửa hàng (Flagship Store)</c:when>
                                                <c:otherwise><c:out value="${sm.displayName}"/></c:otherwise>
                                            </c:choose>
                                        </span>
                                        <span class="delivery-time">
                                            <c:choose>
                                                <c:when test="${sm.deliveryDaysMin == 0 && sm.deliveryDaysMax <= 1}">
                                                    Nhận trong ngày tại cửa hàng
                                                </c:when>
                                                <c:otherwise>
                                                    Dự kiến giao trong <c:out value="${sm.deliveryDaysMin}"/>–<c:out value="${sm.deliveryDaysMax}"/> ngày làm việc
                                                </c:otherwise>
                                            </c:choose>
                                        </span>
                                    </div>
                                    <span class="delivery-price">
                                        <c:choose>
                                            <c:when test="${sm.cost == 0}">Miễn phí</c:when>
                                            <c:otherwise>${cfmt:format(sm.cost)}</c:otherwise>
                                        </c:choose>
                                    </span>
                                </label>
                            </div>
                        </c:forEach>
                    </div>

                    <div class="shipping-info-alert">
                        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                            <circle cx="12" cy="12" r="10"></circle>
                            <line x1="12" y1="8" x2="12" y2="12"></line>
                            <line x1="12" y1="16" x2="12.01" y2="16"></line>
                        </svg>
                        <span>Hoàn tất địa chỉ để xem thời gian giao hàng chính xác nhất.</span>
                    </div>
                </section>

                <!-- SECTION 3: PAYMENT -->
                <section class="checkout-block" aria-labelledby="paymentHeading">
                    <h2 class="section-title" id="paymentHeading">Thanh toán</h2>

                    <!-- Promo Code Accordion / Input (Ref 2) -->
                    <div class="checkout-promo-box">
                        <label class="promo-box-title" for="checkoutPromoCode">Bạn có mã ưu đãi?</label>
                        <div class="promo-box-row">
                            <input type="text" id="checkoutPromoCode" placeholder="Mã giảm giá" class="promo-box-input">
                            <button type="button" id="applyPromoBtn" class="promo-box-btn">Áp dụng</button>
                        </div>
                        <p class="field-helper-note">Tối đa 1 mã ưu đãi cho mỗi đơn hàng.</p>
                    </div>

                    <!-- Payment Method Tabs -->
                    <div class="payment-tabs-group" role="radiogroup" aria-label="Phương thức thanh toán">
                        <!-- Thanh toán khi nhận hàng (COD) - Default -->
                        <label class="payment-tab-pill selected" for="pm-cod">
                            <input type="radio" name="pay-method" id="pm-cod" value="cod" class="sr-only-radio" checked>
                            <span class="payment-tab-inner">
                                <svg width="20" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8">
                                    <path d="M3 10h18M5 6h14a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2m3 8h8"/>
                                </svg>
                                <span class="payment-tab-title">Thanh toán khi nhận hàng (COD)</span>
                            </span>
                        </label>

                        <!-- Chuyển khoản VietQR (SePay) — Inline Slide-Down Accordion -->
                        <div id="sepayAccordionCard" class="sepay-accordion-card<c:if test='${codOnlyMaintenance}'> sepay-accordion-card--disabled</c:if>">
                            <label class="payment-tab-pill sepay-accordion-trigger<c:if test='${codOnlyMaintenance}'> payment-tab-pill--disabled</c:if>" for="pm-sepay">
                                <input type="radio" name="pay-method" id="pm-sepay" value="sepay" class="sr-only-radio"<c:if test="${codOnlyMaintenance}"> disabled</c:if>>
                                <span class="payment-tab-inner">
                                    <img src="${env}/images/logos/sepay.svg" alt="SePay VietQR" class="payment-tab-icon">
                                    <span class="payment-tab-title">Chuyển khoản VietQR (SePay)</span>
                                    <c:choose>
                                        <c:when test="${codOnlyMaintenance}">
                                            <span class="payment-maintenance-badge">Đang bảo trì</span>
                                        </c:when>
                                        <c:otherwise>
                                            <svg class="sepay-accordion-chevron" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                                                <polyline points="6 9 12 15 18 9"></polyline>
                                            </svg>
                                        </c:otherwise>
                                    </c:choose>
                                </span>
                            </label>

                            <!-- Smooth Slide-Down Inline QR Drawer -->
                            <div id="sepayQrAccordion" class="sepay-qr-accordion" aria-live="polite">
                                <div class="sepay-qr-accordion__inner">
                                    <!-- Skeleton Loading State -->
                                    <div id="sepayQrSkeleton" class="sepay-qr-skeleton hidden">
                                        <div class="sepay-skeleton-box"></div>
                                        <div class="sepay-skeleton-lines">
                                            <div class="sepay-skeleton-line sepay-skeleton-line--lg"></div>
                                            <div class="sepay-skeleton-line"></div>
                                            <div class="sepay-skeleton-line"></div>
                                            <div class="sepay-skeleton-line sepay-skeleton-line--sm"></div>
                                        </div>
                                    </div>

                                    <!-- Missing Shipping Info Fallback -->
                                    <div id="sepayQrNeedInfo" class="sepay-qr-need-info hidden">
                                        <p id="sepayNeedInfoText">Vui lòng điền đầy đủ thông tin nhận hàng và đồng ý điều khoản để hiển thị mã VietQR.</p>
                                        <button type="button" id="sepayRetryQrBtn" class="sepay-retry-btn">Tạo mã VietQR</button>
                                    </div>

                                    <!-- Active 2-Column VietQR Panel -->
                                    <div id="sepay-qr-panel" class="sepay-qr-panel hidden">
                                        <div class="sepay-qr-body">
                                            <div class="sepay-qr-left">
                                                <div class="sepay-qr-img-wrap">
                                                    <img id="sepayQrImage" src="" alt="Mã VietQR thanh toán" class="sepay-qr-img">
                                                </div>
                                                <span class="sepay-qr-caption">Quét bằng ứng dụng ngân hàng</span>
                                            </div>
                                            <div class="sepay-qr-info">
                                                <div class="sepay-qr-row">
                                                    <span>Ngân hàng</span>
                                                    <strong id="sepayBankCode">-</strong>
                                                </div>
                                                <div class="sepay-qr-row">
                                                    <span>Số tài khoản</span>
                                                    <div class="sepay-qr-copy-wrap">
                                                        <strong id="sepayAccountNumber">-</strong>
                                                        <button type="button" class="sepay-copy-btn" data-copy-target="sepayAccountNumber">Sao chép</button>
                                                    </div>
                                                </div>
                                                <div class="sepay-qr-row">
                                                    <span>Số tiền</span>
                                                    <div class="sepay-qr-copy-wrap">
                                                        <strong id="sepayAmount" class="sepay-amount-highlight">-</strong>
                                                        <button type="button" class="sepay-copy-btn" data-copy-target="sepayAmountRaw">Sao chép</button>
                                                        <span id="sepayAmountRaw" class="hidden"></span>
                                                    </div>
                                                </div>
                                                <div class="sepay-qr-row">
                                                    <span>Nội dung CK</span>
                                                    <div class="sepay-qr-copy-wrap">
                                                        <strong id="sepayPaymentCode" class="sepay-code-highlight">-</strong>
                                                        <button type="button" class="sepay-copy-btn" data-copy-target="sepayPaymentCode">Sao chép</button>
                                                    </div>
                                                </div>
                                                <p class="sepay-qr-warning">Giữ nguyên số tiền và nội dung chuyển khoản để hệ thống tự động xác nhận.</p>
                                                <div class="sepay-qr-status-row">
                                                    <span class="sepay-status-dot" aria-hidden="true"></span>
                                                    <p id="sepayPollStatus" class="sepay-qr-status">Đang chờ xác nhận thanh toán...</p>
                                                </div>
                                                <div class="sepay-qr-actions">
                                                    <button type="button" id="sepayDemoConfirmBtn" class="sepay-demo-btn hidden">Giả lập thanh toán thành công (Dev)</button>
                                                    <a id="sepayOrderLink" href="#" class="sepay-order-link">Xem chi tiết đơn hàng</a>
                                                </div>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- VNPay QR / Thẻ ngân hàng -->
                        <label class="payment-tab-pill<c:if test='${codOnlyMaintenance}'> payment-tab-pill--disabled</c:if>" for="pm-vnpay">
                            <input type="radio" name="pay-method" id="pm-vnpay" value="vnpay" class="sr-only-radio"<c:if test="${codOnlyMaintenance}"> disabled</c:if>>
                            <span class="payment-tab-inner">
                                <img src="${env}/images/Bank/VNPay.png" alt="VNPay" class="payment-tab-icon">
                                <span class="payment-tab-title">VNPay QR / Thẻ ngân hàng</span>
                                <c:if test="${codOnlyMaintenance}">
                                    <span class="payment-maintenance-badge">Đang bảo trì</span>
                                </c:if>
                            </span>
                        </label>

                        <!-- Credit or Debit Card (Under Maintenance) -->
                        <label class="payment-tab-pill payment-tab-pill--disabled" for="pm-card">
                            <input type="radio" name="pay-method" id="pm-card" value="card" class="sr-only-radio" disabled>
                            <span class="payment-tab-inner">
                                <svg width="20" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8">
                                    <rect x="2" y="5" width="20" height="14" rx="2"></rect>
                                    <line x1="2" y1="10" x2="22" y2="10"></line>
                                </svg>
                                <span class="payment-tab-title">Thẻ tín dụng hoặc Thẻ ghi nợ</span>
                                <span class="payment-maintenance-badge">Đang bảo trì</span>
                            </span>
                        </label>

                        <!-- PayPal (Under Maintenance) -->
                        <label class="payment-tab-pill payment-tab-pill--disabled" for="pm-paypal">
                            <input type="radio" name="pay-method" id="pm-paypal" value="paypal" class="sr-only-radio" disabled>
                            <span class="payment-tab-inner">
                                <img src="${env}/images/logos/paypal.svg" alt="PayPal" class="payment-tab-icon">
                                <span class="payment-tab-title">PayPal</span>
                                <span class="payment-maintenance-badge">Đang bảo trì</span>
                            </span>
                        </label>

                        <!-- Google Pay (Under Maintenance) -->
                        <label class="payment-tab-pill payment-tab-pill--disabled" for="pm-gpay">
                            <input type="radio" name="pay-method" id="pm-gpay" value="gpay" class="sr-only-radio" disabled>
                            <span class="payment-tab-inner">
                                <img src="${env}/images/logos/gpay.svg" alt="Google Pay" class="payment-tab-icon">
                                <span class="payment-tab-title">Google Pay</span>
                                <span class="payment-maintenance-badge">Đang bảo trì</span>
                            </span>
                        </label>
                    </div>

                    <c:if test="${codOnlyMaintenance}">
                        <div class="payment-maintenance-note" role="status" aria-live="polite">
                            <svg class="payment-maintenance-note-icon" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true">
                                <circle cx="12" cy="12" r="10"></circle>
                                <line x1="12" y1="8" x2="12" y2="12"></line>
                                <line x1="12" y1="16" x2="12.01" y2="16"></line>
                            </svg>
                            <div>
                                Các cổng thanh toán trực tuyến (Thẻ, VNPay, PayPal, Google Pay) hiện đang bảo trì nâng cấp. Vui lòng sử dụng <strong>Thanh toán khi nhận hàng (COD)</strong> hoặc thử lại sau.
                            </div>
                        </div>
                    </c:if>

                    <!-- Card Form Details (When Credit / Debit Card is Active) -->
                    <div id="card-fields" class="card-details-box">
                        <h4 class="card-details-heading">Nhập thông tin thanh toán:</h4>

                        <div class="form-group nike-field">
                            <label for="cardholderName">Tên chủ thẻ *</label>
                            <input type="text" id="cardholderName" placeholder="Tên chủ thẻ" value="${currentUser.username}">
                        </div>

                        <div class="form-group nike-field card-number-field">
                            <label for="cardNumber">Số thẻ *</label>
                            <input type="text" id="cardNumber" placeholder="0000 0000 0000 0000" maxlength="19">
                            <span class="card-lock-badge" aria-hidden="true">
                                <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <rect x="3" y="11" width="18" height="11" rx="2" ry="2"></rect>
                                    <path d="M7 11V7a5 5 0 0 1 10 0v4"></path>
                                </svg>
                            </span>
                        </div>

                        <div class="form-row">
                            <div class="form-group nike-field">
                                <label for="cardExpiry">MM/YY *</label>
                                <input type="text" id="cardExpiry" placeholder="MM/YY" maxlength="5">
                            </div>
                            <div class="form-group nike-field card-cvv-field">
                                <label for="cardCvv">Mã bảo mật (CVV) *</label>
                                <input type="password" id="cardCvv" placeholder="CVV" maxlength="4">
                                <a href="javascript:void(0)" class="cvv-help-trigger" title="Mã bảo mật gồm 3 hoặc 4 chữ số ở mặt sau thẻ">Mã bảo mật là gì?</a>
                            </div>
                        </div>

                        <div class="checkbox-line">
                            <input type="checkbox" id="saveCard">
                            <label for="saveCard">Lưu thông tin thẻ cho lần mua sau</label>
                        </div>
                        <div class="checkbox-line">
                            <input type="checkbox" id="setAsDefaultCard">
                            <label for="setAsDefaultCard">Đặt làm thẻ mặc định</label>
                        </div>
                    </div>

                    <!-- VNPay Settings Box (When VNPay is Active) -->
                    <div id="vnpay-fields" class="vnpay-details-box hidden">
                        <div class="form-group nike-field">
                            <label for="bank-code">Kênh thanh toán</label>
                            <select id="bank-code">
                                <option value="" selected>Cổng thanh toán VNPay (Tất cả)</option>
                                <option value="VNPAYQR">Ứng dụng hỗ trợ VNPayQR</option>
                                <option value="VNBANK">ATM / Tài khoản nội địa</option>
                                <option value="INTCARD">Thẻ quốc tế (Visa, Mastercard, JCB)</option>
                            </select>
                        </div>
                        <div class="form-group nike-field">
                            <label for="payment-language">Ngôn ngữ giao dịch</label>
                            <select id="payment-language">
                                <option value="vn" selected>Tiếng Việt</option>
                                <option value="en">English</option>
                            </select>
                        </div>
                    </div>

                    <!-- COD Details Box -->
                    <div id="cod-fields" class="cod-details-box hidden">
                        <p class="cod-info-text">
                            Bạn sẽ thanh toán trực tiếp bằng tiền mặt cho nhân viên giao hàng khi nhận được kiện hàng từ Nike.
                        </p>
                    </div>

                    <!-- Terms agreement & Place Order CTA (Requirements 1 & 5) -->
                    <div class="place-order-wrapper">
                        <!-- Visible interactive terms checkbox (Requirement 5) -->
                        <div class="terms-checkbox-group">
                            <label class="terms-checkbox-label" for="terms">
                                <input type="checkbox" id="terms" name="terms" checked class="terms-checkbox-input" required>
                                <span class="terms-checkbox-text">
                                    Tôi đồng ý với <a href="${env}/terms" target="_blank" class="legal-policy-link">Điều khoản &amp; Điều kiện của Nike</a> và <a href="${env}/terms" target="_blank" class="legal-policy-link">Chính sách quyền riêng tư</a>.
                                </span>
                            </label>
                        </div>

                        <div id="checkoutError" class="field-error-msg" role="alert" aria-live="polite" style="display:none;"></div>

                        <button id="primary-submit" type="button" class="place-order-pill-btn" <c:if test="${cart.itemCount == 0}">disabled</c:if>>
                            Đặt hàng
                        </button>
                    </div>
                </section>
            </div>

            <!-- Right Column: Order Summary (Ref 2) -->
            <div class="checkout-right">
                <aside class="order-summary-sidebar" id="orderSummary" aria-label="Tóm tắt đơn hàng">
                    <h2 class="summary-sidebar-title">Tóm tắt đơn hàng</h2>

                    <!-- Hidden calculation inputs -->
                    <input type="hidden" id="subtotalValue" value="${cart.subtotal}"/>
                    <input type="hidden" id="discountValue" value="${cart.discount}"/>

                    <div class="summary-totals-list">
                        <div class="summary-total-row">
                            <span class="row-label">
                                Tạm tính
                                <svg class="info-circle-icon" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <circle cx="12" cy="12" r="10"></circle>
                                    <line x1="12" y1="16" x2="12" y2="12"></line>
                                    <line x1="12" y1="8" x2="12.01" y2="8"></line>
                                </svg>
                            </span>
                            <span class="row-value" id="subtotalDisplay">${cfmt:format(cart.subtotal)}</span>
                        </div>

                        <c:if test="${cart.discount > 0}">
                            <div class="summary-total-row">
                                <span class="row-label">Giá gốc</span>
                                <span class="row-value original-price-val">${cfmt:format(cart.subtotal + cart.discount)}</span>
                            </div>
                        </c:if>

                        <div class="summary-total-row">
                            <span class="row-label">Vận chuyển</span>
                            <c:set var="effectiveShippingCost" value="${(selectedShippingMethod != null && selectedShippingMethod.name() == 'STANDARD' && cart.subtotal >= 5000000) ? 0 : (selectedShippingMethod != null ? selectedShippingMethod.cost : 250000)}" />
                            <span class="row-value" id="shippingCostDisplay">
                                <c:choose>
                                    <c:when test="${effectiveShippingCost == 0}">Miễn phí</c:when>
                                    <c:otherwise>${cfmt:format(effectiveShippingCost)}</c:otherwise>
                                </c:choose>
                            </span>
                        </div>

                        <!-- Free Shipping Threshold Banner (Ref 2) -->
                        <div class="free-shipping-threshold-box">
                            <span class="threshold-notice" id="freeShippingNotice">
                                <c:choose>
                                    <c:when test="${cart.subtotal >= 5000000}">
                                        Bạn đã được Miễn phí vận chuyển!
                                    </c:when>
                                    <c:otherwise>
                                        Mua thêm <fmt:formatNumber value="${5000000 - cart.subtotal}" pattern="#,##0"/>₫ để được Miễn phí vận chuyển!
                                    </c:otherwise>
                                </c:choose>
                            </span>
                            <div class="threshold-progress-bar">
                                <div class="threshold-fill" style="width: ${cart.subtotal >= 5000000 ? '100%' : (cart.subtotal * 100 / 5000000)}%;"></div>
                            </div>
                        </div>

                        <div class="summary-total-row final-total-row">
                            <span class="final-label">Tổng cộng</span>
                            <span class="final-value" id="totalDisplay">${cfmt:format(cart.total + effectiveShippingCost)}</span>
                        </div>

                        <!-- Savings Badge (Ref 2) -->
                        <c:if test="${cart.discount > 0}">
                            <div class="savings-tag-pill">
                                <svg width="14" height="14" viewBox="0 0 24 24" fill="#007d48">
                                    <path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm-2 15l-5-5 1.41-1.41L10 14.17l7.59-7.59L19 8l-9 9z"/>
                                </svg>
                                <span>Bạn tiết kiệm được ${cfmt:format(cart.discount)}</span>
                            </div>
                        </c:if>
                    </div>

                    <!-- Items Thumbnail Preview (Ref 2) -->
                    <div class="summary-items-preview">
                        <c:forEach var="item" items="${cart.items}">
                            <div class="summary-preview-card">
                                <div class="preview-thumbnail">
                                    <c:choose>
                                        <c:when test="${not empty item.imageUrl}">
                                            <img src="${item.imageUrl}" alt="<c:out value='${item.productName}'/>">
                                        </c:when>
                                        <c:otherwise>
                                            <img src="${env}/images/products/default-product.avif" alt="<c:out value='${item.productName}'/>">
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                                <div class="preview-info">
                                    <h4 class="preview-title"><c:out value="${item.productName}"/></h4>
                                    <p class="preview-category"><c:out value="${item.categoryName}"/></p>
                                    <p class="preview-meta">
                                        <span>Cỡ: <c:out value="${item.size}"/></span>
                                        <span>·</span>
                                        <span>SL: <c:out value="${item.quantity}"/></span>
                                    </p>
                                    <span class="preview-price">${cfmt:format(item.lineTotal)}</span>
                                </div>
                            </div>
                        </c:forEach>
                    </div>
                </aside>
            </div>
        </div>
    </div>
</main>

<!-- Distraction-free Minimal Checkout Footer (Ref 2) -->
<footer class="nike-checkout-footer">
    <div class="checkout-footer-container">
        <div class="checkout-footer-left">
            <span class="footer-country">
                <svg width="13" height="13" viewBox="0 0 24 24" fill="currentColor">
                    <path d="M12 2C8.13 2 5 5.13 5 9c0 5.25 7 13 7 13s7-7.75 7-13c0-3.87-3.13-7-7-7zm0 9.5c-1.38 0-2.5-1.12-2.5-2.5s1.12-2.5 2.5-2.5 2.5 1.12 2.5 2.5-1.12 2.5-2.5 2.5z"/>
                </svg>
                Việt Nam
            </span>
            <span class="footer-copyright">&copy; 2026 Nike, Inc. Tất cả quyền được bảo lưu.</span>
            <div class="footer-links">
                <a href="#" class="footer-link">Hướng dẫn</a>
                <a href="${env}/terms" class="footer-link">Điều khoản bán hàng</a>
                <a href="${env}/terms" class="footer-link">Điều khoản sử dụng</a>
                <a href="#" class="footer-link">Chính sách quyền riêng tư của Nike</a>
            </div>
        </div>
        <div class="checkout-footer-right">
            <div class="payment-badges-row">
                <img src="${env}/images/logos/visa.svg" alt="Visa" class="badge-icon">
                <img src="${env}/images/logos/mastercard.svg" alt="Mastercard" class="badge-icon">
                <img src="${env}/images/logos/paypal.svg" alt="PayPal" class="badge-icon">
                <img src="${env}/images/Bank/VNPay.png" alt="VNPay" class="badge-icon">
                <img src="${env}/images/logos/sepay.svg" alt="SePay VietQR" class="badge-icon">
            </div>
        </div>
    </div>
</footer>

<script>
    window.checkoutPageConfig = {
        env: '${env}',
        resumeOrderId: ${resumeOrderId != null ? resumeOrderId : 'null'},
        resumePaymentMethod: '${resumePaymentMethod}'
    };
</script>
<script src="${env}/js/common/waiting-overlay.js"></script>
<script src="${env}/js/customer/pages/checkout-page.js"></script>
</body>
</html>
