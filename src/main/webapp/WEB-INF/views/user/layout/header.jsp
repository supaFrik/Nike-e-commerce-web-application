<%@ include file="/WEB-INF/views/common/variables.jsp" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<c:set var="isAuthenticated" value="${pageContext.request.userPrincipal != null}" />
<c:set var="displayName" value="${isAuthenticated ? (not empty currentUserDisplayName ? currentUserDisplayName : pageContext.request.userPrincipal.name) : ''}" />
<c:set var="isAdmin" value="${pageContext.request.isUserInRole('ADMIN')}" />

<!-- Header -->
<header class="header" id="header">
    <div class="header-top">
        <div class="container">
            <div class="header-top-content">
                <div class="header-top-left">
                    <a href="${env}/" class="header-brand">
                        <img src="${env}/images/air-jordan-logo.png" alt="Jordan" width="24" height="24">
                    </a>
                </div>
                <div class="header-top-right">
                    <div class="header-links">
                        <a href="#" class="header-link">Tìm cửa hàng</a>
                        <span class="separator">|</span>
                        <a href="#" class="header-link">Trợ giúp</a>
                        <span class="separator">|</span>
                        <c:choose>
                            <c:when test="${isAuthenticated}">
                                <!-- Greeting + link to profile -->
                                <a href="${env}/profile" class="header-link" aria-label="Hồ sơ">
                                    Xin Chào, <c:out value="${displayName}" />
                                    <span class="profile-icon" aria-hidden="true">
                                        <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                            <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"></path>
                                            <circle cx="12" cy="7" r="4"></circle>
                                        </svg>
                                    </span>
                                </a>

                                <c:if test="${isAdmin}">
                                    <span class="separator">|</span>
                                    <a href="${env}/admin" class="header-link header-switch-link" aria-label="Switch to admin suite">
                                        Admin
                                    </a>
                                </c:if>

                                <span class="separator">|</span>

                                <!-- Logout form with CSRF -->
                                <form id="logoutForm" action="${env}/logout" method="post" style="display:inline;">
                                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}" />
                                    <button type="submit" class="header-link" style="background:none;border:none;padding:0;cursor:pointer;font-size:16px">
                                        Đăng xuất
                                    </button>
                                </form>
                            </c:when>

                            <c:otherwise>
                              <a href="${env}/login" class="header-link">Tham gia</a>
                                                            <span class="separator">|</span>
                              <a href="${env}/login" class="header-link">Đăng nhập</a>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>
            </div>
        </div>
    </div>
    
    <nav class="navbar">
        <div class="container">
            <div class="nav-content">
                <div class="nav-left">
                    <a href="${env}/" class="logo">
                        <img src="${env}/images/icons/e0891c394d4f7b7c09e783e29df07505.png" alt="Nike" width="60" height="22">
                    </a>
                </div>
                
                <div class="nav-center">
                    <ul class="nav-menu">
                        <li class="nav-item" data-menu="featured">
                            <a href="${env}/products/list?sort=newest" class="nav-link">Mới & Nổi bật</a>
                        </li>
                        <li class="nav-item" data-menu="men">
                            <a href="${env}/products/list?genders=MEN&amp;sort=newest" class="nav-link">Nam</a>
                        </li>
                        <li class="nav-item" data-menu="women">
                            <a href="${env}/products/list?genders=WOMEN&amp;sort=newest" class="nav-link">Nữ</a>
                        </li>
                        <li class="nav-item" data-menu="kids">
                            <a href="${env}/products/list?segments=KIDS&amp;sort=newest" class="nav-link">Trẻ em</a>
                        </li>
                        <li class="nav-item" data-menu="sale">
                            <a href="${env}/products/list?sale=true&amp;sort=newest" class="nav-link">Giảm giá</a>
                        </li>
                    </ul>
                </div>

                <!-- Mega Dropdown Panels -->
                <div class="mega-dropdown" id="megaDropdown">
                    <div class="container mega-dropdown-container">
                        <!-- Featured Section -->
                        <div class="mega-dropdown-panel" data-menu="featured">
                            <div class="dropdown-content">
                                <div class="dropdown-column">
                                    <h4>Nổi bật</h4>
                                    <ul>
                                        <li><a href="${env}/products/list?sort=newest">Tất cả sản phẩm mới</a></li>
                                        <li><a href="${env}/products/list?collection=best-seller">Bán chạy nhất</a></li>
                                        <li><a href="${env}/products/list?collection=member-exclusive">Dành riêng cho thành viên</a></li>
                                    </ul>
                                </div>
                                <div class="dropdown-column">
                                    <h4>Khám phá</h4>
                                    <ul>
                                        <li><a href="${env}/products/list?sort=trending">Xu hướng</a></li>
                                        <li><a href="${env}/products/list?collection=limited">Phiên bản giới hạn</a></li>
                                    </ul>
                                </div>
                            </div>
                        </div>

                        <!-- Men Section -->
                        <div class="mega-dropdown-panel" data-menu="men">
                            <div class="dropdown-content">
                                <div class="dropdown-column">
                                    <h4>Giày</h4>
                                    <ul>
                                        <li><a href="${env}/products/list?genders=MEN&categories=SHOES">Tất cả</a></li>
                                        <li><a href="${env}/products/list?genders=MEN&categories=SHOES&type=lifestyle">Lifestyle</a></li>
                                        <li><a href="${env}/products/list?genders=MEN&categories=SHOES&type=running">Chạy bộ</a></li>
                                        <li><a href="${env}/products/list?genders=MEN&categories=SHOES&type=basketball">Bóng rổ</a></li>
                                    </ul>
                                </div>
                                <div class="dropdown-column">
                                    <h4>Quần áo</h4>
                                    <ul>
                                        <li><a href="${env}/products/list?genders=MEN&categories=CLOTHING">Tất cả quần áo</a></li>
                                        <li><a href="${env}/products/list?genders=MEN&categories=CLOTHING&type=tops">Áo</a></li>
                                        <li><a href="${env}/products/list?genders=MEN&categories=CLOTHING&type=pants">Quần</a></li>
                                    </ul>
                                </div>
                            </div>
                        </div>

                        <!-- Women Section -->
                        <div class="mega-dropdown-panel" data-menu="women">
                            <div class="dropdown-content">
                                <div class="dropdown-column">
                                    <h4>Giày</h4>
                                    <ul>
                                        <li><a href="${env}/products/list?genders=WOMEN&categories=SHOES">Tất cả</a></li>
                                        <li><a href="${env}/products/list?genders=WOMEN&categories=SHOES&type=lifestyle">Lifestyle</a></li>
                                        <li><a href="${env}/products/list?genders=WOMEN&categories=SHOES&type=running">Chạy bộ</a></li>
                                    </ul>
                                </div>
                                <div class="dropdown-column">
                                    <h4>Quần áo</h4>
                                    <ul>
                                        <li><a href="${env}/products/list?genders=WOMEN&categories=CLOTHING">Tất cả quần áo</a></li>
                                        <li><a href="${env}/products/list?genders=WOMEN&categories=CLOTHING&type=tops">Áo</a></li>
                                        <li><a href="${env}/products/list?genders=WOMEN&categories=CLOTHING&type=pants">Quần</a></li>
                                    </ul>
                                </div>
                            </div>
                        </div>

                        <!-- Kids Section -->
                        <div class="mega-dropdown-panel" data-menu="kids">
                            <div class="dropdown-content">
                                <div class="dropdown-column">
                                    <h4>Giày</h4>
                                    <ul>
                                        <li><a href="${env}/products/list?segments=KIDS&categories=SHOES">Tất cả</a></li>
                                        <li><a href="${env}/products/list?segments=KIDS&categories=SHOES&type=lifestyle">Lifestyle</a></li>
                                    </ul>
                                </div>
                                <div class="dropdown-column">
                                    <h4>Quần áo</h4>
                                    <ul>
                                        <li><a href="${env}/products/list?segments=KIDS&categories=CLOTHING">Tất cả quần áo</a></li>
                                    </ul>
                                </div>
                            </div>
                        </div>

                        <!-- Sale Section -->
                        <div class="mega-dropdown-panel" data-menu="sale">
                            <div class="dropdown-content">
                                <div class="dropdown-column">
                                    <h4>Giảm giá nổi bật</h4>
                                    <ul>
                                        <li><a href="${env}/products/list?sale=true">Tất cả hàng giảm giá</a></li>
                                        <li><a href="${env}/products/list?sale=true&genders=MEN">Nam</a></li>
                                        <li><a href="${env}/products/list?sale=true&genders=WOMEN">Nữ</a></li>
                                        <li><a href="${env}/products/list?sale=true&segments=KIDS">Trẻ em</a></li>
                                    </ul>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="nav-right">
                    <div class="search-container">
                        <div class="search-wrapper">
                            <!-- Updated search form -->
                            <form id="globalSearchForm" class="search-input-wrapper" action="${env}/search" method="get" role="search">
                                <input type="text" placeholder="Tìm kiếm" class="search-input" id="searchInput" name="q" aria-label="Tìm kiếm sản phẩm" value="${fn:escapeXml(param.q)}">
                                <button type="submit" class="search-icon-btn" aria-label="Submit search" style="background:none;border:none;padding:0;cursor:pointer">
                                    <img src="${env}/images/icons/search-interface-symbol.png" alt="Search" class="search-icon" style="width: 20px;">
                                </button>
                            </form>
                        </div>
                    </div>
                    <div class="nav-actions">
                        <a href="${env}/favourites" class="icon-btn wishlist-btn" aria-label="Yêu thích">
                            <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"></path>
                            </svg>
                            <c:if test="${isAuthenticated}"><span class="wishlist-badge">0</span></c:if>
                        </a>
                        <a href="${env}/cart" class="icon-btn cart-btn" aria-label="Giỏ hàng">
                            <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M6 2L3 6v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V6l-3-4z"></path>
                                <line x1="3" y1="6" x2="21" y2="6"></line>
                                <path d="M16 10a4 4 0 0 1-8 0"></path>
                            </svg>
                            <span class="cart-count"<c:if test="${empty cartCount or cartCount <= 0}"> style="display: none;"</c:if>>${cartCount != null ? cartCount : 0}</span>
                        </a>
                    </div>
                </div>

                <!-- Mobile Actions Container -->
                <div class="mobile-actions">
                    <button class="icon-btn mobile-search-btn" aria-label="Search">
                        <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <circle cx="11" cy="11" r="8"></circle>
                            <path d="m21 21-4.35-4.35"></path>
                        </svg>
                    </button>
                    <c:choose>
                        <c:when test="${isAuthenticated}">
                            <a href="${env}/profile" class="icon-btn mobile-profile-btn" aria-label="Hồ sơ">
                                <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"></path>
                                    <circle cx="12" cy="7" r="4"></circle>
                                </svg>
                            </a>
                        </c:when>
                        <c:otherwise>
                            <a href="${env}/login" class="icon-btn mobile-profile-btn" aria-label="Login">
                                <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"></path>
                                    <circle cx="12" cy="7" r="4"></circle>
                                </svg>
                            </a>
                        </c:otherwise>
                    </c:choose>
                    <a href="${env}/favourites" class="icon-btn mobile-wishlist-btn wishlist-btn" aria-label="Yêu thích">
                        <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"></path>
                        </svg>
                        <c:if test="${isAuthenticated}"><span class="wishlist-badge">0</span></c:if>
                    </a>
                    <a href="${env}/cart" class="icon-btn mobile-cart-btn" aria-label="Giỏ hàng">
                        <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M6 2L3 6v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V6l-3-4z"></path>
                            <line x1="3" y1="6" x2="21" y2="6"></line>
                            <path d="M16 10a4 4 0 0 1-8 0"></path>
                        </svg>
                        <span class="cart-count"<c:if test="${empty cartCount or cartCount <= 0}"> style="display: none;"</c:if>>${cartCount != null ? cartCount : 0}</span>
                    </a>
                    <button class="mobile-menu-btn" type="button" data-mobile-menu-toggle aria-label="Menu">
                        <span></span>
                        <span></span>
                        <span></span>
                    </button>
                </div>
            </div>
        </div>
        <!-- Mobile Menu Backdrop -->
        <div class="mobile-menu-backdrop" id="mobileMenuBackdrop" data-mobile-menu-toggle></div>

        <!-- Mobile Menu Overlay -->
        <div class="mobile-menu-overlay" id="mobileMenuOverlay">
            <div class="mobile-panels-wrapper" id="mobilePanelsWrapper">
                <!-- Panel 1: Main Menu -->
                <div class="mobile-menu-panel mobile-panel-main">
                    <c:if test="${isAuthenticated}">
                        <button type="button" class="mobile-account-entry" id="mobileAccountToggle" aria-label="Xem tài khoản">
                            <span class="account-entry-left">
                                <svg class="account-user-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"></path>
                                    <circle cx="12" cy="7" r="4"></circle>
                                </svg>
                                <span class="account-user-name">Chào, <c:out value="${displayName}" /></span>
                            </span>
                            <svg class="account-chevron-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <polyline points="9 18 15 12 9 6"></polyline>
                            </svg>
                        </button>
                    </c:if>

                    <ul class="mobile-nav-menu">
                        <li class="mobile-nav-item">
                            <a href="${env}/products/list?sort=newest" class="mobile-nav-link">
                                <span>Mới & Nổi bật</span>
                                <svg class="nav-chevron" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="9 18 15 12 9 6"></polyline></svg>
                            </a>
                        </li>
                        <li class="mobile-nav-item">
                            <a href="${env}/products/list?genders=MEN&amp;sort=newest" class="mobile-nav-link">Nam</a>
                        </li>
                        <li class="mobile-nav-item">
                            <a href="${env}/products/list?genders=WOMEN&amp;sort=newest" class="mobile-nav-link">Nữ</a>
                        </li>
                        <li class="mobile-nav-item">
                            <a href="${env}/products/list?segments=KIDS&amp;sort=newest" class="mobile-nav-link">Trẻ em</a>
                        </li>
                        <li class="mobile-nav-item">
                            <a href="${env}/products/list?search=jordan" class="mobile-nav-link">Jordan</a>
                        </li>
                        <li class="mobile-nav-item">
                            <a href="${env}/products/list?segments=SNKRS&amp;sort=newest" class="mobile-nav-link">SNKRS</a>
                        </li>
                        <li class="mobile-nav-item">
                            <a href="${env}/products/list?categories=CLOTHING" class="mobile-nav-link">Đồ thể thao</a>
                        </li>
                        <li class="mobile-nav-item">
                            <a href="${env}/products/list?sale=true&amp;sort=newest" class="mobile-nav-link">Giảm giá</a>
                        </li>
                    </ul>

                    <!-- Brands Section (Jordan & Converse) -->
                    <div class="mobile-brand-list">
                        <a href="${env}/products/list?search=jordan" class="mobile-brand-link">
                            <img src="${env}/images/icons/air-jordan-logo.png" alt="Jordan" class="mobile-brand-icon">
                            <span>Jordan</span>
                        </a>
                        <a href="${env}/products/list?search=converse" class="mobile-brand-link">
                            <svg class="mobile-brand-icon converse-star" viewBox="0 0 24 24" fill="currentColor">
                                <path d="M12 2l2.4 7.4h7.6l-6.2 4.5 2.4 7.4-6.2-4.5-6.2 4.5 2.4-7.4-6.2-4.5h7.6z"/>
                            </svg>
                            <span>Converse</span>
                        </a>
                    </div>

                    <c:if test="${!isAuthenticated}">
                        <!-- Nike Member CTA at bottom for guests -->
                        <div class="mobile-member-guest-cta">
                            <p class="member-guest-text">
                                Trở thành thành viên Nike để nhận những sản phẩm, cảm hứng và câu chuyện tốt nhất trong thể thao.
                            </p>
                            <div class="member-guest-actions">
                                <a href="${env}/login" class="mobile-member-btn primary">Tham gia</a>
                                <a href="${env}/login" class="mobile-member-btn secondary">Đăng nhập</a>
                            </div>
                        </div>
                    </c:if>
                </div>

                <!-- Panel 2: Account Sub-Menu (Slides in when user clicks "Chào, {Name} >") -->
                <div class="mobile-menu-panel mobile-panel-account">
                    <button type="button" class="mobile-sub-back" id="mobileSubBack" aria-label="Quay lại menu chính">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5">
                            <polyline points="15 18 9 12 15 6"></polyline>
                        </svg>
                        <span>Tất cả</span>
                    </button>

                    <h2 class="mobile-account-heading">Tài khoản của tôi</h2>

                    <ul class="mobile-account-menu">
                        <li>
                            <a href="${env}/profile" class="account-menu-link">Hồ sơ cá nhân</a>
                        </li>
                        <li>
                            <a href="${env}/profile" class="account-menu-link">Đơn hàng</a>
                        </li>
                        <li>
                            <a href="${env}/favourites" class="account-menu-link">Yêu thích</a>
                        </li>
                        <li>
                            <a href="${env}/cart" class="account-menu-link">Giỏ hàng</a>
                        </li>
                        <c:if test="${isAdmin}">
                            <li>
                                <a href="${env}/admin" class="account-menu-link admin-highlight">Admin Suite</a>
                            </li>
                        </c:if>
                        <li class="logout-item">
                            <form action="${env}/logout" method="post" style="margin:0;">
                                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}" />
                                <button type="submit" class="account-menu-link logout-btn">Đăng xuất</button>
                            </form>
                        </li>
                    </ul>
                </div>
            </div>
        </div>
    </nav>

    <!-- Attached Nike Header Notification Panel (Toast) -->
    <div class="nike-header-toast" id="nikeNotificationToast" role="status" aria-live="polite">
        <div class="toast-top-bar">
            <div class="toast-top-status">
                <div class="toast-status-icon" aria-hidden="true">
                    <svg viewBox="0 0 24 24"><polyline points="20 6 9 17 4 12"></polyline></svg>
                </div>
                <span class="toast-title-text" id="toastTitleText">Added to Bag</span>
            </div>
            <button type="button" class="toast-close-btn" id="toastCloseBtn" aria-label="Close notification">
                <svg viewBox="0 0 24 24"><line x1="18" y1="6" x2="6" y2="18"></line><line x1="6" y1="6" x2="18" y2="18"></line></svg>
            </button>
        </div>
        <div class="toast-product-row">
            <img src="" alt="" class="toast-product-thumb" id="toastThumb" />
            <div class="toast-product-details">
                <div class="toast-product-title" id="toastTitle"></div>
                <div class="toast-product-sub" id="toastSub"></div>
                <div class="toast-product-size" id="toastSize"></div>
                <div class="toast-product-price" id="toastPrice"></div>
            </div>
        </div>
        <div class="toast-actions-group" id="toastActions"></div>
    </div>
</header>

