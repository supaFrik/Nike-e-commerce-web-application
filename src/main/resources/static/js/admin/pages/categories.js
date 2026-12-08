/**
 * NIKE ADMIN V2 — TAXONOMY / CATEGORY CONTROLS (categories.js)
 * Includes Category Product Inspector Sheet, Reassign Modal & Assign Modal
 */
(function () {
  "use strict";

  let categories = [];
  let currentActiveCategory = null;
  let categoryProducts = [];
  let availableProducts = [];
  let selectedAssignProductIds = new Set();

  const elements = {
    tableBody: document.getElementById("categoryRows"),
    search: document.getElementById("categorySearch"),
    countBadge: document.getElementById("categoryCountBadge"),
    openAddBtn: document.getElementById("openAddCategoryBtn"),

    // Category Add/Edit Dialog
    backdrop: document.getElementById("categoryDrawerBackdrop"),
    closeBtn: document.getElementById("catDrawerCloseBtn"),
    cancelBtn: document.getElementById("catDrawerCancelBtn"),
    saveBtn: document.getElementById("catDrawerSaveBtn"),
    title: document.getElementById("catDrawerTitle"),
    idInput: document.getElementById("editCategoryId"),
    nameInput: document.getElementById("catNameInput"),

    // Category Product Inspector Sheet
    productsBackdrop: document.getElementById("categoryProductsBackdrop"),
    productsCloseBtn: document.getElementById("catProductsCloseBtn"),
    productsDoneBtn: document.getElementById("catProductsDoneBtn"),
    productsTitle: document.getElementById("catProductsTitle"),
    productsCountBadge: document.getElementById("catProductsCountBadge"),
    productsSubtitle: document.getElementById("catProductsSubtitle"),
    productSearch: document.getElementById("catProductSearch"),
    openAssignBtn: document.getElementById("openAssignModalBtn"),
    openInCatalogLink: document.getElementById("openInCatalogLink"),
    productRows: document.getElementById("catProductRows"),

    // Reassign Modal
    reassignBackdrop: document.getElementById("reassignModalBackdrop"),
    reassignCloseBtn: document.getElementById("reassignModalCloseBtn"),
    reassignCancelBtn: document.getElementById("reassignCancelBtn"),
    reassignConfirmBtn: document.getElementById("reassignConfirmBtn"),
    reassignProductId: document.getElementById("reassignProductId"),
    reassignProductName: document.getElementById("reassignProductName"),
    reassignTargetSelect: document.getElementById("reassignTargetSelect"),

    // Assign Modal
    assignBackdrop: document.getElementById("assignModalBackdrop"),
    assignCloseBtn: document.getElementById("assignModalCloseBtn"),
    assignCancelBtn: document.getElementById("assignCancelBtn"),
    assignConfirmBtn: document.getElementById("assignConfirmBtn"),
    assignSearchInput: document.getElementById("assignSearchInput"),
    assignProductList: document.getElementById("assignProductList"),
    assignSelectedCount: document.getElementById("assignSelectedCount"),
    assignSelectAllBtn: document.getElementById("assignSelectAllBtn")
  };

  async function loadCategories() {
    try {
      const url = `${AdminApi.ctx()}/admin/api/page-data/categories`;
      categories = await AdminApi.fetchJson(url);
      renderTable(elements.search?.value || "");
      hydrateStandaloneCategoryForm();
    } catch (err) {
      console.error("Lỗi tải danh mục:", err);
      if (elements.tableBody) {
        AdminToast.error("Không thể tải danh mục: " + err.message);
      }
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
          <button type="button" class="av2-badge ${c.productCount > 0 ? "av2-badge-info" : "av2-badge-neutral"}"
            style="cursor:pointer; border:1px solid transparent; font-weight:600; padding:4px 10px; transition:all 0.15s ease;"
            data-action="manage-products" data-id="${c.id}" data-name="${AdminApi.escapeHtml(c.name)}" data-count="${c.productCount}"
            title="Nhấp để xem và quản lý ${c.productCount} sản phẩm trong danh mục này">
            ${c.productCount} sản phẩm &rarr;
          </button>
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

    elements.tableBody.querySelectorAll("[data-action='manage-products']").forEach(btn => {
      btn.addEventListener("click", () => openProductsInspector(Number(btn.dataset.id), btn.dataset.name));
    });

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

  /* ==========================================================================
     CATEGORY PRODUCT INSPECTOR SHEET
     ========================================================================== */

  async function openProductsInspector(categoryId, categoryName) {
    currentActiveCategory = { id: categoryId, name: categoryName };

    elements.productsTitle.textContent = `Sản phẩm trong: ${categoryName}`;
    elements.productsSubtitle.textContent = `Danh mục #${categoryId} — Quản lý và điều phối các sản phẩm liên kết.`;
    elements.openInCatalogLink.href = `${AdminApi.ctx()}/admin/product/list?category=${categoryId}`;
    elements.productSearch.value = "";
    elements.productRows.innerHTML = `
      <tr>
        <td colspan="5" style="text-align:center; padding:32px 0; color:var(--av2-ink-500);">
          Đang tải danh sách sản phẩm...
        </td>
      </tr>
    `;

    elements.productsBackdrop.classList.add("is-open");
    await loadCategoryProducts(categoryId);
  }

  function closeProductsInspector() {
    elements.productsBackdrop.classList.remove("is-open");
    currentActiveCategory = null;
    categoryProducts = [];
  }

  async function loadCategoryProducts(categoryId) {
    try {
      const url = `${AdminApi.ctx()}/admin/api/categories/${categoryId}/products`;
      categoryProducts = await AdminApi.fetchJson(url);
      renderCategoryProducts(elements.productSearch?.value || "");
    } catch (err) {
      console.error("Lỗi tải sản phẩm danh mục:", err);
      AdminToast.error("Không thể tải sản phẩm: " + err.message);
      elements.productRows.innerHTML = `
        <tr>
          <td colspan="5" style="text-align:center; padding:24px 0; color:var(--av2-status-danger);">
            Lỗi tải dữ liệu: ${AdminApi.escapeHtml(err.message)}
          </td>
        </tr>
      `;
    }
  }

  function renderCategoryProducts(query) {
    if (!elements.productRows) return;

    const q = (query || "").trim().toLowerCase();
    const filtered = categoryProducts.filter(p =>
      p.name.toLowerCase().includes(q) ||
      (p.sku && p.sku.toLowerCase().includes(q))
    );

    elements.productsCountBadge.textContent = `${filtered.length} / ${categoryProducts.length} sản phẩm`;

    if (!filtered.length) {
      elements.productRows.innerHTML = `
        <tr>
          <td colspan="5" style="text-align:center; padding:36px 0; color:var(--av2-ink-500);">
            ${categoryProducts.length === 0 ? "Chưa có sản phẩm nào trong danh mục này. Hãy nhấp \"+ Gán sản phẩm\"." : "Không tìm thấy sản phẩm phù hợp với từ khóa."}
          </td>
        </tr>
      `;
      return;
    }

    elements.productRows.innerHTML = filtered.map(p => {
      const hasSale = p.salePrice && Number(p.salePrice) > 0 && Number(p.salePrice) < Number(p.price);
      const displayPrice = hasSale ? p.salePrice : p.price;
      const thumb = p.imageUrl || `${AdminApi.ctx()}/images/admin/feature/nike-just-do-it.webp`;

      return `
        <tr>
          <td style="width:50px;">
            <img src="${thumb}" alt="${AdminApi.escapeHtml(p.name)}"
                 style="width:40px; height:40px; object-fit:cover; border-radius:var(--av2-radius-sm); border:1px solid var(--av2-hairline); background:var(--av2-surface-subtle);"
                 onerror="this.src='${AdminApi.ctx()}/images/admin/feature/nike-just-do-it.webp'">
          </td>
          <td>
            <div style="font-weight:700; color:var(--av2-ink-950); line-height:1.25;">${AdminApi.escapeHtml(p.name)}</div>
            <div style="font-family:var(--av2-font-mono); font-size:0.72rem; color:var(--av2-ink-500); margin-top:2px;">SKU: ${p.sku || '#' + p.id}</div>
          </td>
          <td style="text-align:right; white-space:nowrap;">
            <div style="font-weight:700; color:var(--av2-ink-950);">${AdminApi.currency(displayPrice)}</div>
            ${hasSale ? `<div style="font-size:0.72rem; color:var(--av2-ink-400); text-decoration:line-through;">${AdminApi.currency(p.price)}</div>` : ''}
          </td>
          <td style="text-align:center;">
            <span class="av2-badge ${p.stock > 10 ? 'av2-badge-success' : (p.stock > 0 ? 'av2-badge-warn' : 'av2-badge-danger')}" style="font-size:0.7rem; padding:2px 6px;">
              ${p.stock}
            </span>
          </td>
          <td style="text-align:right;">
            <button class="av2-btn av2-btn-outline" style="font-size:0.72rem; padding:4px 8px;" type="button"
                    data-action="reassign-product" data-product-id="${p.id}" data-product-name="${AdminApi.escapeHtml(p.name)}">
              Chuyển danh mục
            </button>
          </td>
        </tr>
      `;
    }).join("");

    elements.productRows.querySelectorAll("[data-action='reassign-product']").forEach(btn => {
      btn.addEventListener("click", () => {
        openReassignModal(Number(btn.dataset.productId), btn.dataset.productName);
      });
    });
  }

  /* ==========================================================================
     REASSIGN PRODUCT MODAL
     ========================================================================== */

  function openReassignModal(productId, productName) {
    if (!currentActiveCategory) return;

    elements.reassignProductId.value = String(productId);
    elements.reassignProductName.textContent = productName;

    // Filter categories excluding current category
    const targetCategories = categories.filter(c => c.id !== currentActiveCategory.id);
    if (!targetCategories.length) {
      AdminToast.warn("Không có danh mục nào khác để chuyển sản phẩm đến.");
      return;
    }

    elements.reassignTargetSelect.innerHTML = targetCategories.map(c => `
      <option value="${c.id}">${AdminApi.escapeHtml(c.name)} (${c.productCount} sản phẩm)</option>
    `).join("");

    elements.reassignBackdrop.classList.add("is-open");
  }

  function closeReassignModal() {
    elements.reassignBackdrop.classList.remove("is-open");
    elements.reassignProductId.value = "";
    elements.reassignProductName.textContent = "";
  }

  async function confirmReassign() {
    const productId = Number(elements.reassignProductId.value);
    const targetCategoryId = Number(elements.reassignTargetSelect.value);

    if (!productId || !targetCategoryId || !currentActiveCategory) {
      AdminToast.error("Dữ liệu chuyển danh mục không hợp lệ.");
      return;
    }

    const url = `${AdminApi.ctx()}/admin/api/categories/${currentActiveCategory.id}/products/reassign`;

    try {
      elements.reassignConfirmBtn.disabled = true;
      elements.reassignConfirmBtn.innerHTML = `<span>Đang chuyển...</span>`;

      await AdminApi.fetchJson(url, {
        method: "PUT",
        body: JSON.stringify({ productId, targetCategoryId })
      });

      AdminToast.success("Đã chuyển sản phẩm sang danh mục mới thành công!");
      closeReassignModal();

      // Refresh inspector and categories list
      await loadCategoryProducts(currentActiveCategory.id);
      await loadCategories();
    } catch (err) {
      console.error("Lỗi chuyển danh mục:", err);
      AdminToast.error("Không thể chuyển danh mục: " + err.message);
    } finally {
      elements.reassignConfirmBtn.disabled = false;
      elements.reassignConfirmBtn.innerHTML = `<span>Xác nhận chuyển</span>`;
    }
  }

  /* ==========================================================================
     ASSIGN PRODUCTS MODAL
     ========================================================================== */

  async function openAssignModal() {
    if (!currentActiveCategory) return;

    selectedAssignProductIds.clear();
    elements.assignSearchInput.value = "";
    elements.assignSelectedCount.textContent = "Đã chọn: 0 sản phẩm";
    elements.assignProductList.innerHTML = `
      <div style="text-align:center; padding:24px 0; color:var(--av2-ink-500); font-size:0.8rem;">
        Đang tải danh sách sản phẩm khả dụng...
      </div>
    `;

    elements.assignBackdrop.classList.add("is-open");

    try {
      const url = `${AdminApi.ctx()}/admin/api/categories/${currentActiveCategory.id}/available-products`;
      availableProducts = await AdminApi.fetchJson(url);
      renderAssignProductList("");
    } catch (err) {
      console.error("Lỗi tải sản phẩm khả dụng:", err);
      AdminToast.error("Không thể tải sản phẩm: " + err.message);
      elements.assignProductList.innerHTML = `
        <div style="text-align:center; padding:20px; color:var(--av2-status-danger); font-size:0.8rem;">
          Lỗi: ${AdminApi.escapeHtml(err.message)}
        </div>
      `;
    }
  }

  function closeAssignModal() {
    elements.assignBackdrop.classList.remove("is-open");
    availableProducts = [];
    selectedAssignProductIds.clear();
  }

  function renderAssignProductList(query) {
    if (!elements.assignProductList) return;

    const q = (query || "").trim().toLowerCase();
    const filtered = availableProducts.filter(p =>
      p.name.toLowerCase().includes(q) ||
      (p.sku && p.sku.toLowerCase().includes(q)) ||
      (p.categoryName && p.categoryName.toLowerCase().includes(q))
    );

    if (!filtered.length) {
      elements.assignProductList.innerHTML = `
        <div style="text-align:center; padding:24px 0; color:var(--av2-ink-500); font-size:0.8rem;">
          ${availableProducts.length === 0 ? "Không có sản phẩm nào thuộc danh mục khác." : "Không tìm thấy sản phẩm phù hợp."}
        </div>
      `;
      return;
    }

    elements.assignProductList.innerHTML = filtered.map(p => {
      const isChecked = selectedAssignProductIds.has(p.id);
      const thumb = p.imageUrl || `${AdminApi.ctx()}/images/admin/feature/nike-just-do-it.webp`;
      return `
        <label style="display:flex; align-items:center; gap:10px; padding:8px 10px; border-radius:var(--av2-radius-sm); cursor:pointer; transition:background 0.15s ease; ${isChecked ? 'background:var(--av2-surface-subtle);' : ''}" class="av2-assign-row">
          <input class="av2-checkbox" type="checkbox" data-product-id="${p.id}" ${isChecked ? 'checked' : ''}>
          <img src="${thumb}" alt="${AdminApi.escapeHtml(p.name)}" style="width:32px; height:32px; object-fit:cover; border-radius:var(--av2-radius-sm); border:1px solid var(--av2-hairline); background:var(--av2-surface-subtle);" onerror="this.src='${AdminApi.ctx()}/images/admin/feature/nike-just-do-it.webp'">
          <div style="flex:1; min-width:0;">
            <div style="font-weight:600; font-size:0.82rem; color:var(--av2-ink-950); white-space:nowrap; overflow:hidden; text-overflow:ellipsis;">${AdminApi.escapeHtml(p.name)}</div>
            <div style="font-size:0.72rem; color:var(--av2-ink-500);">Danh mục hiện tại: <strong>${AdminApi.escapeHtml(p.categoryName || 'Chưa phân loại')}</strong></div>
          </div>
          <div style="font-size:0.75rem; font-weight:700; color:var(--av2-ink-900); white-space:nowrap;">
            ${AdminApi.currency(p.salePrice && Number(p.salePrice) > 0 ? p.salePrice : p.price)}
          </div>
        </label>
      `;
    }).join("");

    elements.assignProductList.querySelectorAll("input[type='checkbox']").forEach(chk => {
      chk.addEventListener("change", (e) => {
        const pid = Number(chk.dataset.productId);
        if (e.target.checked) {
          selectedAssignProductIds.add(pid);
        } else {
          selectedAssignProductIds.delete(pid);
        }
        updateAssignSelectedCount();
      });
    });
  }

  function updateAssignSelectedCount() {
    const count = selectedAssignProductIds.size;
    elements.assignSelectedCount.textContent = `Đã chọn: ${count} sản phẩm`;
    elements.assignConfirmBtn.innerHTML = `<span>Gán ${count} sản phẩm</span>`;
  }

  async function confirmAssignProducts() {
    if (!currentActiveCategory) return;
    const productIds = Array.from(selectedAssignProductIds);

    if (!productIds.length) {
      AdminToast.error("Vui lòng chọn ít nhất một sản phẩm để gán.");
      return;
    }

    const url = `${AdminApi.ctx()}/admin/api/categories/${currentActiveCategory.id}/products/assign`;

    try {
      elements.assignConfirmBtn.disabled = true;
      elements.assignConfirmBtn.innerHTML = `<span>Đang gán...</span>`;

      await AdminApi.fetchJson(url, {
        method: "PUT",
        body: JSON.stringify({ productIds })
      });

      AdminToast.success(`Đã gán ${productIds.length} sản phẩm vào danh mục "${currentActiveCategory.name}" thành công!`);
      closeAssignModal();

      // Refresh inspector and categories list
      await loadCategoryProducts(currentActiveCategory.id);
      await loadCategories();
    } catch (err) {
      console.error("Lỗi gán sản phẩm:", err);
      AdminToast.error("Không thể gán sản phẩm: " + err.message);
    } finally {
      elements.assignConfirmBtn.disabled = false;
      elements.assignConfirmBtn.innerHTML = `<span>Gán vào danh mục</span>`;
    }
  }

  /* ==========================================================================
     STANDALONE ADD / EDIT CATEGORY FORM (category/add.jsp & category/edit.jsp)
     ========================================================================== */

  function toSlug(val) {
    return String(val || "")
      .normalize("NFD")
      .replace(/[\u0300-\u036f]/g, "")
      .replace(/đ/g, "d")
      .replace(/Đ/g, "D")
      .trim()
      .toLowerCase()
      .replace(/[^a-z0-9]+/g, "-")
      .replace(/^-+|-+$/g, "");
  }

  function resolveStandaloneCategoryId() {
    const bodyId = document.body?.dataset?.categoryId;
    if (bodyId && /^\d+$/.test(bodyId)) return Number(bodyId);
    const match = window.location.pathname.match(/\/category\/edit\/(\d+)/);
    if (match) return Number(match[1]);
    const paramId = new URLSearchParams(window.location.search).get("id");
    if (paramId && /^\d+$/.test(paramId)) return Number(paramId);
    return null;
  }

  function hydrateStandaloneCategoryForm() {
    const catNameEl = document.getElementById("catName");
    const catSlugEl = document.getElementById("catSlug");
    const impactEl = document.getElementById("categoryImpact");
    const isEditMode = document.body?.dataset?.categoryMode === "edit";

    if (!isEditMode || !categories.length) return;

    const resolvedId = resolveStandaloneCategoryId();
    const matched = resolvedId
      ? categories.find(c => Number(c.id) === resolvedId)
      : categories[0];

    if (matched && catNameEl) {
      catNameEl.value = matched.name;
      catNameEl.dataset.resolvedId = String(matched.id);
      if (catSlugEl) catSlugEl.value = toSlug(matched.name);
    }

    if (impactEl) {
      const linkedCount = matched ? matched.productCount : 0;
      impactEl.innerHTML = `
        <div style="padding:10px 12px; border-radius:var(--av2-radius-control); background:var(--av2-surface-bezel); border:1px solid var(--av2-hairline);">
          <div style="display:flex; align-items:center; justify-content:space-between; gap:8px;">
            <span style="font-size:0.8125rem; font-weight:600; color:var(--av2-ink-950);">Sản phẩm đang liên kết</span>
            <span class="av2-badge av2-badge-info">${linkedCount} sản phẩm</span>
          </div>
          <p style="margin:4px 0 0; font-size:0.75rem; color:var(--av2-ink-500); line-height:1.45;">Đổi tên danh mục sẽ tự động cập nhật nhãn phân loại cho toàn bộ ${linkedCount} sản phẩm thuộc nhóm này.</p>
        </div>
        <div style="padding:10px 12px; border-radius:var(--av2-radius-control); background:var(--av2-surface-bezel); border:1px solid var(--av2-hairline);">
          <div style="font-size:0.8125rem; font-weight:600; color:var(--av2-ink-950);">Bộ lọc Storefront &amp; Kho</div>
          <p style="margin:4px 0 0; font-size:0.75rem; color:var(--av2-ink-500); line-height:1.45;">Đồng bộ trực tiếp với thanh lọc danh mục tại trang Kho hàng và giao diện mua sắm Nike Direct.</p>
        </div>
      `;
    }
  }

  function initStandaloneCategoryForm() {
    const saveBtn = document.getElementById("saveCategoryButton");
    const catNameEl = document.getElementById("catName");
    const catSlugEl = document.getElementById("catSlug");
    const msgEl = document.getElementById("categoryFormMessage");
    if (!catNameEl && !saveBtn) return;

    let slugTouched = false;
    catSlugEl?.addEventListener("input", () => {
      slugTouched = Boolean(catSlugEl.value.trim());
    });
    catNameEl?.addEventListener("input", () => {
      if (msgEl) msgEl.style.display = "none";
      if (catSlugEl && !slugTouched) {
        catSlugEl.value = toSlug(catNameEl.value);
      }
    });

    saveBtn?.addEventListener("click", async () => {
      const name = (catNameEl?.value || "").trim();
      if (!name) {
        if (msgEl) {
          msgEl.textContent = "Vui lòng nhập tên danh mục trước khi lưu.";
          msgEl.style.display = "block";
        }
        AdminToast.error("Vui lòng nhập tên danh mục.");
        catNameEl?.focus();
        return;
      }

      const isEditMode = document.body?.dataset?.categoryMode === "edit";
      const resolvedId = resolveStandaloneCategoryId() || Number(catNameEl?.dataset?.resolvedId || 0);
      const url = (isEditMode && resolvedId)
        ? `${AdminApi.ctx()}/admin/api/categories/${resolvedId}`
        : `${AdminApi.ctx()}/admin/api/categories`;
      const method = (isEditMode && resolvedId) ? "PUT" : "POST";
      const idleText = saveBtn.textContent;

      try {
        saveBtn.disabled = true;
        saveBtn.textContent = "Đang lưu...";
        await AdminApi.fetchJson(url, {
          method,
          body: JSON.stringify({ name })
        });
        AdminToast.success(isEditMode ? "Đã cập nhật danh mục thành công!" : "Đã tạo danh mục mới thành công!");
        window.location.href = `${AdminApi.ctx()}/admin/category/list`;
      } catch (err) {
        if (msgEl) {
          msgEl.textContent = err.message || "Không thể lưu danh mục.";
          msgEl.style.display = "block";
        }
        AdminToast.error(err.message || "Không thể lưu danh mục.");
        saveBtn.disabled = false;
        saveBtn.textContent = idleText;
      }
    });
  }

  function init() {
    initStandaloneCategoryForm();
    elements.search?.addEventListener("input", (e) => renderTable(e.target.value));
    elements.openAddBtn?.addEventListener("click", openAddDrawer);
    elements.closeBtn?.addEventListener("click", closeDrawer);
    elements.cancelBtn?.addEventListener("click", closeDrawer);
    elements.saveBtn?.addEventListener("click", saveCategory);

    elements.backdrop?.addEventListener("click", (e) => {
      if (e.target === elements.backdrop) closeDrawer();
    });

    // Inspector events
    elements.productsCloseBtn?.addEventListener("click", closeProductsInspector);
    elements.productsDoneBtn?.addEventListener("click", closeProductsInspector);
    elements.productsBackdrop?.addEventListener("click", (e) => {
      if (e.target === elements.productsBackdrop) closeProductsInspector();
    });
    elements.productSearch?.addEventListener("input", (e) => renderCategoryProducts(e.target.value));
    elements.openAssignBtn?.addEventListener("click", openAssignModal);

    // Reassign modal events
    elements.reassignCloseBtn?.addEventListener("click", closeReassignModal);
    elements.reassignCancelBtn?.addEventListener("click", closeReassignModal);
    elements.reassignConfirmBtn?.addEventListener("click", confirmReassign);
    elements.reassignBackdrop?.addEventListener("click", (e) => {
      if (e.target === elements.reassignBackdrop) closeReassignModal();
    });

    // Assign modal events
    elements.assignCloseBtn?.addEventListener("click", closeAssignModal);
    elements.assignCancelBtn?.addEventListener("click", closeAssignModal);
    elements.assignConfirmBtn?.addEventListener("click", confirmAssignProducts);
    elements.assignBackdrop?.addEventListener("click", (e) => {
      if (e.target === elements.assignBackdrop) closeAssignModal();
    });
    elements.assignSearchInput?.addEventListener("input", (e) => renderAssignProductList(e.target.value));
    elements.assignSelectAllBtn?.addEventListener("click", () => {
      const allSelected = selectedAssignProductIds.size === availableProducts.length;
      if (allSelected) {
        selectedAssignProductIds.clear();
      } else {
        availableProducts.forEach(p => selectedAssignProductIds.add(p.id));
      }
      renderAssignProductList(elements.assignSearchInput?.value || "");
      updateAssignSelectedCount();
    });

    // Escape handling
    document.addEventListener("keydown", (e) => {
      if (e.key === "Escape") {
        if (elements.assignBackdrop?.classList.contains("is-open")) {
          closeAssignModal();
        } else if (elements.reassignBackdrop?.classList.contains("is-open")) {
          closeReassignModal();
        } else if (elements.productsBackdrop?.classList.contains("is-open")) {
          closeProductsInspector();
        } else if (elements.backdrop?.classList.contains("is-open")) {
          closeDrawer();
        }
      }
    });

    loadCategories();
  }

  init();
})();
