<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="activeNav" value="${param.activeNav}" />
<c:set var="isEcommerceOpen" value="${empty activeNav or activeNav == 'dashboard' or activeNav == 'orders' or activeNav == 'products' or activeNav == 'categories'}" />
<c:set var="isGrowthOpen" value="${activeNav == 'coupons' or activeNav == 'users'}" />
<c:set var="isAiOpen" value="${activeNav == 'ai-hitl' or activeNav == 'ai-kpis' or activeNav == 'ai-settings'}" />

<div class="av2-sidebar-backdrop" id="av2SidebarBackdrop" aria-hidden="true"></div>

<aside class="av2-sidebar" id="av2Sidebar" aria-label="Điều hướng quản trị Nike Direct">
    <!-- Brand Switcher Header -->
    <a class="av2-brand" href="${env}/admin" title="Nike Direct Command Center">
        <span class="av2-brand-mark">
            <img class="av2-brand-logo" src="${env}/images/admin/nike-icon-webpage.png" alt="Nike Direct">
        </span>
        <span class="av2-brand-text">
            <span class="av2-brand-title">NIKE DIRECT</span>
            <span class="av2-brand-sub">E-Commerce Suite</span>
        </span>
    </a>

    <!-- Sidebar Quick Command Search (Shadcn ⌘K) -->
    <button class="av2-sidebar-search" id="av2SidebarSearchBtn" type="button" title="Tìm kiếm nhanh (Ctrl+K)">
        <svg class="av2-nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
            <circle cx="11" cy="11" r="8"/><path d="m21 21-4.3-4.3"/>
        </svg>
        <span class="av2-sidebar-search-label">Tìm nhanh...</span>
        <kbd class="av2-kbd-shortcut">⌘K</kbd>
    </button>

    <div class="av2-nav-scroll">
        <!-- Group 1: Dashboards & E-Commerce (Collapsible with left hairline guide) -->
        <div class="av2-nav-section">
            <div class="av2-nav-label">Vận hành</div>

            <a class="av2-nav-link ${activeNav == 'dashboard' ? 'is-active' : ''}" data-nav="dashboard" href="${env}/admin" title="Tổng quan E-Commerce">
                <svg class="av2-nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                    <rect width="7" height="9" x="3" y="3" rx="1"/><rect width="7" height="5" x="14" y="3" rx="1"/><rect width="7" height="9" x="14" y="12" rx="1"/><rect width="7" height="5" x="3" y="16" rx="1"/>
                </svg>
                <span class="av2-nav-text">Tổng quan</span>
            </a>

            <div class="av2-nav-group" data-nav-group="ecommerce" data-open="${isEcommerceOpen ? 'true' : 'true'}">
                <button class="av2-nav-group-btn" type="button" data-nav-group-toggle aria-expanded="true" title="E-Commerce">
                    <span class="av2-nav-group-left">
                        <svg class="av2-nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <path d="M6 2 3 6v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V6l-3-4Z"/><path d="M3 6h18"/><path d="M16 10a4 4 0 0 1-8 0"/>
                        </svg>
                        <span class="av2-nav-text">Thương mại điện tử</span>
                    </span>
                    <svg class="av2-nav-chevron" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                        <path d="m9 18 6-6-6-6"/>
                    </svg>
                </button>
                <div class="av2-nav-submenu">
                    <a class="av2-nav-link ${activeNav == 'orders' ? 'is-active' : ''}" data-nav="orders" href="${env}/admin/order/list">
                        <span class="av2-nav-text">Đơn hàng</span>
                    </a>
                    <a class="av2-nav-link ${activeNav == 'products' ? 'is-active' : ''}" data-nav="product-list" href="${env}/admin/product/list">
                        <span class="av2-nav-text">Danh sách sản phẩm</span>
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

        <!-- Group 2: Growth & Customer 360 -->
        <div class="av2-nav-section">
            <div class="av2-nav-label">Tăng trưởng &amp; Khách hàng</div>

            <a class="av2-nav-link ${activeNav == 'coupons' ? 'is-active' : ''}" data-nav="coupons" href="${env}/admin/coupons" title="Mã giảm giá & Khuyến mãi">
                <svg class="av2-nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                    <path d="M2 9a3 3 0 0 1 0 6v2a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2v-2a3 3 0 0 1 0-6V7a2 2 0 0 0-2-2H4a2 2 0 0 0-2 2Z"/><path d="M13 5v2"/><path d="M13 17v2"/><path d="M13 11v2"/>
                </svg>
                <span class="av2-nav-text">Mã ưu đãi</span>
            </a>

            <a class="av2-nav-link ${activeNav == 'users' ? 'is-active' : ''}" data-nav="users" href="${env}/admin/users" title="Khách hàng & Thành viên">
                <svg class="av2-nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                    <path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M22 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/>
                </svg>
                <span class="av2-nav-text">Khách hàng 360</span>
            </a>
        </div>

        <!-- Group 3: AI Agent Platform -->
        <div class="av2-nav-section">
            <div class="av2-nav-label">AI Agent Suite</div>

            <a class="av2-nav-link ${activeNav == 'ai-hitl' ? 'is-active' : ''}" data-nav="ai-hitl" href="${env}/admin/ai/hitl" title="Hàng đợi phê duyệt AI HITL">
                <svg class="av2-nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                    <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10"/><path d="m9 12 2 2 4-4"/>
                </svg>
                <span class="av2-nav-text">AI HITL Queue</span>
                <span class="av2-nav-pill-new">New</span>
            </a>

            <a class="av2-nav-link ${activeNav == 'ai-kpis' ? 'is-active' : ''}" data-nav="ai-kpis" href="${env}/admin/ai/kpis" title="Chỉ số vận hành AI & CSAT">
                <svg class="av2-nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                    <path d="M3 3v18h18"/><path d="m19 9-5 5-4-4-3 3"/>
                </svg>
                <span class="av2-nav-text">AI KPIs &amp; Eval</span>
            </a>

            <a class="av2-nav-link ${activeNav == 'ai-settings' ? 'is-active' : ''}" data-nav="ai-settings" href="${env}/admin/ai/settings" title="Cấu hình AI Copilot &amp; Storefront">
                <svg class="av2-nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                    <path d="M12.22 2h-.44a2 2 0 0 0-2 2v.18a2 2 0 0 1-1 1.73l-.43.25a2 2 0 0 1-2 0l-.15-.08a2 2 0 0 0-2.73.73l-.22.38a2 2 0 0 0 .73 2.73l.15.1a2 2 0 0 1 1 1.72v.51a2 2 0 0 1-1 1.74l-.15.09a2 2 0 0 0-.73 2.73l.22.38a2 2 0 0 0 2.73.73l.15-.08a2 2 0 0 1 2 0l.43.25a2 2 0 0 1 1 1.73V20a2 2 0 0 0 2 2h.44a2 2 0 0 0 2-2v-.18a2 2 0 0 1 1-1.73l.43-.25a2 2 0 0 1 2 0l.15.08a2 2 0 0 0 2.73-.73l.22-.39a2 2 0 0 0-.73-2.73l-.15-.08a2 2 0 0 1-1-1.74v-.5a2 2 0 0 1 1-1.74l.15-.09a2 2 0 0 0 .73-2.73l-.22-.38a2 2 0 0 0-2.73-.73l-.15.08a2 2 0 0 1-2 0l-.43-.25a2 2 0 0 1-1-1.73V4a2 2 0 0 0-2-2z"/><circle cx="12" cy="12" r="3"/>
                </svg>
                <span class="av2-nav-text">AI Copilot</span>
            </a>
        </div>
    </div>

    <!-- Bottom Storefront CTA (Hidden in collapsed icon rail) -->
    <div class="av2-sidebar-footer-card">
        <div style="display:flex; align-items:center; justify-content:space-between;">
            <span style="font-size:0.78rem; font-weight:600; color:var(--av2-ink-950);">Nike VN Store</span>
            <span class="av2-badge av2-badge-success" style="height:20px; font-size:0.68rem;">Live</span>
        </div>
        <a class="av2-btn av2-btn-primary av2-btn-sm" href="${env}/" target="_blank" rel="noopener" style="width:100%;">
            <span>Mở Storefront</span>
            <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M7 17 17 7"/><path d="M7 7h10v10"/></svg>
        </a>
    </div>
</aside>
