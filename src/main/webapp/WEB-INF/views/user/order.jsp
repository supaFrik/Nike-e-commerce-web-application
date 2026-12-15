<%@ include file="/WEB-INF/views/common/variables.jsp" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="cfmt" uri="/WEB-INF/tlds/currency.tld" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="_csrf" content="${_csrf.token}">
    <meta name="_csrf_header" content="${_csrf.headerName}">
    <title>Chi tiết đơn hàng - Nike</title>

    <jsp:include page="/WEB-INF/views/user/layout/css.jsp" />
    <link rel="stylesheet" href="${env}/css/customer/order/order-page.css">
</head>
<body class="nike-order-detail-body">

<!-- Standard Global Nike Header -->
<jsp:include page="/WEB-INF/views/user/layout/header.jsp" />

<main class="nike-order-page-main">
    <div class="container">
        <!-- Account Sub-navigation & Page Heading (Ref 1) -->
        <div class="account-subnav-bar">
            <h1 class="account-page-title">Orders</h1>
            <nav class="account-nav-tabs" aria-label="Account Navigation">
                <a href="${env}/profile" class="account-nav-tab">Profile</a>
                <a href="${env}/profile#inbox" class="account-nav-tab">
                    Inbox <span class="tab-unread-dot" aria-hidden="true">•</span>
                </a>
                <a href="${env}/orders/${orderPage.orderId}" class="account-nav-tab active" aria-current="page">Orders</a>
                <a href="${env}/favourites" class="account-nav-tab">Favorites</a>
                <a href="${env}/profile#settings" class="account-nav-tab">Settings</a>
            </nav>
        </div>

        <c:choose>
            <c:when test="${empty orderPage}">
                <div class="empty-order-state">
                    <h2>Không tìm thấy thông tin đơn hàng</h2>
                    <p>Đơn hàng này không tồn tại hoặc bạn không có quyền truy cập.</p>
                    <a href="${env}/" class="order-pill-btn">Về trang chủ</a>
                </div>
            </c:when>
            <c:otherwise>
                <c:set var="customerName" value="${empty orderPage.shipping.recipientName ? (not empty currentUser.username ? currentUser.username : 'Khách hàng Nike') : orderPage.shipping.recipientName}" />

                <div class="nike-order-layout">
                    <!-- Left Column: Order Meta, Exchanges Box, Status, Items -->
                    <div class="nike-order-left-col">
                        <!-- Order Meta Info Line -->
                        <div class="order-purchase-meta">
                            <span class="purchase-date-text">
                                Đã mua trực tuyến - <c:out value="${orderPage.placedAtLabel}" />
                            </span>
                            <span class="order-code-total-text">
                                C00<c:out value="${orderPage.orderCode}" /> - ${cfmt:format(orderPage.total)}
                            </span>
                        </div>

                        <hr class="nike-order-hairline">

                        <!-- Exchanges Callout Banner (Ref 1) -->
                        <div class="nike-exchanges-banner" id="exchangesBanner">
                            <div class="exchanges-copy">
                                <h3 class="exchanges-title">Đổi trả hàng</h3>
                                <p class="exchanges-desc">
                                    Bạn muốn đổi sản phẩm? Hãy liên hệ với chúng tôi để được xử lý ngay. <strong>1900 806 645</strong>
                                </p>
                            </div>
                            <button type="button" class="exchanges-dismiss-btn" id="dismissExchangesBtn" aria-label="Đóng thông báo">
                                &times;
                            </button>
                        </div>

                        <!-- Status Headline + Receipt Export Actions -->
                        <div class="order-status-headline-row" style="display:flex; align-items:center; justify-content:space-between; flex-wrap:wrap; gap:12px;">
                            <span class="order-status-green">
                                <c:choose>
                                    <c:when test="${orderPage.orderStatusLabel eq 'Đã hủy'}">
                                        <span class="status-cancelled">Đã hủy đơn hàng</span>
                                    </c:when>
                                    <c:when test="${orderPage.orderStatusLabel eq 'Đang chờ thanh toán'}">
                                        <span style="color:#b45309;">Đang chờ thanh toán</span>
                                    </c:when>
                                    <c:when test="${orderPage.orderStatusLabel eq 'Đã được giao'}">
                                        Đã giao hàng thành công
                                    </c:when>
                                    <c:when test="${orderPage.orderStatusLabel eq 'Đang giao'}">
                                        Đang vận chuyển
                                    </c:when>
                                    <c:when test="${orderPage.payment.online}">
                                        Đã thanh toán &amp; xác nhận đơn hàng
                                    </c:when>
                                    <c:otherwise>
                                        Đã xác nhận đơn hàng
                                    </c:otherwise>
                                </c:choose>
                            </span>
                            <div class="order-receipt-actions no-print" style="display:inline-flex; align-items:center; gap:8px; flex-wrap:wrap;">
                                <c:if test="${orderPage.orderStatusLabel eq 'Đang chờ thanh toán' and orderPage.payment.online}">
                                    <a href="${env}/checkout?orderId=${orderPage.orderId}"
                                       class="order-pill-btn"
                                       data-waiting-message="Đang mở lại trang thanh toán..."
                                       style="display:inline-flex; align-items:center; gap:6px; text-decoration:none; background:#0f766e; color:#ffffff; border-color:#0f766e;">
                                        <span>Tiếp tục thanh toán</span>
                                    </a>
                                </c:if>
                                <a href="${env}/api/orders/${orderPage.orderId}/receipt.pdf"
                                   download="nike-direct-order-${orderPage.orderId}.pdf"
                                   id="downloadOrderReceiptPdfBtn"
                                   class="order-pill-btn"
                                   style="display:inline-flex; align-items:center; gap:6px; text-decoration:none; background:#111111; color:#ffffff; border-color:#111111;">
                                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                        <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="7 10 12 15 17 10"/><line x1="12" y1="15" x2="12" y2="3"/>
                                    </svg>
                                    <span>Tải biên nhận PDF</span>
                                </a>
                                <button type="button"
                                        id="printOrderReceiptBtn"
                                        class="order-pill-btn"
                                        onclick="window.print()"
                                        style="display:inline-flex; align-items:center; gap:6px;">
                                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                        <polyline points="6 9 6 2 18 2 18 9"/><path d="M6 18H4a2 2 0 0 1-2-2v-5a2 2 0 0 1 2-2h16a2 2 0 0 1 2 2v5a2 2 0 0 1-2 2h-2"/><rect width="12" height="8" x="6" y="14"/>
                                    </svg>
                                    <span>In biên nhận</span>
                                </button>
                            </div>
                        </div>
                        <style>
                            @media print {
                                header, footer, .no-print, .nike-exchanges-banner, .vw-ai-bubble-launcher, .vw-ai-chat-panel, .order-help-section {
                                    display: none !important;
                                }
                            }
                        </style>

                        <!-- Ordered Items List -->
                        <div class="order-items-list">
                            <c:forEach var="item" items="${orderPage.items}">
                                <article class="order-item-card">
                                    <div class="order-item-media">
                                        <a href="${not empty item.productUrl ? item.productUrl : 'javascript:void(0)'}">
                                            <c:choose>
                                                <c:when test="${not empty item.imageUrl}">
                                                    <img src="${item.imageUrl}" alt="<c:out value='${item.productName}' />">
                                                </c:when>
                                                <c:otherwise>
                                                    <img src="${env}/images/products/default-product.avif" alt="<c:out value='${item.productName}' />">
                                                </c:otherwise>
                                            </c:choose>
                                        </a>
                                    </div>

                                    <div class="order-item-content">
                                        <h3 class="order-item-title">
                                            <a href="${not empty item.productUrl ? item.productUrl : 'javascript:void(0)'}">
                                                <c:out value="${item.productName}" />
                                            </a>
                                        </h3>
                                        <div class="order-item-price">
                                            ${cfmt:format(item.lineTotal)}
                                        </div>

                                        <div class="order-item-specs">
                                            <c:if test="${not empty item.color}">
                                                <p class="spec-line">Màu sắc: <c:out value="${item.color}" /></p>
                                            </c:if>
                                            <c:if test="${not empty item.size}">
                                                <p class="spec-line">Kích cỡ: <c:out value="${item.size}" /></p>
                                            </c:if>
                                            <c:if test="${not empty item.sku}">
                                                <p class="spec-line">Mã kiểu dáng: <c:out value="${item.sku}" /></p>
                                            </c:if>
                                            <p class="spec-line">Số lượng: <c:out value="${item.quantity}" /></p>
                                        </div>
                                    </div>

                                    <div class="order-item-action">
                                        <c:choose>
                                            <c:when test="${orderPage.orderStatusLabel ne 'Đã hủy' and orderPage.orderStatusLabel ne 'Đã được giao'}">
                                                <button type="button" class="order-pill-btn cancel-order-btn" data-order-id="${orderPage.orderId}">
                                                    Hủy đơn
                                                </button>
                                            </c:when>
                                            <c:otherwise>
                                                <a href="${not empty item.productUrl ? item.productUrl : env + '/products/list'}" class="order-pill-btn buy-again-btn">
                                                    Mua lại
                                                </a>
                                            </c:otherwise>
                                        </c:choose>
                                    </div>
                                </article>
                            </c:forEach>
                        </div>
                    </div>

                    <!-- Right Column: Address, Payment, Summary, Need Help? -->
                    <div class="nike-order-right-col">
                        <!-- Address Section -->
                        <section class="order-right-section address-section" aria-labelledby="headingAddress">
                            <h2 class="right-section-title" id="headingAddress">Địa chỉ</h2>
                            <div class="right-section-content address-content">
                                <p class="address-recipient-name"><c:out value="${customerName}" /></p>
                                <p class="address-line"><c:out value="${orderPage.shipping.fullAddress}" /></p>
                                <c:if test="${not empty currentUser.email}">
                                    <p class="address-contact-item"><c:out value="${currentUser.email}" /></p>
                                </c:if>
                                <c:if test="${not empty orderPage.shipping.phone}">
                                    <p class="address-contact-item"><c:out value="${orderPage.shipping.phone}" /></p>
                                </c:if>
                            </div>
                        </section>

                        <hr class="nike-order-hairline">

                        <!-- Payment Section -->
                        <section class="order-right-section payment-section" aria-labelledby="headingPayment">
                            <h2 class="right-section-title" id="headingPayment">Thanh toán</h2>
                            <div class="right-section-content payment-content-row" style="flex-direction:column; align-items:flex-start; gap:6px;">
                                <div style="display:flex; align-items:center; gap:10px;">
                                    <c:choose>
                                        <c:when test="${fn:containsIgnoreCase(orderPage.paymentMethodLabel, 'SEPAY')}">
                                            <img src="${env}/images/logos/sepay.svg" alt="SePay VietQR" class="payment-brand-badge">
                                            <span class="payment-method-text">Chuyển khoản VietQR (SePay)</span>
                                        </c:when>
                                        <c:when test="${fn:containsIgnoreCase(orderPage.paymentMethodLabel, 'VNPAY')}">
                                            <img src="${env}/images/Bank/VNPay.png" alt="VNPay" class="payment-brand-badge">
                                            <span class="payment-method-text">Cổng thanh toán VNPay</span>
                                        </c:when>
                                        <c:when test="${fn:containsIgnoreCase(orderPage.paymentMethodLabel, 'CARD')}">
                                            <img src="${env}/images/logos/visa.svg" alt="Visa" class="payment-brand-badge">
                                            <span class="payment-method-text">Thẻ tín dụng / Ghi nợ</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="cod-payment-badge">COD</span>
                                            <span class="payment-method-text">Thanh toán khi nhận hàng</span>
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                                <p style="margin:0; font-size:13px; color:#555555;">
                                    <c:out value="${orderPage.payment.description}" />
                                </p>
                                <c:if test="${not empty orderPage.payment.txnRef}">
                                    <p style="margin:0; font-size:12px; color:#707072;">
                                        Mã GD: <strong><c:out value="${orderPage.payment.txnRef}" /></strong>
                                        <c:if test="${not empty orderPage.payment.paymentTimeLabel}">
                                            · <c:out value="${orderPage.payment.paymentTimeLabel}" />
                                        </c:if>
                                    </p>
                                </c:if>
                            </div>
                        </section>

                        <hr class="nike-order-hairline">

                        <!-- Summary Section -->
                        <section class="order-right-section order-summary-section" aria-labelledby="headingSummary">
                            <h2 class="right-section-title" id="headingSummary">Tóm tắt</h2>
                            <div class="right-section-content summary-rows-list">
                                <div class="summary-line-row">
                                    <span class="summary-label">Tạm tính</span>
                                    <span class="summary-val">${cfmt:format(orderPage.pricing.subtotal)}</span>
                                </div>
                                <div class="summary-line-row">
                                    <span class="summary-label">Vận chuyển</span>
                                    <span class="summary-val">
                                        <c:choose>
                                            <c:when test="${orderPage.pricing.shippingFee == 0}">Miễn phí</c:when>
                                            <c:otherwise>${cfmt:format(orderPage.pricing.shippingFee)}</c:otherwise>
                                        </c:choose>
                                    </span>
                                </div>
                                <c:if test="${orderPage.pricing.discount > 0}">
                                    <div class="summary-line-row discount-line">
                                        <span class="summary-label">Giảm giá</span>
                                        <span class="summary-val">-${cfmt:format(orderPage.pricing.discount)}</span>
                                    </div>
                                </c:if>
                                <div class="summary-line-row total-line">
                                    <span class="summary-label-total">Tổng</span>
                                    <span class="summary-val-total">${cfmt:format(orderPage.pricing.total)}</span>
                                </div>
                            </div>
                        </section>

                        <hr class="nike-order-hairline">

                        <!-- Need Help? Section -->
                        <section class="order-right-section order-help-section" aria-labelledby="headingHelp">
                            <h2 class="right-section-title" id="headingHelp">Cần trợ giúp?</h2>
                            <div class="right-section-content help-links-list">
                                <a href="javascript:void(0)" class="help-link-item">Tình trạng đơn hàng</a>
                                <a href="javascript:void(0)" class="help-link-item">Giao hàng &amp; Vận chuyển</a>
                                <a href="javascript:void(0)" class="help-link-item">Đổi trả sản phẩm</a>
                                <a href="${env}/contact" class="help-link-item">Liên hệ chúng tôi</a>
                            </div>
                        </section>
                    </div>
                </div>
            </c:otherwise>
        </c:choose>
    </div>
</main>

<!-- Standard Global Nike Footer -->
<jsp:include page="/WEB-INF/views/user/layout/footer.jsp" />
<jsp:include page="/WEB-INF/views/user/layout/js.jsp" />

<script src="${env}/js/customer/pages/order.js"></script>
</body>
</html>
