<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="adminPrincipalName" value="${pageContext.request.userPrincipal != null ? pageContext.request.userPrincipal.name : 'admin@nike.com'}" />

<header class="av2-global-header">
    <div class="av2-header-left">
        <!-- Sidebar Collapse / Mobile Sheet Trigger (Shadcn PanelLeft) -->
        <button class="av2-icon-btn" id="av2SidebarToggleBtn" type="button" aria-label="Đóng mở thanh điều hướng" title="Thu gọn / Mở rộng Sidebar (Ctrl+B)">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                <rect width="18" height="18" x="3" y="3" rx="2"/><path d="M9 3v18"/>
            </svg>
        </button>

        <span class="av2-header-sep" aria-hidden="true"></span>

        <!-- Workspace / Store Switcher -->
        <button class="av2-store-switcher" id="av2StoreSwitcher" type="button" title="Chi nhánh vận hành hiện tại">
            <span class="av2-store-dot"></span>
            <span class="av2-store-label">Nike Direct Outlet</span>
            <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                <path d="m7 15 5 5 5-5"/><path d="m7 9 5-5 5 5"/>
            </svg>
        </button>

        <!-- Official shadcn/ui Breadcrumb -->
        <c:if test="${not empty param.pageTitle}">
            <span class="av2-header-sep" aria-hidden="true"></span>
            <nav class="av2-breadcrumb" aria-label="breadcrumb">
                <ol class="av2-breadcrumb-list">
                    <li class="av2-breadcrumb-item">
                        <a class="av2-breadcrumb-link" href="${env}/admin">Admin</a>
                    </li>
                    <li class="av2-breadcrumb-sep" aria-hidden="true">
                        <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round"><path d="m9 18 6-6-6-6"/></svg>
                    </li>
                    <li class="av2-breadcrumb-item">
                        <span class="av2-breadcrumb-page" aria-current="page"><c:out value="${param.pageTitle}"/></span>
                    </li>
                </ol>
            </nav>
        </c:if>
    </div>

    <div class="av2-header-right">
        <!-- Command ⌘K Trigger -->
        <button class="av2-cmd-search-btn" id="av2GlobalSearchBtn" type="button">
            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                <circle cx="11" cy="11" r="8"/><path d="m21 21-4.3-4.3"/>
            </svg>
            <span>Tìm đơn, SKU, khách...</span>
            <kbd class="av2-kbd-shortcut">⌘K</kbd>
        </button>

        <!-- Light / Dark Theme Toggle -->
        <button class="av2-icon-btn" id="av2ThemeToggleBtn" type="button" aria-label="Chuyển giao diện Sáng / Tối" title="Chuyển chế độ Sáng / Tối">
            <svg class="av2-theme-icon-sun" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                <circle cx="12" cy="12" r="4"/><path d="M12 2v2"/><path d="M12 20v2"/><path d="m4.93 4.93 1.41 1.41"/><path d="m17.66 17.66 1.41 1.41"/><path d="M2 12h2"/><path d="M20 12h2"/><path d="m6.34 17.66-1.41 1.41"/><path d="m19.07 4.93-1.41 1.41"/>
            </svg>
            <svg class="av2-theme-icon-moon" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                <path d="M12 3a6 6 0 0 0 9 9 9 9 0 1 1-9-9Z"/>
            </svg>
        </button>

        <!-- Notifications Center (Shadcn Popover — Live DB + Read State) -->
        <div class="av2-notif-wrap" id="av2NotifWrap">
            <button class="av2-icon-btn" id="av2NotificationBtn" type="button"
                    aria-label="Thông báo vận hành" title="Thông báo hệ thống"
                    aria-haspopup="dialog" aria-expanded="false" aria-controls="av2NotifPopover">
                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                    <path d="M6 8a6 6 0 0 1 12 0c0 7 3 9 3 9H3s3-2 3-9"/><path d="M10.3 21a1.94 1.94 0 0 0 3.4 0"/>
                </svg>
                <span class="av2-notif-badge" id="av2NotifBadge" hidden>0</span>
            </button>

            <div class="av2-notif-popover" id="av2NotifPopover" role="dialog" aria-label="Trung tâm thông báo vận hành" hidden>
                <div class="av2-notif-header">
                    <div class="av2-notif-header-left">
                        <span class="av2-notif-title">Thông báo vận hành</span>
                        <span class="av2-badge av2-badge-neutral" id="av2NotifHeaderCount">0 mới</span>
                    </div>
                    <button type="button" class="av2-notif-markall" id="av2NotifMarkAllBtn">Đánh dấu đã đọc</button>
                </div>

                <div class="av2-notif-tabs" id="av2NotifTabs" role="tablist" aria-label="Lọc thông báo">
                    <button type="button" class="av2-notif-tab is-active" data-notif-filter="ALL" role="tab" aria-selected="true">Tất cả</button>
                    <button type="button" class="av2-notif-tab" data-notif-filter="UNREAD" role="tab" aria-selected="false">Chưa đọc</button>
                    <button type="button" class="av2-notif-tab" data-notif-filter="ORDER" role="tab" aria-selected="false">Đơn hàng</button>
                    <button type="button" class="av2-notif-tab" data-notif-filter="STOCK" role="tab" aria-selected="false">Kho hàng</button>
                    <button type="button" class="av2-notif-tab" data-notif-filter="HITL" role="tab" aria-selected="false">AI HITL</button>
                </div>

                <div class="av2-notif-list" id="av2NotifList">
                    <div class="av2-notif-empty">Đang tải thông báo...</div>
                </div>

                <div class="av2-notif-footer">
                    <a href="${env}/admin/order/list">Quản lý đơn hàng</a>
                    <a href="${env}/admin/ai/hitl">AI HITL Queue</a>
                </div>
            </div>
        </div>

        <span class="av2-header-sep" aria-hidden="true"></span>

        <!-- Official shadcn/ui User DropdownMenu -->
        <div class="av2-dropdown-wrap" id="av2UserDropdownWrap">
            <button class="av2-user-menu-btn" id="av2UserMenuBtn" type="button" aria-haspopup="menu" aria-expanded="false" title="Tài khoản quản trị">
                <span class="av2-user-avatar">ND</span>
                <span class="av2-user-email"><c:out value="${adminPrincipalName}"/></span>
                <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" aria-hidden="true"><path d="m6 9 6 6 6-6"/></svg>
            </button>

            <div class="av2-dropdown-menu" id="av2UserDropdownMenu" role="menu" aria-labelledby="av2UserMenuBtn">
                <div class="av2-dropdown-label">
                    <div style="font-weight:600; color:var(--av2-ink-950);">Nike Direct Admin</div>
                    <div style="font-size:0.72rem; color:var(--av2-ink-500);"><c:out value="${adminPrincipalName}"/></div>
                </div>
                <div class="av2-dropdown-sep"></div>
                <a class="av2-dropdown-item" role="menuitem" href="${env}/admin/users">
                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75"><path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/></svg>
                    <span>Khách hàng &amp; Phân quyền</span>
                </a>
                <a class="av2-dropdown-item" role="menuitem" href="${env}/admin/ai/kpis">
                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75"><path d="M3 3v18h18"/><path d="m19 9-5 5-4-4-3 3"/></svg>
                    <span>AI KPIs &amp; Eval</span>
                </a>
                <button class="av2-dropdown-item" role="menuitem" type="button" id="av2DropdownThemeToggle">
                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75"><path d="M12 3a6 6 0 0 0 9 9 9 9 0 1 1-9-9Z"/></svg>
                    <span>Đổi giao diện Sáng / Tối</span>
                </button>
                <a class="av2-dropdown-item" role="menuitem" href="${env}/" target="_blank" rel="noopener">
                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75"><path d="M7 17 17 7"/><path d="M7 7h10v10"/></svg>
                    <span>Mở Storefront</span>
                </a>
                <div class="av2-dropdown-sep"></div>
                <form action="${env}/logout" method="post" style="margin:0;">
                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}" />
                    <button class="av2-dropdown-item is-destructive" role="menuitem" type="submit">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75"><path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/><polyline points="16 17 21 12 16 7"/><line x1="21" y1="12" x2="9" y2="12"/></svg>
                        <span>Đăng xuất</span>
                    </button>
                </form>
            </div>
        </div>
    </div>
</header>
