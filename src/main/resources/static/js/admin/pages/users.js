/**
 * NIKE ADMIN V2 — CUSTOMER & MEMBERSHIP CONTROLS (users.js)
 */
(function () {
  "use strict";

  let users = [];
  let currentFilter = "ALL";
  let tableTools = null;

  function initTableTools() {
    const table = document.getElementById("userTable");
    if (table && window.AdminTableTools) {
      tableTools = AdminTableTools.setupTableEnhancements({
        tableEl: table,
        entityName: "thành viên",
        columnToggleBtnId: "userColumnToggleBtn"
      });
    }
  }

  const elements = {
    tableBody: document.getElementById("userTableBody"),
    search: document.getElementById("userSearch"),
    filterTabs: document.getElementById("userRoleFilter"),
    countBadge: document.getElementById("userCountBadge"),
    kpiTotal: document.getElementById("kpiTotalUsers"),
    kpiCustomer: document.getElementById("kpiCustomerUsers"),
    kpiAdmin: document.getElementById("kpiAdminUsers"),
    kpiLocked: document.getElementById("kpiLockedUsers")
  };

  async function loadUsers() {
    try {
      const url = `${AdminApi.ctx()}/admin/api/users`;
      users = await AdminApi.fetchJson(url);
      updateKpis();
      renderTable();
    } catch (err) {
      console.error("Lỗi tải danh sách người dùng:", err);
      AdminToast.error("Không thể tải danh sách người dùng: " + err.message);
    }
  }

  function updateKpis() {
    let admins = 0;
    let customers = 0;
    let locked = 0;

    for (const u of users) {
      if (u.role === "ADMIN") admins++;
      else customers++;
      if (Boolean(u.locked)) locked++;
    }

    if (elements.kpiTotal) elements.kpiTotal.textContent = users.length.toLocaleString("vi-VN");
    if (elements.kpiAdmin) elements.kpiAdmin.textContent = admins.toLocaleString("vi-VN");
    if (elements.kpiCustomer) elements.kpiCustomer.textContent = customers.toLocaleString("vi-VN");
    if (elements.kpiLocked) elements.kpiLocked.textContent = locked.toLocaleString("vi-VN");
  }

  function renderTable() {
    if (!elements.tableBody) return;

    const q = (elements.search?.value || "").trim().toLowerCase();

    const filtered = users.filter(u => {
      if (currentFilter === "ADMIN" && u.role !== "ADMIN") return false;
      if (currentFilter === "CUSTOMER" && u.role !== "CUSTOMER") return false;
      if (currentFilter === "LOCKED" && !u.locked) return false;
      if (q) {
        const hay = [u.username, u.email, u.role].join(" ").toLowerCase();
        if (!hay.includes(q)) return false;
      }
      return true;
    });

    if (elements.countBadge) {
      elements.countBadge.textContent = `${filtered.length} / ${users.length} tài khoản`;
    }

    if (!filtered.length) {
      elements.tableBody.innerHTML = `
        <tr><td colspan="8" style="text-align:center; padding:36px 0; color:var(--av2-ink-500);">Không có tài khoản nào phù hợp với bộ lọc.</td></tr>
      `;
      return;
    }

    elements.tableBody.innerHTML = filtered.map(u => {
      const isLocked = Boolean(u.locked);
      const isAdmin = u.role === "ADMIN";

      return `
        <tr data-id="${u.id}" data-user-id="${u.id}" style="cursor:pointer;">
          <td style="font-family:var(--av2-font-mono); font-size:0.75rem; color:var(--av2-ink-400);">#${u.id}</td>
          <td>
            <div style="font-weight:700; font-size:0.88rem; color:var(--av2-ink-950);">${AdminApi.escapeHtml(u.username)}</div>
            <div style="font-size:0.75rem; color:var(--av2-ink-500);">${AdminApi.escapeHtml(u.email)}</div>
          </td>
          <td>
            <span class="av2-badge ${isAdmin ? "av2-badge-obsidian" : "av2-badge-neutral"}" style="font-weight:700;">
              ${isAdmin ? "ADMIN" : "CUSTOMER"}
            </span>
          </td>
          <td style="text-align:center; font-family:var(--av2-font-mono); font-weight:700;">
            ${u.orderCount} đơn
          </td>
          <td style="text-align:right; font-family:var(--av2-font-mono); font-weight:700; color:var(--av2-ink-950);">
            ${AdminApi.currency(u.totalSpent)}
          </td>
          <td style="font-size:0.78rem; color:var(--av2-ink-500); font-family:var(--av2-font-mono);">
            ${AdminApi.escapeHtml(u.createdAtLabel || "")}
          </td>
          <td>
            <span class="av2-badge ${isLocked ? "av2-badge-danger" : "av2-badge-success"}">
              ${isLocked ? "Đã khóa" : "Hoạt động"}
            </span>
          </td>
          <td style="text-align:right; white-space:nowrap;">
            <div style="display:inline-flex; gap:6px;">
              <a class="av2-btn av2-btn-secondary" href="${AdminApi.ctx()}/admin/users/${u.id}" style="font-size:0.75rem; padding:4px 10px;" title="Xem Customer 360">
                Hồ sơ ↗
              </a>
              <button class="av2-btn av2-btn-outline" style="font-size:0.75rem; padding:4px 8px; color:${isLocked ? "#22c55e" : "#ef4444"};" 
                      type="button" data-action="toggle-lock" data-id="${u.id}" data-username="${AdminApi.escapeHtml(u.username)}" data-locked="${isLocked}">
                ${isLocked ? "Mở khóa" : "Khóa"}
              </button>
            </div>
          </td>
        </tr>
      `;
    }).join("");

    // Bind action listeners
    elements.tableBody.querySelectorAll("[data-action='toggle-lock']").forEach(btn => {
      btn.addEventListener("click", () => toggleLock(Number(btn.dataset.id), btn.dataset.username, btn.dataset.locked === "true"));
    });

    elements.tableBody.querySelectorAll("[data-action='toggle-role']").forEach(btn => {
      btn.addEventListener("click", () => toggleRole(Number(btn.dataset.id), btn.dataset.username, btn.dataset.role));
    });

    elements.tableBody.querySelectorAll("[data-user-id]").forEach(row => {
      row.addEventListener("click", (e) => {
        if (e.target.closest("input, button, a")) return;
        window.location.href = `${AdminApi.ctx()}/admin/users/${row.dataset.userId}`;
      });
    });

    if (tableTools) tableTools.wireRowCheckboxes();
  }

  async function toggleLock(id, username, isLocked) {
    const actionText = isLocked ? "mở khóa" : "khóa";
    const ok = await AdminModal.confirm({
      title: (isLocked ? "Mở khóa" : "Khóa") + " tài khoản",
      message: `Bạn có chắc chắn muốn ${actionText} tài khoản "${username}"?`,
      confirmText: isLocked ? "Mở khóa tài khoản" : "Khóa tài khoản",
      cancelText: "Hủy",
      isDanger: !isLocked
    });
    if (!ok) return;

    try {
      const url = `${AdminApi.ctx()}/admin/api/users/${id}/toggle-lock`;
      const updated = await AdminApi.fetchJson(url, { method: "PATCH" });
      AdminToast.success(`Tài khoản "${username}" hiện đã được ${updated.locked ? "KHÓA" : "MỞ KHÓA"}.`);
      const u = users.find(item => item.id === id);
      if (u) u.locked = updated.locked;
      updateKpis();
      renderTable();
    } catch (err) {
      console.error("Lỗi toggle lock:", err);
      AdminToast.error("Không thể thay đổi trạng thái khóa: " + err.message);
    }
  }

  async function toggleRole(id, username, currentRole) {
    const nextRole = currentRole === "ADMIN" ? "CUSTOMER" : "ADMIN";
    const ok = await AdminModal.confirm({
      title: "Chuyển vai trò người dùng",
      message: `Chuyển vai trò của tài khoản "${username}" thành ${nextRole}?`,
      confirmText: "Chuyển vai trò",
      cancelText: "Hủy",
      isDanger: nextRole === "ADMIN"
    });
    if (!ok) return;

    try {
      const url = `${AdminApi.ctx()}/admin/api/users/${id}/role?role=${nextRole}`;
      const updated = await AdminApi.fetchJson(url, { method: "PATCH" });
      AdminToast.success(`Tài khoản "${username}" đã được chuyển sang vai trò ${updated.role}.`);
      const u = users.find(item => item.id === id);
      if (u) u.role = updated.role;
      updateKpis();
      renderTable();
    } catch (err) {
      console.error("Lỗi đổi quyền:", err);
      AdminToast.error("Không thể thay đổi vai trò người dùng: " + err.message);
    }
  }

  function init() {
    elements.search?.addEventListener("input", renderTable);

    elements.filterTabs?.querySelectorAll("[data-filter]").forEach(btn => {
      btn.addEventListener("click", () => {
        elements.filterTabs.querySelectorAll(".av2-chip").forEach(c => c.classList.remove("is-active"));
        btn.classList.add("is-active");
        currentFilter = btn.dataset.filter;
        renderTable();
      });
    });

    initTableTools();
    loadUsers();
  }

  init();
})();
