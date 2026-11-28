/**
 * NIKE ADMIN V2 — TOPBAR STORE SWITCHER & COMMAND PALETTE (admin-header.js)
 */
(function (root) {
  function initHeader() {
    // 1. Store switcher click
    const switcher = document.getElementById("av2StoreSwitcher");
    if (switcher) {
      switcher.addEventListener("click", () => {
        AdminToast.info("Đang điều hành tại chi nhánh: Nike Direct Outlet (Việt Nam)");
      });
    }

    // 2. Notification click
    const notifBtn = document.getElementById("av2NotificationBtn");
    if (notifBtn) {
      notifBtn.addEventListener("click", () => {
        AdminToast.info("Hệ thống: 3 đơn hàng mới chờ xác nhận đóng gói.");
      });
    }

    // 3. User menu click
    const userBtn = document.getElementById("av2UserMenuBtn");
    if (userBtn) {
      userBtn.addEventListener("click", () => {
        window.location.href = (window.AdminApi ? window.AdminApi.ctx() : "") + "/admin/users";
      });
    }

    // 4. Global ⌘K / Ctrl+K Command Palette Modal (cmdk style)
    const searchBtn = document.getElementById("av2GlobalSearchBtn");
    let paletteEl = document.getElementById("av2CmdPalette");

    if (!paletteEl) {
      paletteEl = document.createElement("div");
      paletteEl.id = "av2CmdPalette";
      paletteEl.className = "av2-cmd-palette-backdrop";
      paletteEl.innerHTML = `
        <div class="av2-cmd-palette-dialog" role="dialog" aria-modal="true" aria-label="Tìm kiếm nhanh">
          <div class="av2-cmd-input-wrap">
            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" style="color:var(--av2-ink-400);"><circle cx="11" cy="11" r="8"/><path d="m21 21-4.3-4.3"/></svg>
            <input class="av2-cmd-input" id="av2CmdInput" type="text" placeholder="Tìm kiếm trang, đơn hàng, sản phẩm, thành viên..." autocomplete="off">
            <kbd class="av2-kbd-shortcut" style="cursor:pointer;" id="av2CmdClose">ESC</kbd>
          </div>
          <div class="av2-cmd-list" id="av2CmdList">
            <div class="av2-cmd-group-title">Điều hướng nhanh</div>
            <a class="av2-cmd-item" href="${window.AdminApi ? window.AdminApi.ctx() : ''}/admin">
              <span>📊 Bảng điều khiển (E-Commerce Dashboard)</span>
              <span class="av2-cmd-item-shortcut">Jump</span>
            </a>
            <a class="av2-cmd-item" href="${window.AdminApi ? window.AdminApi.ctx() : ''}/admin/order/list">
              <span>📦 Hàng đợi đơn hàng (Order Fulfillment)</span>
              <span class="av2-cmd-item-shortcut">Jump</span>
            </a>
            <a class="av2-cmd-item" href="${window.AdminApi ? window.AdminApi.ctx() : ''}/admin/product/list">
              <span>🛍️ Kho hàng & Biến thể (Inventory Matrix)</span>
              <span class="av2-cmd-item-shortcut">Jump</span>
            </a>
            <a class="av2-cmd-item" href="${window.AdminApi ? window.AdminApi.ctx() : ''}/admin/users">
              <span>👥 Khách hàng & Thành viên (Customer 360)</span>
              <span class="av2-cmd-item-shortcut">Jump</span>
            </a>
            <a class="av2-cmd-item" href="${window.AdminApi ? window.AdminApi.ctx() : ''}/admin/coupons">
              <span>🎟️ Mã giảm giá & Ưu đãi (Promotions)</span>
              <span class="av2-cmd-item-shortcut">Jump</span>
            </a>
          </div>
        </div>
      `;
      document.body.appendChild(paletteEl);

      paletteEl.addEventListener("click", (e) => {
        if (e.target === paletteEl) closePalette();
      });

      paletteEl.querySelector("#av2CmdClose")?.addEventListener("click", closePalette);
      
      const input = paletteEl.querySelector("#av2CmdInput");
      input?.addEventListener("keydown", (e) => {
        if (e.key === "Enter") {
          const val = input.value.trim();
          if (val) {
            const ctx = window.AdminApi ? window.AdminApi.ctx() : "";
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
        setTimeout(() => input.focus(), 60);
      }
    }

    function closePalette() {
      paletteEl.classList.remove("is-open");
    }

    if (searchBtn) {
      searchBtn.addEventListener("click", openPalette);
    }

    document.addEventListener("keydown", (e) => {
      if ((e.metaKey || e.ctrlKey) && (e.key === "k" || e.key === "K")) {
        e.preventDefault();
        if (paletteEl.classList.contains("is-open")) {
          closePalette();
        } else {
          openPalette();
        }
      } else if (e.key === "Escape" && paletteEl.classList.contains("is-open")) {
        closePalette();
      }
    });
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", initHeader);
  } else {
    initHeader();
  }
})(window);
