/**
 * NIKE ADMIN V2 — TAXONOMY / CATEGORY CONTROLS (categories.js)
 */
(function () {
  "use strict";

  let categories = [];
  const elements = {
    tableBody: document.getElementById("categoryRows"),
    search: document.getElementById("categorySearch"),
    countBadge: document.getElementById("categoryCountBadge"),
    openAddBtn: document.getElementById("openAddCategoryBtn"),
    backdrop: document.getElementById("categoryDrawerBackdrop"),
    closeBtn: document.getElementById("catDrawerCloseBtn"),
    cancelBtn: document.getElementById("catDrawerCancelBtn"),
    saveBtn: document.getElementById("catDrawerSaveBtn"),
    title: document.getElementById("catDrawerTitle"),
    idInput: document.getElementById("editCategoryId"),
    nameInput: document.getElementById("catNameInput")
  };

  async function loadCategories() {
    try {
      const url = `${AdminApi.ctx()}/admin/api/page-data/categories`;
      categories = await AdminApi.fetchJson(url);
      renderTable(elements.search?.value || "");
    } catch (err) {
      console.error("Lỗi tải danh mục:", err);
      AdminToast.error("Không thể tải danh mục: " + err.message);
    }
  }

  function renderTable(query) {
    if (!elements.tableBody) return;

    const q = (query || "").trim().toLowerCase();
    const filtered = categories.filter(c => c.name.toLowerCase().includes(q));

    if (elements.countBadge) {
      elements.countBadge.textContent = `${filtered.length} / ${categories.length} danh mục`;
    }

    if (!filtered.length) {
      elements.tableBody.innerHTML = `
        <tr>
          <td colspan="4" style="text-align:center; padding:32px 0; color:var(--av2-ink-500);">
            Không tìm thấy danh mục nào phù hợp.
          </td>
        </tr>
      `;
      return;
    }

    elements.tableBody.innerHTML = filtered.map(c => `
      <tr>
        <td style="font-family:var(--av2-font-mono); font-size:0.75rem; color:var(--av2-ink-400);">#${c.id}</td>
        <td>
          <div style="font-weight:700; font-size:0.92rem; color:var(--av2-ink-950);">${AdminApi.escapeHtml(c.name)}</div>
        </td>
        <td style="text-align:center;">
          <span class="av2-badge ${c.productCount > 0 ? "av2-badge-info" : "av2-badge-neutral"}">
            ${c.productCount} sản phẩm
          </span>
        </td>
        <td style="text-align:right;">
          <div style="display:inline-flex; gap:6px;">
            <button class="av2-btn av2-btn-outline" style="font-size:0.75rem; padding:4px 10px;" type="button" data-action="edit" data-id="${c.id}" data-name="${AdminApi.escapeHtml(c.name)}">
              Sửa
            </button>
            <button class="av2-btn av2-btn-outline" style="font-size:0.75rem; padding:4px 10px; color:var(--av2-status-danger);" type="button" data-action="delete" data-id="${c.id}" data-name="${AdminApi.escapeHtml(c.name)}">
              Xóa
            </button>
          </div>
        </td>
      </tr>
    `).join("");

    elements.tableBody.querySelectorAll("[data-action='edit']").forEach(btn => {
      btn.addEventListener("click", () => openEditDrawer(Number(btn.dataset.id), btn.dataset.name));
    });

    elements.tableBody.querySelectorAll("[data-action='delete']").forEach(btn => {
      btn.addEventListener("click", () => deleteCategory(Number(btn.dataset.id), btn.dataset.name));
    });
  }

  function openAddDrawer() {
    elements.title.textContent = "Thêm danh mục mới";
    elements.idInput.value = "";
    elements.nameInput.value = "";
    elements.backdrop.classList.add("is-open");
    elements.nameInput.focus();
  }

  function openEditDrawer(id, name) {
    elements.title.textContent = "Chỉnh sửa danh mục #" + id;
    elements.idInput.value = String(id);
    elements.nameInput.value = name;
    elements.backdrop.classList.add("is-open");
    elements.nameInput.focus();
  }

  function closeDrawer() {
    elements.backdrop.classList.remove("is-open");
    elements.idInput.value = "";
    elements.nameInput.value = "";
  }

  async function saveCategory() {
    const name = (elements.nameInput.value || "").trim();
    if (!name) {
      AdminToast.error("Vui lòng nhập tên danh mục.");
      elements.nameInput.focus();
      return;
    }

    const id = elements.idInput.value;
    const isEdit = Boolean(id);
    const url = isEdit ? `${AdminApi.ctx()}/admin/api/categories/${id}` : `${AdminApi.ctx()}/admin/api/categories`;
    const method = isEdit ? "PUT" : "POST";

    try {
      elements.saveBtn.disabled = true;
      elements.saveBtn.innerHTML = `<span>Đang lưu...</span>`;

      await AdminApi.fetchJson(url, {
        method,
        body: JSON.stringify({ name })
      });

      AdminToast.success(isEdit ? "Đã cập nhật danh mục thành công!" : "Đã tạo danh mục mới thành công!");
      closeDrawer();
      await loadCategories();
    } catch (err) {
      console.error("Lỗi lưu danh mục:", err);
      AdminToast.error("Không thể lưu danh mục: " + err.message);
    } finally {
      elements.saveBtn.disabled = false;
      elements.saveBtn.innerHTML = `<span>Lưu danh mục</span>`;
    }
  }

  async function deleteCategory(id, name) {
    const ok = await AdminModal.confirm({
      title: "Xóa danh mục",
      message: `Bạn có chắc chắn muốn xóa danh mục "${name}"? Thao tác này không thể hoàn tác.`,
      confirmText: "Xóa danh mục",
      cancelText: "Hủy",
      isDanger: true
    });
    if (!ok) return;

    try {
      const url = `${AdminApi.ctx()}/admin/api/categories/${id}`;
      await AdminApi.fetchJson(url, { method: "DELETE" });
      AdminToast.success(`Đã xóa danh mục "${name}" thành công.`);
      await loadCategories();
    } catch (err) {
      console.error("Lỗi xóa danh mục:", err);
      AdminToast.error(err.message || "Không thể xóa danh mục.");
    }
  }

  function init() {
    elements.search?.addEventListener("input", (e) => renderTable(e.target.value));
    elements.openAddBtn?.addEventListener("click", openAddDrawer);
    elements.closeBtn?.addEventListener("click", closeDrawer);
    elements.cancelBtn?.addEventListener("click", closeDrawer);
    elements.saveBtn?.addEventListener("click", saveCategory);

    elements.backdrop?.addEventListener("click", (e) => {
      if (e.target === elements.backdrop) closeDrawer();
    });

    document.addEventListener("keydown", (e) => {
      if (e.key === "Escape" && elements.backdrop?.classList.contains("is-open")) {
        closeDrawer();
      }
    });

    loadCategories();
  }

  init();
})();
