<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="activeNav" value="${param.activeNav}" />
<c:set var="isEcommerceOpen" value="${empty activeNav or activeNav == 'dashboard' or activeNav == 'orders' or activeNav == 'products' or activeNav == 'categories'}" />
<c:set var="isGrowthOpen" value="${activeNav == 'coupons' or activeNav == 'users' or activeNav == 'contacts'}" />
<c:set var="isAiOpen" value="${activeNav == 'ai-hitl' or activeNav == 'ai-kpis' or activeNav == 'ai-settings'}" />

<div class="av2-sidebar-backdrop" id="av2SidebarBackdrop" aria-hidden="true"></div>

<aside class="av2-sidebar" id="av2Sidebar" aria-label="Điều hướng quản trị Nike Direct">
    <!-- Brand Header -->
    <a class="av2-brand" href="${env}/admin" title="Nike Direct Vận hành">
        <span class="av2-brand-mark">
            <img class="av2-brand-logo" src="${env}/images/admin/nike-icon-webpage.png" alt="Nike Direct">
        </span>
        <span class="av2-brand-text">
            <span class="av2-brand-title">Nike Direct</span>
            <span class="av2-brand-sub">Vận hành nội bộ</span>
        </span>
    </a>

    <div class="av2-nav-scroll">
        <!-- Group 1: Operations -->
        <div class="av2-nav-section">
            <div class="av2-nav-label">Vận hành</div>

            <a class="av2-nav-link ${activeNav == 'dashboard' ? 'is-active' : ''}" data-nav="dashboard" href="${env}/admin" title="Tổng quan">
                <svg class="av2-nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                    <rect width="7" height="9" x="3" y="3" rx="1"/><rect width="7" height="5" x="14" y="3" rx="1"/><rect width="7" height="9" x="14" y="12" rx="1"/><rect width="7" height="5" x="3" y="16" rx="1"/>
                </svg>
                <span class="av2-nav-text">Tổng quan</span>
            </a>

            <div class="av2-nav-group" data-nav-group="ecommerce" data-open="${isEcommerceOpen ? 'true' : 'true'}">
                <button class="av2-nav-group-btn" type="button" data-nav-group-toggle aria-expanded="true" title="Thương mại điện tử">
                    <span class="av2-nav-group-left">
                        <svg class="av2-nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <path d="M6 2 3 6v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V6l-3-4Z"/><path d="M3 6h18"/><path d="M16 10a4 4 0 0 1-8 0"/>
                        </svg>
                        <span class="av2-nav-text">Cửa hàng</span>
                    </span>
                    <svg class="av2-nav-chevron" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                        <path d="m9 18 6-6-6-6"/>
                    </svg>
                </button>
                <div class="av2-nav-submenu">
                    <a class="av2-nav-link ${activeNav == 'orders' ? 'is-active' : ''}" data-nav="orders" href="${env}/admin/order/list">
                        <span class="av2-nav-text">Đơn hàng</span>
                    </a>
                    <a class="av2-nav-link ${activeNav == 'products' ? 'is-active' : ''}" data-nav="product-list" href="${env}/admin/product/list">
                        <span class="av2-nav-text">Sản phẩm &amp; Kho</span>
                    </a>
                    <a class="av2-nav-link ${activeNav == 'product-add' ? 'is-active' : ''}" data-nav="product-add" href="${env}/admin/product/add">
                        <span class="av2-nav-text">Thêm sản phẩm</span>
                    </a>
                    <a class="av2-nav-link ${activeNav == 'categories' ? 'is-active' : ''}" data-nav="category-list" href="${env}/admin/category/list">
                        <span class="av2-nav-text">Danh mục</span>
                    </a>
                </div>
            </div>
        </div>

        <!-- Group 2: Customers & Promotions -->
        <div class="av2-nav-section">
            <div class="av2-nav-label">Khách hàng &amp; Ưu đãi</div>

            <a class="av2-nav-link ${activeNav == 'coupons' ? 'is-active' : ''}" data-nav="coupons" href="${env}/admin/coupons" title="Mã ưu đãi">
                <svg class="av2-nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                    <path d="M2 9a3 3 0 0 1 0 6v2a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2v-2a3 3 0 0 1 0-6V7a2 2 0 0 0-2-2H4a2 2 0 0 0-2 2Z"/><path d="M13 5v2"/><path d="M13 17v2"/><path d="M13 11v2"/>
                </svg>
                <span class="av2-nav-text">Mã ưu đãi</span>
            </a>

            <a class="av2-nav-link ${activeNav == 'users' ? 'is-active' : ''}" data-nav="users" href="${env}/admin/users" title="Khách hàng">
                <svg class="av2-nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                    <path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M22 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/>
                </svg>
                <span class="av2-nav-text">Khách hàng</span>
            </a>

            <a class="av2-nav-link ${activeNav == 'contacts' ? 'is-active' : ''}" data-nav="contacts" href="${env}/admin/contacts" title="Hỗ trợ & Liên hệ">
                <svg class="av2-nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                    <path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"/>
                </svg>
                <span class="av2-nav-text">Hỗ trợ &amp; Liên hệ</span>
            </a>
        </div>

        <!-- Group 3: AI Assistant -->
        <div class="av2-nav-section">
            <div class="av2-nav-label">Trợ lý AI</div>

            <a class="av2-nav-link ${activeNav == 'ai-hitl' ? 'is-active' : ''}" data-nav="ai-hitl" href="${env}/admin/ai/hitl" title="Hàng đợi phê duyệt AI">
                <svg class="av2-nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                    <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10"/><path d="m9 12 2 2 4-4"/>
                </svg>
                <span class="av2-nav-text">Hàng đợi duyệt AI</span>
            </a>

            <a class="av2-nav-link ${activeNav == 'ai-kpis' ? 'is-active' : ''}" data-nav="ai-kpis" href="${env}/admin/ai/kpis" title="Chỉ số vận hành AI">
                <svg class="av2-nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                    <path d="M3 3v18h18"/><path d="m19 9-5 5-4-4-3 3"/>
                </svg>
                <span class="av2-nav-text">Chỉ số AI</span>
            </a>

            <a class="av2-nav-link ${activeNav == 'ai-settings' ? 'is-active' : ''}" data-nav="ai-settings" href="${env}/admin/ai/settings" title="Cấu hình trợ lý AI">
                <svg class="av2-nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                    <path d="M12.22 2h-.44a2 2 0 0 0-2 2v.18a2 2 0 0 1-1 1.73l-.43.25a2 2 0 0 1-2 0l-.15-.08a2 2 0 0 0-2.73.73l-.22.38a2 2 0 0 0 .73 2.73l.15.1a2 2 0 0 1 1 1.72v.51a2 2 0 0 1-1 1.74l-.15.09a2 2 0 0 0-.73 2.73l.22.38a2 2 0 0 0 2.73.73l.15-.08a2 2 0 0 1 2 0l.43.25a2 2 0 0 1 1 1.73V20a2 2 0 0 0 2 2h.44a2 2 0 0 0 2-2v-.18a2 2 0 0 1 1-1.73l.43-.25a2 2 0 0 1 2 0l.15.08a2 2 0 0 0 2.73-.73l.22-.39a2 2 0 0 0-.73-2.73l-.15-.08a2 2 0 0 1-1-1.74v-.5a2 2 0 0 1 1-1.74l.15-.09a2 2 0 0 0 .73-2.73l-.22-.38a2 2 0 0 0-2.73-.73l-.15.08a2 2 0 0 1-2 0l-.43-.25a2 2 0 0 1-1-1.73V4a2 2 0 0 0-2-2z"/><circle cx="12" cy="12" r="3"/>
                </svg>
                <span class="av2-nav-text">Cấu hình AI</span>
            </a>
        </div>
    </div>

    <!-- Quiet Storefront Link -->
    <div class="av2-sidebar-footer-card">
        <a class="av2-nav-link" href="${env}/" target="_blank" rel="noopener" title="Mở cửa hàng Nike VN trong tab mới">
            <svg class="av2-nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                <path d="M15 3h6v6"/><path d="M10 14 21 3"/><path d="M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6"/>
            </svg>
            <span class="av2-nav-text">Mở cửa hàng</span>
        </a>
    </div>
</aside>
