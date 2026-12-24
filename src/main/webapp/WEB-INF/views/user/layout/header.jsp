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
                        <div class="header-lang-switch" role="group" aria-label="Language switch" data-testid="language-switch">
                            <button type="button" class="header-lang-btn is-active" data-lang-option="vi" aria-pressed="true" aria-label="Tiếng Việt">VI</button>
                            <span class="header-lang-divider" aria-hidden="true">/</span>
                            <button type="button" class="header-lang-btn" data-lang-option="en" aria-pressed="false" aria-label="English">EN</button>
                        </div>
                        <span class="separator">|</span>
                        <a href="${env}/contact#stores" class="header-link">Tìm cửa hàng</a>
                        <span class="separator">|</span>
                        <a href="${env}/contact" class="header-link">Trợ giúp</a>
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

        <!-- Mobile Menu Overlay (Nike 3-Level Drill-Down Drawer) -->
        <aside class="mobile-menu-overlay" id="mobileMenuOverlay" role="dialog" aria-modal="true" aria-label="Menu điều hướng di động">
            <div class="mobile-drawer-topbar">
                <button type="button" class="mobile-drawer-back" id="mobileDrawerBack" hidden aria-label="Quay lại">
                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                        <polyline points="15 18 9 12 15 6"></polyline>
                    </svg>
                    <span id="mobileDrawerBackLabel">Tất cả</span>
                </button>
                <button type="button" class="mobile-sidebar-close" id="mobileSidebarClose" data-mobile-menu-toggle aria-label="Đóng menu">
                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                        <line x1="18" y1="6" x2="6" y2="18"></line>
                        <line x1="6" y1="6" x2="18" y2="18"></line>
                    </svg>
                </button>
            </div>

            <div class="mobile-drawer-panels" id="mobilePanelsWrapper">
                <!-- Level 1: Main Menu -->
                <div class="mobile-drawer-panel is-active" data-panel-id="main" data-panel-title="Tất cả">
                    <c:if test="${isAuthenticated}">
                        <button type="button" class="mobile-account-entry" data-drawer-push="account" aria-label="Xem tài khoản">
                            <span class="account-entry-left">
                                <svg class="account-user-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true">
                                    <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"></path>
                                    <circle cx="12" cy="7" r="4"></circle>
                                </svg>
                                <span class="account-user-name">Xin Chào, <c:out value="${displayName}" /></span>
                            </span>
                            <svg class="account-chevron-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true">
                                <polyline points="9 18 15 12 9 6"></polyline>
                            </svg>
                        </button>
                    </c:if>

                    <ul class="mobile-drawer-l1">
                        <li>
                            <button type="button" class="mobile-drawer-l1-btn" data-drawer-push="featured">
                                <span>Mới &amp; Nổi bật</span>
                                <svg class="nav-chevron" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><polyline points="9 18 15 12 9 6"></polyline></svg>
                            </button>
                        </li>
                        <li>
                            <button type="button" class="mobile-drawer-l1-btn" data-drawer-push="men">
                                <span>Nam</span>
                                <svg class="nav-chevron" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><polyline points="9 18 15 12 9 6"></polyline></svg>
                            </button>
                        </li>
                        <li>
                            <button type="button" class="mobile-drawer-l1-btn" data-drawer-push="women">
                                <span>Nữ</span>
                                <svg class="nav-chevron" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><polyline points="9 18 15 12 9 6"></polyline></svg>
                            </button>
                        </li>
                        <li>
                            <button type="button" class="mobile-drawer-l1-btn" data-drawer-push="kids">
                                <span>Trẻ em</span>
                                <svg class="nav-chevron" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><polyline points="9 18 15 12 9 6"></polyline></svg>
                            </button>
                        </li>
                        <li>
                            <button type="button" class="mobile-drawer-l1-btn" data-drawer-push="sale">
                                <span>Giảm giá</span>
                                <svg class="nav-chevron" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><polyline points="9 18 15 12 9 6"></polyline></svg>
                            </button>
                        </li>
                        <li>
                            <button type="button" class="mobile-drawer-l1-btn" data-drawer-push="gifts">
                                <span>Quà tặng</span>
                                <svg class="nav-chevron" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><polyline points="9 18 15 12 9 6"></polyline></svg>
                            </button>
                        </li>
                    </ul>

                    <!-- Brand Row (Jordan & Converse) -->
                    <div class="mobile-brand-list">
                        <a href="${env}/search?q=jordan" class="mobile-brand-link">
                            <img src="${env}/images/icons/air-jordan-logo.png" alt="Jordan" class="mobile-brand-icon">
                            <span>Jordan</span>
                        </a>
                        <a href="${env}/search?q=converse" class="mobile-brand-link">
                            <svg class="mobile-brand-icon converse-star" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true">
                                <path d="M12 2l2.4 7.4h7.6l-6.2 4.5 2.4 7.4-6.2-4.5-6.2 4.5 2.4-7.4-6.2-4.5h7.6z"/>
                            </svg>
                            <span>Converse</span>
                        </a>
                    </div>

                    <c:if test="${!isAuthenticated}">
                        <div class="mobile-member-guest-cta">
                            <p class="member-guest-text">
                                Trở thành thành viên Nike để nhận những sản phẩm, cảm hứng và câu chuyện tốt nhất trong thể thao.
                                <a href="${env}/login" class="member-learn-more">Tìm hiểu thêm</a>
                            </p>
                            <div class="member-guest-actions">
                                <a href="${env}/register" class="mobile-member-btn primary">Tham gia</a>
                                <a href="${env}/login" class="mobile-member-btn secondary">Đăng nhập</a>
                            </div>
                        </div>
                    </c:if>

                    <!-- Bottom Utility Icon Links (Nike VN Style) -->
                    <ul class="mobile-utility-links">
                        <li>
                            <a href="${env}/contact" class="mobile-utility-link">
                                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" aria-hidden="true">
                                    <circle cx="12" cy="12" r="9.5"></circle>
                                    <path d="M9.5 9.5a2.5 2.5 0 0 1 4.9.7c0 1.6-2.4 2.1-2.4 3.5"></path>
                                    <circle cx="12" cy="17.2" r="0.8" fill="currentColor"></circle>
                                </svg>
                                <span>Trợ giúp</span>
                            </a>
                        </li>
                        <li>
                            <a href="${env}/cart" class="mobile-utility-link">
                                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" aria-hidden="true">
                                    <path d="M6 2L3 6v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V6l-3-4z"></path>
                                    <line x1="3" y1="6" x2="21" y2="6"></line>
                                    <path d="M16 10a4 4 0 0 1-8 0"></path>
                                </svg>
                                <span>Giỏ hàng</span>
                            </a>
                        </li>
                        <li>
                            <a href="${env}/orders" class="mobile-utility-link">
                                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" aria-hidden="true">
                                    <path d="M21 8.5l-9-5-9 5V16l9 5 9-5V8.5z"></path>
                                    <polyline points="3.3 8.7 12 13.5 20.7 8.7"></polyline>
                                    <line x1="12" y1="13.5" x2="12" y2="21"></line>
                                </svg>
                                <span>Đơn hàng</span>
                            </a>
                        </li>
                        <li>
                            <a href="${env}/contact" class="mobile-utility-link">
                                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" aria-hidden="true">
                                    <path d="M4 9l1.5-5h13L20 9"></path>
                                    <path d="M5 9v11h14V9"></path>
                                    <path d="M9.5 20v-5h5v5"></path>
                                </svg>
                                <span>Tìm cửa hàng</span>
                            </a>
                        </li>
                    </ul>
                </div>

                <!-- Level 2: Mới & Nổi bật -->
                <div class="mobile-drawer-panel" data-panel-id="featured" data-panel-title="Mới &amp; Nổi bật">
                    <h2 class="mobile-drawer-heading">Mới &amp; Nổi bật</h2>
                    <ul class="mobile-drawer-sublist">
                        <li><a href="${env}/products/list?sort=newest">Hàng mới về</a></li>
                        <li><a href="${env}/products/list">Bán chạy nhất</a></li>
                        <li><a href="${env}/search?q=Jordan">Dòng Jordan nổi bật</a></li>
                        <li><a href="${env}/search?q=Running">Đồ chạy bộ mới</a></li>
                        <li><a href="${env}/products/list">Tất cả sản phẩm</a></li>
                    </ul>
                </div>

                <!-- Level 2: Nam -->
                <div class="mobile-drawer-panel" data-panel-id="men" data-panel-title="Nam">
                    <h2 class="mobile-drawer-heading">Nam</h2>
                    <ul class="mobile-drawer-sublist">
                        <li><a href="${env}/products/list?categoryId=1&amp;sort=newest">Hàng mới về</a></li>
                        <li><a href="${env}/products/list?categoryId=1">Bán chạy nhất</a></li>
                        <li><a href="${env}/search?q=ACG" class="is-highlight">ACG</a></li>
                        <li>
                            <button type="button" class="mobile-drawer-subbtn" data-drawer-push="men-shoes">
                                <span>Giày</span>
                                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><polyline points="9 18 15 12 9 6"></polyline></svg>
                            </button>
                        </li>
                        <li>
                            <button type="button" class="mobile-drawer-subbtn" data-drawer-push="men-clothing">
                                <span>Quần áo</span>
                                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><polyline points="9 18 15 12 9 6"></polyline></svg>
                            </button>
                        </li>
                        <li>
                            <button type="button" class="mobile-drawer-subbtn" data-drawer-push="men-sport">
                                <span>Mua theo môn thể thao</span>
                                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><polyline points="9 18 15 12 9 6"></polyline></svg>
                            </button>
                        </li>
                    </ul>
                </div>

                <!-- Level 2: Nữ -->
                <div class="mobile-drawer-panel" data-panel-id="women" data-panel-title="Nữ">
                    <h2 class="mobile-drawer-heading">Nữ</h2>
                    <ul class="mobile-drawer-sublist">
                        <li><a href="${env}/products/list?categoryId=2&amp;sort=newest">Hàng mới về</a></li>
                        <li><a href="${env}/products/list?categoryId=2">Bán chạy nhất</a></li>
                        <li>
                            <button type="button" class="mobile-drawer-subbtn" data-drawer-push="women-shoes">
                                <span>Giày</span>
                                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><polyline points="9 18 15 12 9 6"></polyline></svg>
                            </button>
                        </li>
                        <li>
                            <button type="button" class="mobile-drawer-subbtn" data-drawer-push="women-clothing">
                                <span>Quần áo</span>
                                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><polyline points="9 18 15 12 9 6"></polyline></svg>
                            </button>
                        </li>
                        <li>
                            <button type="button" class="mobile-drawer-subbtn" data-drawer-push="women-sport">
                                <span>Mua theo môn thể thao</span>
                                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><polyline points="9 18 15 12 9 6"></polyline></svg>
                            </button>
                        </li>
                    </ul>
                </div>

                <!-- Level 2: Trẻ em -->
                <div class="mobile-drawer-panel" data-panel-id="kids" data-panel-title="Trẻ em">
                    <h2 class="mobile-drawer-heading">Trẻ em</h2>
                    <ul class="mobile-drawer-sublist">
                        <li><a href="${env}/products/list?categoryId=3&amp;sort=newest">Hàng mới về</a></li>
                        <li><a href="${env}/products/list?categoryId=3">Bán chạy nhất</a></li>
                        <li>
                            <button type="button" class="mobile-drawer-subbtn" data-drawer-push="kids-shoes">
                                <span>Giày</span>
                                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><polyline points="9 18 15 12 9 6"></polyline></svg>
                            </button>
                        </li>
                        <li>
                            <button type="button" class="mobile-drawer-subbtn" data-drawer-push="kids-clothing">
                                <span>Quần áo</span>
                                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><polyline points="9 18 15 12 9 6"></polyline></svg>
                            </button>
                        </li>
                    </ul>
                </div>

                <!-- Level 2: Giảm giá -->
                <div class="mobile-drawer-panel" data-panel-id="sale" data-panel-title="Giảm giá">
                    <h2 class="mobile-drawer-heading">Giảm giá</h2>
                    <ul class="mobile-drawer-sublist">
                        <li><a href="${env}/products/list">Tất cả hàng giảm giá</a></li>
                        <li><a href="${env}/products/list?categoryId=1">Giảm giá Nam</a></li>
                        <li><a href="${env}/products/list?categoryId=2">Giảm giá Nữ</a></li>
                        <li><a href="${env}/products/list?categoryId=3">Giảm giá Trẻ em</a></li>
                    </ul>
                </div>

                <!-- Level 2: Quà tặng -->
                <div class="mobile-drawer-panel" data-panel-id="gifts" data-panel-title="Quà tặng">
                    <h2 class="mobile-drawer-heading">Quà tặng</h2>
                    <ul class="mobile-drawer-sublist">
                        <li><a href="${env}/products/list">Tất cả quà tặng</a></li>
                        <li><a href="${env}/search?q=Running">Quà tặng Chạy bộ</a></li>
                        <li><a href="${env}/search?q=Football">Quà tặng Bóng đá</a></li>
                        <li><a href="${env}/search?q=Basketball">Quà tặng Bóng rổ</a></li>
                        <li><a href="${env}/search?q=Tennis">Quà tặng Tennis</a></li>
                        <li><a href="${env}/search?q=Jordan">Quà tặng Jordan</a></li>
                    </ul>
                </div>

                <!-- Level 3: Nam -> Giày -->
                <div class="mobile-drawer-panel" data-panel-id="men-shoes" data-panel-title="Giày Nam">
                    <h2 class="mobile-drawer-heading">Giày</h2>
                    <ul class="mobile-drawer-sublist">
                        <li><a href="${env}/products/list?categoryId=1">Tất cả giày</a></li>
                        <li><a href="${env}/search?q=Air+Force">Lifestyle</a></li>
                        <li><a href="${env}/search?q=Jordan">Jordan</a></li>
                        <li><a href="${env}/search?q=Running">Chạy bộ</a></li>
                        <li><a href="${env}/search?q=Football">Bóng đá</a></li>
                        <li><a href="${env}/search?q=Basketball">Bóng rổ</a></li>
                        <li><a href="${env}/search?q=Training">Thể hình &amp; Tập luyện</a></li>
                        <li><a href="${env}/search?q=Tennis">Tennis</a></li>
                        <li><a href="${env}/search?q=Skateboarding">Trượt ván</a></li>
                        <li><a href="${env}/search?q=Slides">Dép &amp; Sandal</a></li>
                    </ul>
                </div>

                <!-- Level 3: Nam -> Quần áo -->
                <div class="mobile-drawer-panel" data-panel-id="men-clothing" data-panel-title="Quần áo Nam">
                    <h2 class="mobile-drawer-heading">Quần áo</h2>
                    <ul class="mobile-drawer-sublist">
                        <li><a href="${env}/products/list?categoryId=1">Tất cả quần áo</a></li>
                        <li><a href="${env}/search?q=Jacket">Áo khoác &amp; Fleece</a></li>
                        <li><a href="${env}/search?q=Polo">Áo thun &amp; Polo</a></li>
                        <li><a href="${env}/search?q=ACG">Nike ACG</a></li>
                    </ul>
                </div>

                <!-- Level 3: Nam -> Thể thao -->
                <div class="mobile-drawer-panel" data-panel-id="men-sport" data-panel-title="Thể thao Nam">
                    <h2 class="mobile-drawer-heading">Mua theo môn thể thao</h2>
                    <ul class="mobile-drawer-sublist">
                        <li><a href="${env}/search?q=Running">Chạy bộ</a></li>
                        <li><a href="${env}/search?q=Basketball">Bóng rổ</a></li>
                        <li><a href="${env}/search?q=Football">Bóng đá</a></li>
                        <li><a href="${env}/search?q=Golf">Golf</a></li>
                        <li><a href="${env}/search?q=Tennis">Tennis</a></li>
                        <li><a href="${env}/search?q=Training">Thể hình &amp; Tập luyện</a></li>
                        <li><a href="${env}/search?q=Skateboarding">Trượt ván</a></li>
                    </ul>
                </div>

                <!-- Level 3: Nữ -> Giày / Quần áo / Thể thao -->
                <div class="mobile-drawer-panel" data-panel-id="women-shoes" data-panel-title="Giày Nữ">
                    <h2 class="mobile-drawer-heading">Giày</h2>
                    <ul class="mobile-drawer-sublist">
                        <li><a href="${env}/products/list?categoryId=2">Tất cả giày</a></li>
                        <li><a href="${env}/search?q=Air+Max">Air Max &amp; Lifestyle</a></li>
                        <li><a href="${env}/search?q=Running">Chạy bộ</a></li>
                        <li><a href="${env}/search?q=Training">Thể hình &amp; Tập luyện</a></li>
                        <li><a href="${env}/search?q=Tennis">Tennis</a></li>
                    </ul>
                </div>

                <div class="mobile-drawer-panel" data-panel-id="women-clothing" data-panel-title="Quần áo Nữ">
                    <h2 class="mobile-drawer-heading">Quần áo</h2>
                    <ul class="mobile-drawer-sublist">
                        <li><a href="${env}/products/list?categoryId=2">Tất cả quần áo</a></li>
                        <li><a href="${env}/search?q=Fleece">Áo khoác &amp; Fleece</a></li>
                        <li><a href="${env}/search?q=Yoga">Đồ Yoga</a></li>
                    </ul>
                </div>

                <div class="mobile-drawer-panel" data-panel-id="women-sport" data-panel-title="Thể thao Nữ">
                    <h2 class="mobile-drawer-heading">Mua theo môn thể thao</h2>
                    <ul class="mobile-drawer-sublist">
                        <li><a href="${env}/search?q=Running">Chạy bộ</a></li>
                        <li><a href="${env}/search?q=Yoga">Yoga</a></li>
                        <li><a href="${env}/search?q=Training">Thể hình &amp; Tập luyện</a></li>
                        <li><a href="${env}/search?q=Tennis">Tennis</a></li>
                        <li><a href="${env}/search?q=Golf">Golf</a></li>
                    </ul>
                </div>

                <!-- Level 3: Trẻ em -> Giày / Quần áo -->
                <div class="mobile-drawer-panel" data-panel-id="kids-shoes" data-panel-title="Giày Trẻ em">
                    <h2 class="mobile-drawer-heading">Giày</h2>
                    <ul class="mobile-drawer-sublist">
                        <li><a href="${env}/products/list?categoryId=3">Tất cả giày trẻ em</a></li>
                        <li><a href="${env}/search?q=Dunk">Dunk &amp; Lifestyle</a></li>
                        <li><a href="${env}/search?q=Running">Chạy bộ</a></li>
                        <li><a href="${env}/search?q=Basketball">Bóng rổ</a></li>
                    </ul>
                </div>

                <div class="mobile-drawer-panel" data-panel-id="kids-clothing" data-panel-title="Quần áo Trẻ em">
                    <h2 class="mobile-drawer-heading">Quần áo</h2>
                    <ul class="mobile-drawer-sublist">
                        <li><a href="${env}/products/list?categoryId=3">Tất cả quần áo trẻ em</a></li>
                        <li><a href="${env}/search?q=Jerseys">Áo đấu &amp; Đồ bộ</a></li>
                    </ul>
                </div>

                <!-- Level 2: Tài khoản của tôi (Authenticated) -->
                <c:if test="${isAuthenticated}">
                    <div class="mobile-drawer-panel" data-panel-id="account" data-panel-title="Tài khoản của tôi">
                        <h2 class="mobile-drawer-heading">Tài khoản của tôi</h2>
                        <ul class="mobile-drawer-sublist">
                            <li><a href="${env}/profile">Hồ sơ cá nhân</a></li>
                            <li><a href="${env}/orders">Đơn hàng</a></li>
                            <li><a href="${env}/favourites">Yêu thích</a></li>
                            <li><a href="${env}/cart">Giỏ hàng</a></li>
                            <c:if test="${isAdmin}">
                                <li><a href="${env}/admin" class="is-highlight">Admin Suite</a></li>
                            </c:if>
                            <li class="logout-item">
                                <form action="${env}/logout" method="post" style="margin:0;">
                                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}" />
                                    <button type="submit" class="account-menu-link logout-btn">Đăng xuất</button>
                                </form>
                            </li>
                        </ul>
                    </div>
                </c:if>
            </div>
        </aside>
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

