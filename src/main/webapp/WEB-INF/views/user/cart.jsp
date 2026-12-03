<%@ include file="/WEB-INF/views/common/variables.jsp" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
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
    <title>Giỏ hàng - Nike</title>

    <jsp:include page="/WEB-INF/views/user/layout/css.jsp" />
    <link rel="stylesheet" href="${env}/css/customer/cart/cart.css">
</head>
<body>
<div id="appRuntime" hidden data-app-ctx="${env}" data-csrf-token="${_csrf.token}" data-csrf-header="${_csrf.headerName}"></div>

<!-- Standard Global Nike Header (Ref 1) -->
<jsp:include page="/WEB-INF/views/user/layout/header.jsp" />

<!-- Nike Promo Banner (Ref 1) -->
<div class="nike-cart-promo-banner">
    <div class="container text-center">
        <span class="promo-banner-text">
            <strong>FREE DELIVERY</strong> Applies to orders of 5.000.000₫ or more. <a href="javascript:void(0)" class="promo-details-link">View details</a>
        </span>
    </div>
</div>

<main class="cart-main">
    <div class="container">
        <div class="cart-header">
            <h1 class="cart-title">Giỏ hàng</h1>
            <span class="item-count" id="itemCount">
                <span id="cartTotalCount">${cart.itemCount} sản phẩm</span>
            </span>
        </div>

        <div class="cart-content" id="cartContent">
            <div class="empty-cart" id="emptyCart" style="${empty cart.items ? 'display:block;' : 'display:none;'}">
                <div class="empty-cart-icon">
                    <i class="fas fa-shopping-bag"></i>
                </div>
                <h2>Giỏ hàng của bạn đang trống</h2>
                <p>Khi bạn thêm sản phẩm vào giỏ, chúng sẽ hiển thị ở đây. Bắt đầu khám phá bộ sưu tập Nike ngay bây giờ?</p>
                <a href="${env}/products/list" class="btn btn-primary start-shopping-btn">Bắt đầu mua sắm</a>
            </div>

            <div class="cart-layout" id="cartLayout" style="${empty cart.items ? 'display:none;' : 'display:grid;'}">
                <div class="cart-items">
                    <div class="cart-items-list" id="cartItemsList">
                        <c:forEach var="cartItem" items="${cart.items}">
                            <div class="cart-item" data-cart-item-id="${cartItem.cartItemId}">
                                <div class="item-image" data-view-product="${cartItem.productId}">
                                    <img src="${cartItem.imageUrl}" alt="${cartItem.productName}">
                                </div>
                                <div class="item-details">
                                    <div class="item-header">
                                        <div class="item-info">
                                            <h3 class="item-title">${cartItem.productName}</h3>
                                            <p class="item-category">${cartItem.categoryName}</p>
                                            <p class="item-color">${cartItem.colorName}</p>
                                            <p class="item-size">Kích cỡ: ${cartItem.size}</p>
                                        </div>
                                        <div class="item-price">
                                            ${cfmt:format(cartItem.lineTotal)}
                                        </div>
                                    </div>

                                    <div class="item-actions">
                                        <button
                                                type="button"
                                                class="action-icon-btn remove-btn"
                                                title="Xóa sản phẩm"
                                                data-remove-cart-item="${cartItem.cartItemId}">
                                            <i class="far fa-trash-alt"></i>
                                        </button>

                                        <div class="quantity-controls">
                                            <button
                                                    type="button"
                                                    class="quantity-btn"
                                                    data-change-quantity="${cartItem.cartItemId}"
                                                    data-quantity-delta="-1"
                                                    <c:if test="${cartItem.quantity <= 1}">disabled</c:if>>
                                                <i class="fas fa-minus"></i>
                                            </button>

                                            <span class="quantity-value" id="qty-${cartItem.cartItemId}">${cartItem.quantity}</span>

                                            <button
                                                    type="button"
                                                    class="quantity-btn"
                                                    data-change-quantity="${cartItem.cartItemId}"
                                                    data-quantity-delta="1"
                                                    <c:if test="${!cartItem.active || cartItem.quantity >= cartItem.stock}">disabled</c:if>>
                                                <i class="fas fa-plus"></i>
                                            </button>
                                        </div>

                                        <button
                                                type="button"
                                                class="action-icon-btn wishlist-btn"
                                                title="Lưu vào yêu thích"
                                                data-product-id="${cartItem.productId}"
                                                data-product-name="${cartItem.productName}"
                                                data-product-category="${cartItem.categoryName}"
                                                data-product-size="${cartItem.size}"
                                                data-product-price="${cartItem.unitPrice}"
                                                data-product-img="${cartItem.imageUrl}">
                                            <i class="far fa-heart"></i>
                                        </button>
                                    </div>

                                    <div class="item-shipping-info">
                                        <div class="shipping-line">
                                            <span class="shipping-label">Vận chuyển:</span>
                                            <span class="shipping-value">Dự kiến giao hàng trong 2 - 4 ngày làm việc</span>
                                        </div>
                                        <div class="pickup-line">
                                            <span class="pickup-label">Nhận tại cửa hàng:</span>
                                            <a href="javascript:void(0)" class="pickup-link">Tìm cửa hàng gần nhất</a>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </c:forEach>
                    </div>

                    <div class="member-benefits-banner">
                        <i class="fas fa-box-open"></i>
                        <span>Miễn phí đổi trả trong 30 ngày cho thành viên Nike. <a href="javascript:void(0)" class="learn-more-link">Tìm hiểu thêm</a></span>
                    </div>

                    <!-- Favorites Section below Cart Items -->
                    <div class="cart-favorites-section" id="cartFavoritesSection">
                        <h2 class="favorites-title">Yêu thích</h2>
                        <div class="favorites-content" id="favoritesContent">
                            <p class="favorites-empty-text" id="favoritesEmptyText">Chưa có sản phẩm nào được lưu vào danh sách yêu thích.</p>
                            <div class="favorites-grid" id="favoritesGrid" style="display:none;"></div>
                        </div>
                    </div>

                    <div class="cart-actions">
                        <a href="${env}/" class="back-to-shop">
                            <i class="fas fa-arrow-left"></i>
                            Tiếp tục mua sắm
                        </a>
                    </div>
                </div>

                <div class="cart-summary">
                    <h3 class="summary-title">Tóm tắt</h3>

                    <!-- Promo Code Accordion -->
                    <div class="promo-accordion" id="promoAccordion">
                        <button type="button" class="promo-toggle-btn" id="promoToggleBtn" aria-expanded="false">
                            <span>Bạn có mã giảm giá?</span>
                            <i class="fas fa-chevron-down promo-icon" id="promoIcon"></i>
                        </button>
                        <div class="promo-content" id="promoContent" style="display: none;">
                            <div class="promo-input-group">
                                <input type="text" placeholder="Nhập mã giảm giá" class="promo-code" id="promoCode">
                                <button type="button" class="apply-promo-btn" id="applyPromoBtn">Áp dụng</button>
                            </div>
                        </div>
                    </div>

                    <div class="order-summary">
                        <div class="summary-row">
                            <span>Tạm tính <i class="far fa-question-circle tooltip-icon" title="Tổng giá trị sản phẩm trước khuyến mãi"></i></span>
                            <span id="subtotalAmount">${cfmt:format(cart.subtotal)}</span>
                        </div>
                        <div class="summary-row">
                            <span>Phí vận chuyển dự tính</span>
                            <span id="shippingFeeText">Miễn phí</span>
                        </div>
                        <div class="summary-row">
                            <span>Thuế dự tính <i class="far fa-question-circle tooltip-icon" title="Đã bao gồm thuế giá trị gia tăng"></i></span>
                            <span>—</span>
                        </div>
                        <div class="summary-row discount-row" id="discountRow" style="${cart.discount > 0 ? 'display:flex;' : 'display:none;'}">
                            <span>Giảm giá</span>
                            <span id="discountAmount">-${cfmt:format(cart.discount)}</span>
                        </div>
                        <div class="summary-row total-row">
                            <span>Tổng cộng</span>
                            <span id="totalAmount">${cfmt:format(cart.total)}</span>
                        </div>
                    </div>

                    <!-- Free Shipping Progress Section (Directly under Total like Nike Ref) -->
                    <div class="free-shipping-section" id="freeShippingSection">
                        <div class="free-shipping-status" id="freeShippingMessage">
                            Bạn đã đủ điều kiện nhận giao hàng miễn phí!
                        </div>
                        <div class="free-shipping-bar-wrapper">
                            <div class="free-shipping-bar">
                                <div class="free-shipping-fill" id="freeShippingFill" style="width: 100%;"></div>
                            </div>
                            <span class="free-shipping-goal" id="freeShippingGoal">5.000.000₫</span>
                        </div>
                    </div>

                    <div class="checkout-actions">
                        <a href="${env}/checkout"
                           id="checkoutBtn"
                           class="checkout-btn<c:if test='${cart.itemCount == 0}'> disabled</c:if>"
                           style="text-decoration:none;"
                           <c:if test="${cart.itemCount == 0}">aria-disabled="true" tabindex="-1"</c:if>>
                            Thanh toán
                        </a>
                        <c:choose>
                            <c:when test="${codOnlyMaintenance}">
                                <button type="button"
                                        class="vnpay-quick-btn vnpay-quick-btn--disabled"
                                        id="vnpayQuickBtn"
                                        disabled
                                        aria-disabled="true">
                                    <span>Thanh toán nhanh qua</span>
                                    <span class="vnpay-badge">VNPay <strong>QR</strong></span>
                                    <span class="vnpay-maintenance-pill">Đang bảo trì</span>
                                </button>
                                <p class="vnpay-maintenance-note">
                                    Cổng thanh toán VNPay đang bảo trì nâng cấp. Vui lòng nhấn <strong>Thanh toán</strong> để đặt hàng với COD.
                                </p>
                            </c:when>
                            <c:otherwise>
                                <a href="${env}/checkout?gateway=vnpay" class="vnpay-quick-btn" id="vnpayQuickBtn">
                                    <span>Thanh toán nhanh qua</span>
                                    <span class="vnpay-badge">VNPay <strong>QR</strong></span>
                                </a>
                            </c:otherwise>
                        </c:choose>
                    </div>

                    <div class="legal-disclaimer">
                        Bằng việc nhấn Thanh toán, bạn đồng ý với Điều khoản Sử dụng và Chính sách Mua bán & Đổi trả của Nike.
                    </div>
                </div>
            </div>
        </div>

        <!-- "Bạn có thể thích" / "You Might Also Like" Recommendation Carousel (Ref 1) -->
        <section class="cart-recommendations-section" id="cartRecommendationsSection">
            <div class="recommendations-top-bar">
                <h2 class="recommendations-heading">Bạn có thể thích</h2>
                <div class="recommendations-nav-actions">
                    
                    <div class="carousel-nav-arrows">
                        <button type="button" class="carousel-arrow-btn" id="recomPrevBtn" aria-label="Gợi ý trước">
                            <i class="fas fa-chevron-left"></i>
                        </button>
                        <button type="button" class="carousel-arrow-btn" id="recomNextBtn" aria-label="Gợi ý tiếp theo">
                            <i class="fas fa-chevron-right"></i>
                        </button>
                    </div>
                </div>
            </div>

            <div class="recommendations-track-wrapper">
                <div class="recommendations-track" id="recommendationsTrack">
                    <c:forEach var="item" items="${recommendedProducts}" begin="0" end="7">
                        <div class="recommendation-card">
                            <a href="${env}/product-detail?id=${item.id}" class="recommendation-image-box">
                                <c:choose>
                                    <c:when test="${not empty item.heroImg}">
                                        <img src="${item.heroImg}" alt="<c:out value='${item.name}'/>" loading="lazy">
                                    </c:when>
                                    <c:otherwise>
                                        <img src="${env}/images/products/default-product.avif" alt="<c:out value='${item.name}'/>" loading="lazy">
                                    </c:otherwise>
                                </c:choose>
                            </a>
                            <div class="recommendation-info">
                                <h3 class="recommendation-title">
                                    <a href="${env}/product-detail?id=${item.id}"><c:out value="${item.name}"/></a>
                                </h3>
                                <p class="recommendation-category"><c:out value="${not empty item.categoryName ? item.categoryName : 'Giày & Thời trang thể thao'}"/></p>
                                <div class="recommendation-pricing">
                                    <span class="recommendation-price-current">
                                        ${cfmt:format(item.hasSale ? item.salePrice : item.price)}
                                    </span>
                                    <c:if test="${item.hasSale}">
                                        <span class="recommendation-price-original">
                                            ${cfmt:format(item.price)}
                                        </span>
                                    </c:if>
                                </div>
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </div>
        </section>
    </div>
</main>

<!-- Standard Global Nike Footer (Ref 1) -->
<jsp:include page="/WEB-INF/views/user/layout/footer.jsp" />
<jsp:include page="/WEB-INF/views/user/layout/js.jsp" />

<script src="${env}/js/common/runtime.js"></script>
<script src="${env}/js/customer/components/wishlist.js"></script>
<script src="${env}/js/customer/pages/cart.js?v=nike20261201g"></script>
</body>
</html>
