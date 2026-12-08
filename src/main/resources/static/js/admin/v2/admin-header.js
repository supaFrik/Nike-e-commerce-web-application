/**
 * NIKE DIRECT ADMIN V2 — SHADCN INSET HEADER, SIDEBAR, THEME & COMMAND PALETTE (admin-header.js)
 * Zero emojis, uniform 1.75px SVG iconography, desktop/tablet rail collapse + mobile Sheet
 */
(function () {
  "use strict";

  function toggleSidebar() {
    const html = document.documentElement;
    const isMobile = window.innerWidth < 768;
    const isTablet = window.innerWidth >= 768 && window.innerWidth < 1024;

    if (isMobile) {
      const open = html.getAttribute("data-sidebar-mobile") === "open";
      html.setAttribute("data-sidebar-mobile", open ? "closed" : "open");
      return;
    }

    if (isTablet) {
      const expanded = html.getAttribute("data-sidebar-tablet") === "expanded";
      html.setAttribute("data-sidebar-tablet", expanded ? "collapsed" : "expanded");
      return;
    }

    const collapsed = html.getAttribute("data-sidebar") === "collapsed";
    const next = collapsed ? "expanded" : "collapsed";
    html.setAttribute("data-sidebar", next);
    try {
      localStorage.setItem("av2-sidebar", next);
    } catch (e) {}
  }

  function closeMobileSidebar() {
    document.documentElement.setAttribute("data-sidebar-mobile", "closed");
  }

  function toggleTheme() {
    const html = document.documentElement;
    const current = html.getAttribute("data-theme") === "dark" ? "dark" : "light";
    const next = current === "dark" ? "light" : "dark";
    html.setAttribute("data-theme", next);
    try {
      localStorage.setItem("av2-theme", next);
    } catch (e) {}
    window.dispatchEvent(new CustomEvent("av2:themechange", { detail: { theme: next } }));
  }

  function initHeaderAndShell() {
    // 1. Sidebar Collapse / Mobile Sheet Trigger + Backdrop + Collapsible Submenus
    const sidebarBtn = document.getElementById("av2SidebarToggleBtn");
    const backdrop = document.getElementById("av2SidebarBackdrop");
    sidebarBtn?.addEventListener("click", toggleSidebar);
    backdrop?.addEventListener("click", closeMobileSidebar);

    document.querySelectorAll("[data-nav-group-toggle]").forEach((btn) => {
      btn.addEventListener("click", () => {
        const group = btn.closest(".av2-nav-group");
        if (!group) return;
        const isOpen = group.getAttribute("data-open") === "true";
        group.setAttribute("data-open", isOpen ? "false" : "true");
        btn.setAttribute("aria-expanded", isOpen ? "false" : "true");
      });
    });

    // 2. Light / Dark Theme Toggle
    const themeBtn = document.getElementById("av2ThemeToggleBtn");
    themeBtn?.addEventListener("click", toggleTheme);

    // 3. Store switcher
    const switcher = document.getElementById("av2StoreSwitcher");
    switcher?.addEventListener("click", () => {
      if (window.AdminToast) {
        AdminToast.info("Chi nhánh vận hành: Nike Direct Outlet (Việt Nam)");
      }
    });

    // 4. Live Admin Notification Center (Shadcn Popover + 30s visibility-aware polling)
    const notifBtn = document.getElementById("av2NotificationBtn");
    const notifPopover = document.getElementById("av2NotifPopover");
    const notifBadge = document.getElementById("av2NotifBadge");
    const notifHeaderCount = document.getElementById("av2NotifHeaderCount");
    const notifList = document.getElementById("av2NotifList");
    const notifTabs = document.getElementById("av2NotifTabs");
    const notifMarkAllBtn = document.getElementById("av2NotifMarkAllBtn");
    const notifCtx = window.AdminApi ? window.AdminApi.ctx() : "";
    let notifActiveFilter = "ALL";

    function updateNotifBadge(count) {
      const n = Math.max(0, Number(count) || 0);
      if (notifBadge) {
        if (n > 0) {
          notifBadge.textContent = n > 99 ? "99+" : String(n);
          notifBadge.hidden = false;
        } else {
          notifBadge.textContent = "0";
          notifBadge.hidden = true;
        }
      }
      if (notifHeaderCount) {
        notifHeaderCount.textContent = `${n} mới`;
      }
    }

    function escapeNotifHtml(val) {
      if (window.AdminApi && typeof window.AdminApi.escapeHtml === "function") {
        return window.AdminApi.escapeHtml(val);
      }
      return String(val ?? "")
        .replace(/&/g, "&amp;")
        .replace(/</g, "&lt;")
        .replace(/>/g, "&gt;")
        .replace(/"/g, "&quot;");
    }

    function notifIconSvg(category) {
      if (category === "ORDER") {
        return '<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M6 2 3 6v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V6l-3-4Z"/><path d="M3 6h18"/></svg>';
      }
      if (category === "STOCK") {
        return '<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="m7.5 4.27 9 5.15"/><path d="M21 8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16Z"/></svg>';
      }
      if (category === "HITL") {
        return '<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10"/><path d="m9 12 2 2 4-4"/></svg>';
      }
      return '<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="10"/><line x1="12" y1="8" x2="12" y2="12"/><line x1="12" y1="16" x2="12.01" y2="16"/></svg>';
    }

    async function fetchNotifUnreadCount() {
      if (!notifBtn || document.hidden) return;
      try {
        const res = await fetch(`${notifCtx}/admin/api/notifications/unread-count`, {
          headers: { Accept: "application/json" },
          credentials: "same-origin"
        });
        if (!res.ok) return;
        const data = await res.json();
        updateNotifBadge(data.unreadCount);
      } catch (_) {
        // Silent fail during background poll
      }
    }

    async function loadNotifFeed(filter) {
      if (!notifList) return;
      notifList.innerHTML = '<div class="av2-notif-empty">Đang tải thông báo...</div>';
      try {
        const res = await fetch(`${notifCtx}/admin/api/notifications?filter=${encodeURIComponent(filter)}&limit=30`, {
          headers: { Accept: "application/json" },
          credentials: "same-origin"
        });
        if (!res.ok) throw new Error(`HTTP ${res.status}`);
        const data = await res.json();
        updateNotifBadge(data.unreadCount);
        const items = Array.isArray(data.items) ? data.items : [];
        if (!items.length) {
          notifList.innerHTML = '<div class="av2-notif-empty">Không có thông báo nào trong mục này.</div>';
          return;
        }
        notifList.innerHTML = items.map((item) => {
          const sevClass = item.severity === "DANGER" ? "sev-danger" : (item.severity === "WARN" ? "sev-warn" : "");
          const href = item.targetUrl ? `${notifCtx}${item.targetUrl}` : "#";
          return `
            <a class="av2-notif-item ${item.read ? "is-read" : "is-unread"}"
               href="${escapeNotifHtml(href)}"
               data-notif-id="${item.id}"
               data-notif-read="${item.read ? "true" : "false"}">
              <span class="av2-notif-icon ${sevClass}" aria-hidden="true">${notifIconSvg(item.category)}</span>
              <div class="av2-notif-body">
                <div class="av2-notif-item-title">${escapeNotifHtml(item.title)}</div>
                <div class="av2-notif-item-msg">${escapeNotifHtml(item.message)}</div>
                <div class="av2-notif-item-meta">${escapeNotifHtml(item.relativeTime || item.createdAtLabel || "")}</div>
              </div>
              ${item.read ? "" : '<span class="av2-notif-unread-dot" aria-label="Chưa đọc"></span>'}
            </a>
          `;
        }).join("");
      } catch (err) {
        notifList.innerHTML = '<div class="av2-notif-empty">Không thể tải thông báo vận hành.</div>';
      }
    }

    function closeNotifPopover() {
      if (notifPopover) notifPopover.hidden = true;
      notifBtn?.setAttribute("aria-expanded", "false");
    }

    function openNotifPopover() {
      closeUserMenu();
      if (notifPopover) notifPopover.hidden = false;
      notifBtn?.setAttribute("aria-expanded", "true");
      loadNotifFeed(notifActiveFilter);
    }

    notifBtn?.addEventListener("click", (e) => {
      e.stopPropagation();
      if (notifPopover && notifPopover.hidden) {
        openNotifPopover();
      } else {
        closeNotifPopover();
      }
    });

    notifTabs?.addEventListener("click", (e) => {
      const tab = e.target.closest("[data-notif-filter]");
      if (!tab) return;
      notifActiveFilter = tab.dataset.notifFilter || "ALL";
      notifTabs.querySelectorAll("[data-notif-filter]").forEach((t) => {
        const active = t === tab;
        t.classList.toggle("is-active", active);
        t.setAttribute("aria-selected", String(active));
      });
      loadNotifFeed(notifActiveFilter);
    });

    notifList?.addEventListener("click", async (e) => {
      const itemEl = e.target.closest("[data-notif-id]");
      if (!itemEl) return;
      const id = itemEl.dataset.notifId;
      const isRead = itemEl.dataset.notifRead === "true";
      const href = itemEl.getAttribute("href");
      if (!isRead && id) {
        e.preventDefault();
        try {
          const csrf = window.AdminApi && typeof window.AdminApi.csrfHeaders === "function"
            ? window.AdminApi.csrfHeaders() : {};
          await fetch(`${notifCtx}/admin/api/notifications/${id}/read`, {
            method: "PATCH",
            headers: { Accept: "application/json", ...csrf },
            credentials: "same-origin"
          });
        } catch (_) {}
        if (href && href !== "#") {
          window.location.href = href;
        } else {
          loadNotifFeed(notifActiveFilter);
        }
      }
    });

    notifMarkAllBtn?.addEventListener("click", async () => {
      try {
        const csrf = window.AdminApi && typeof window.AdminApi.csrfHeaders === "function"
          ? window.AdminApi.csrfHeaders() : {};
        const res = await fetch(`${notifCtx}/admin/api/notifications/mark-all-read`, {
          method: "POST",
          headers: { Accept: "application/json", ...csrf },
          credentials: "same-origin"
        });
        if (!res.ok) throw new Error(`HTTP ${res.status}`);
        updateNotifBadge(0);
        await loadNotifFeed(notifActiveFilter);
        if (window.AdminToast) {
          AdminToast.success("Đã đánh dấu tất cả thông báo là đã đọc.");
        }
      } catch (_) {
        if (window.AdminToast) {
          AdminToast.error("Không thể đánh dấu đã đọc.");
        }
      }
    });

    if (notifBtn) {
      fetchNotifUnreadCount();
      window.setInterval(fetchNotifUnreadCount, 30000);
      document.addEventListener("visibilitychange", () => {
        if (!document.hidden) fetchNotifUnreadCount();
      });
    }

    // 5. Official Shadcn User DropdownMenu
    const userBtn = document.getElementById("av2UserMenuBtn");
    const userMenu = document.getElementById("av2UserDropdownMenu");
    const dropdownThemeBtn = document.getElementById("av2DropdownThemeToggle");

    function closeUserMenu() {
      userMenu?.classList.remove("is-open");
      userBtn?.setAttribute("aria-expanded", "false");
    }

    userBtn?.addEventListener("click", (e) => {
      e.stopPropagation();
      const willOpen = !userMenu?.classList.contains("is-open");
      if (willOpen) {
        userMenu?.classList.add("is-open");
        userBtn.setAttribute("aria-expanded", "true");
      } else {
        closeUserMenu();
      }
    });

    dropdownThemeBtn?.addEventListener("click", () => {
      toggleTheme();
      closeUserMenu();
    });

    document.addEventListener("click", (e) => {
      if (userMenu?.classList.contains("is-open") && !e.target.closest("#av2UserDropdownWrap")) {
        closeUserMenu();
      }
      if (notifPopover && !notifPopover.hidden && !e.target.closest("#av2NotifWrap")) {
        closeNotifPopover();
      }
    });

    // 6. Global ⌘K / Ctrl+K Command Palette Modal (Pure SVG icons, zero emojis)
    const searchBtn = document.getElementById("av2GlobalSearchBtn");
    const sidebarSearchBtn = document.getElementById("av2SidebarSearchBtn");
    let paletteEl = document.getElementById("av2CmdPalette");
    const ctx = window.AdminApi ? window.AdminApi.ctx() : "";

    if (!paletteEl) {
      paletteEl = document.createElement("div");
      paletteEl.id = "av2CmdPalette";
      paletteEl.className = "av2-cmd-palette-backdrop";
      paletteEl.innerHTML = `
        <div class="av2-cmd-palette-dialog" role="dialog" aria-modal="true" aria-label="Tìm kiếm điều hướng nhanh">
          <div class="av2-cmd-input-wrap">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" style="color:var(--av2-ink-500);"><circle cx="11" cy="11" r="8"/><path d="m21 21-4.3-4.3"/></svg>
            <input class="av2-cmd-input" id="av2CmdInput" type="text" placeholder="Nhập mã đơn (#1024), tên giày, hoặc chọn trang..." autocomplete="off">
            <kbd class="av2-kbd-shortcut" style="cursor:pointer;" id="av2CmdClose">ESC</kbd>
          </div>
          <div class="av2-cmd-list" id="av2CmdList">
            <div class="av2-cmd-group-title">Thương mại điện tử</div>
            <a class="av2-cmd-item" href="${ctx}/admin">
              <span class="av2-cmd-item-left">
                <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75"><rect width="7" height="9" x="3" y="3" rx="1"/><rect width="7" height="5" x="14" y="3" rx="1"/><rect width="7" height="9" x="14" y="12" rx="1"/><rect width="7" height="5" x="3" y="16" rx="1"/></svg>
                <span>Tổng quan E-Commerce Dashboard</span>
              </span>
              <span class="av2-kbd-shortcut">G D</span>
            </a>
            <a class="av2-cmd-item" href="${ctx}/admin/order/list">
              <span class="av2-cmd-item-left">
                <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75"><path d="M6 2 3 6v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V6l-3-4Z"/><path d="M3 6h18"/></svg>
                <span>Danh sách Đơn hàng</span>
              </span>
              <span class="av2-kbd-shortcut">G O</span>
            </a>
            <a class="av2-cmd-item" href="${ctx}/admin/product/list">
              <span class="av2-cmd-item-left">
                <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75"><path d="m7.5 4.27 9 5.15"/><path d="M21 8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16Z"/><path d="m3.3 7 8.7 5 8.7-5"/><path d="M12 22V12"/></svg>
                <span>Kho hàng &amp; Biến thể Sản phẩm</span>
              </span>
              <span class="av2-kbd-shortcut">G P</span>
            </a>
            <a class="av2-cmd-item" href="${ctx}/admin/product/add">
              <span class="av2-cmd-item-left">
                <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75"><path d="M5 12h14"/><path d="M12 5v14"/></svg>
                <span>Thêm sản phẩm mới</span>
              </span>
              <span class="av2-kbd-shortcut">N P</span>
            </a>
            <a class="av2-cmd-item" href="${ctx}/admin/category/list">
              <span class="av2-cmd-item-left">
                <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75"><path d="M3 7V5c0-1.1.9-2 2-2h2"/><path d="M17 3h2c1.1 0 2 .9 2 2v2"/><path d="M21 17v2c0 1.1-.9 2-2 2h-2"/><path d="M7 21H5c-1.1 0-2-.9-2-2v-2"/></svg>
                <span>Danh mục Catalog</span>
              </span>
              <span class="av2-kbd-shortcut">G C</span>
            </a>
            <div class="av2-cmd-group-title">Tăng trưởng &amp; AI Suite</div>
            <a class="av2-cmd-item" href="${ctx}/admin/users">
              <span class="av2-cmd-item-left">
                <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75"><path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/></svg>
                <span>Khách hàng 360 &amp; Phân quyền</span>
              </span>
              <span class="av2-kbd-shortcut">G U</span>
            </a>
            <a class="av2-cmd-item" href="${ctx}/admin/coupons">
              <span class="av2-cmd-item-left">
                <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75"><path d="M2 9a3 3 0 0 1 0 6v2a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2v-2a3 3 0 0 1 0-6V7a2 2 0 0 0-2-2H4a2 2 0 0 0-2 2Z"/></svg>
                <span>Mã giảm giá &amp; Khuyến mãi</span>
              </span>
              <span class="av2-kbd-shortcut">G M</span>
            </a>
            <a class="av2-cmd-item" href="${ctx}/admin/ai/hitl">
              <span class="av2-cmd-item-left">
                <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10"/><path d="m9 12 2 2 4-4"/></svg>
                <span>AI HITL Approval Queue</span>
              </span>
              <span class="av2-kbd-shortcut">G H</span>
            </a>
            <a class="av2-cmd-item" href="${ctx}/admin/ai/kpis">
              <span class="av2-cmd-item-left">
                <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75"><path d="M3 3v18h18"/><path d="m19 9-5 5-4-4-3 3"/></svg>
                <span>AI KPIs &amp; Feedback Eval</span>
              </span>
              <span class="av2-kbd-shortcut">G K</span>
            </a>
          </div>
        </div>
      `;
      document.body.appendChild(paletteEl);

      paletteEl.addEventListener("click", (e) => {
        if (e.target === paletteEl) closePalette();
      });

      paletteEl.querySelector("#av2CmdClose")?.addEventListener("click", closePalette);

      const cmdList = paletteEl.querySelector("#av2CmdList");
      const emptyEl = document.createElement("div");
      emptyEl.className = "av2-cmd-empty";
      emptyEl.id = "av2CmdEmpty";
      emptyEl.hidden = true;
      emptyEl.textContent = "Không tìm thấy kết quả phù hợp. Nhấn Enter để tìm trong Kho sản phẩm.";
      cmdList?.appendChild(emptyEl);

      let selectedIndex = -1;
      function visibleItems() {
        return Array.from(paletteEl.querySelectorAll(".av2-cmd-item")).filter((el) => el.style.display !== "none");
      }
      function updateSelected(nextIdx) {
        const items = visibleItems();
        items.forEach((el) => el.classList.remove("is-selected"));
        if (!items.length) {
          selectedIndex = -1;
          return;
        }
        selectedIndex = ((nextIdx % items.length) + items.length) % items.length;
        items[selectedIndex].classList.add("is-selected");
        items[selectedIndex].scrollIntoView({ block: "nearest" });
      }

      const input = paletteEl.querySelector("#av2CmdInput");
      input?.addEventListener("input", () => {
        const q = input.value.trim().toLowerCase();
        let matchCount = 0;
        paletteEl.querySelectorAll(".av2-cmd-item").forEach((item) => {
          const match = !q || item.textContent.toLowerCase().includes(q);
          item.style.display = match ? "" : "none";
          item.classList.remove("is-selected");
          if (match) matchCount++;
        });
        emptyEl.hidden = matchCount > 0;
        selectedIndex = matchCount > 0 ? 0 : -1;
        if (selectedIndex === 0) visibleItems()[0]?.classList.add("is-selected");
      });

      input?.addEventListener("keydown", (e) => {
        if (e.key === "ArrowDown") {
          e.preventDefault();
          updateSelected(selectedIndex + 1);
          return;
        }
        if (e.key === "ArrowUp") {
          e.preventDefault();
          updateSelected(selectedIndex - 1);
          return;
        }
        if (e.key === "Enter") {
          const items = visibleItems();
          if (selectedIndex >= 0 && items[selectedIndex]) {
            e.preventDefault();
            window.location.href = items[selectedIndex].getAttribute("href");
            return;
          }
          const val = input.value.trim().replace(/^#/, "");
          if (val) {
            if (!isNaN(val)) {
              window.location.href = `${ctx}/admin/order/${val}`;
            } else {
              window.location.href = `${ctx}/admin/product/list?q=${encodeURIComponent(val)}`;
            }
          }
        }
      });
    }

    function openPalette() {
      paletteEl.classList.add("is-open");
      const input = paletteEl.querySelector("#av2CmdInput");
      if (input) {
        input.value = "";
        paletteEl.querySelectorAll(".av2-cmd-item").forEach((el) => (el.style.display = ""));
        setTimeout(() => input.focus(), 40);
      }
    }

    function closePalette() {
      paletteEl.classList.remove("is-open");
    }

    searchBtn?.addEventListener("click", openPalette);
    sidebarSearchBtn?.addEventListener("click", openPalette);

    window.addEventListener("resize", () => {
      if (window.innerWidth >= 768) {
        closeMobileSidebar();
      }
    });

    window.addEventListener("keydown", (e) => {
      if ((e.metaKey || e.ctrlKey) && (e.key === "k" || e.key === "K")) {
        e.preventDefault();
        paletteEl.classList.contains("is-open") ? closePalette() : openPalette();
      } else if ((e.metaKey || e.ctrlKey) && (e.key === "b" || e.key === "B")) {
        e.preventDefault();
        toggleSidebar();
      } else if (e.key === "Escape") {
        if (paletteEl.classList.contains("is-open")) closePalette();
        closeUserMenu();
        closeNotifPopover();
        closeMobileSidebar();
      }
    }, true);
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", initHeaderAndShell);
  } else {
    initHeaderAndShell();
  }
})();
