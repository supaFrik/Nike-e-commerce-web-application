<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<aside class="av2-sidebar">
    <a class="av2-brand" href="${env}/admin">
        <img class="av2-brand-logo" src="${env}/images/admin/nike-icon-webpage.png" alt="Nike admin logo">
        <div class="av2-brand-text">
            <span class="av2-brand-title">NIKE DIRECT</span>
            <span class="av2-brand-sub">COMMAND CENTER</span>
        </div>
    </a>

    <div class="av2-nav-section">
        <div class="av2-nav-label">Core Operations</div>
        <a class="av2-nav-link ${param.activeNav == 'dashboard' ? 'is-active' : ''}" data-nav="dashboard" href="${env}/admin">
            <span>Dashboard</span>
        </a>
        <a class="av2-nav-link ${param.activeNav == 'orders' ? 'is-active' : ''}" data-nav="orders" href="${env}/admin/order/list">
            <span>Orders</span>
        </a>
        <a class="av2-nav-link ${param.activeNav == 'products' ? 'is-active' : ''}" data-nav="product-list" href="${env}/admin/product/list">
            <span>Inventory & Products</span>
        </a>
        <a class="av2-nav-link ${param.activeNav == 'categories' ? 'is-active' : ''}" data-nav="category-list" href="${env}/admin/category/list">
            <span>Categories</span>
        </a>
    </div>

    <div class="av2-nav-section">
        <div class="av2-nav-label">Growth & Community</div>
        <a class="av2-nav-link ${param.activeNav == 'coupons' ? 'is-active' : ''}" data-nav="coupons" href="${env}/admin/coupons">
            <span>Coupons & Promos</span>
        </a>
        <a class="av2-nav-link ${param.activeNav == 'users' ? 'is-active' : ''}" data-nav="users" href="${env}/admin/users">
            <span>Members & Customers</span>
        </a>
    </div>

    <div class="av2-nav-section" style="margin-top: auto;">
        <div class="av2-nav-label">Switch</div>
        <a class="av2-nav-link" href="${env}/" target="_blank">
            <span>View Storefront</span>
        </a>
    </div>
</aside>
