<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<header class="av2-global-header">
    <div class="av2-header-left">
        <div class="av2-store-switcher" id="av2StoreSwitcher" title="Chuyển đổi chi nhánh / cửa hàng">
            <span class="av2-store-dot"></span>
            <span>Nike Direct Outlet</span>
            <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="m6 9 6 6 6-6"/></svg>
        </div>

        <button class="av2-cmd-search-btn" id="av2GlobalSearchBtn" type="button">
            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><circle cx="11" cy="11" r="8"/><path d="m21 21-4.3-4.3"/></svg>
            <span>Tìm kiếm sản phẩm, đơn hàng...</span>
            <span class="av2-kbd-shortcut">⌘K</span>
        </button>
    </div>

    <div class="av2-header-right">
        <a class="av2-icon-btn" href="${env}/admin/order/list" title="Xuất dữ liệu / Đồng bộ">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="7 10 12 15 17 10"/><line x1="12" y1="15" x2="12" y2="3"/></svg>
        </a>

        <div class="av2-icon-btn" id="av2NotificationBtn" title="3 thông báo mới">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M6 8a6 6 0 0 1 12 0c0 7 3 9 3 9H3s3-2 3-9"/><path d="M10.3 21a1.94 1.94 0 0 0 3.4 0"/></svg>
            <span class="av2-badge-dot-unread"></span>
        </div>

        <div class="av2-user-menu-btn" id="av2UserMenuBtn">
            <div class="av2-user-avatar">AD</div>
            <span style="font-size:0.82rem; font-weight:600; color:var(--av2-ink-950);">admin@nike.com</span>
            <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="m6 9 6 6 6-6"/></svg>
        </div>
    </div>
</header>
