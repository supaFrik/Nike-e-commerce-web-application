/**
 * NIKE ADMIN V2 — MATRIX INVENTORY MANAGEMENT (product-list.js)
 * 2D Colorway × Size Stock Adjustment, Real-time Facets, Drawer Optimistic Locking
 */
(function () {
  "use strict";

  const PAGE_SIZE = 15;
  let allProducts = [];
  let filteredList = [];
  let currentPage = 1;
  let activeStatus = "ALL";
  let activeCategory = "ALL";
  let activeMatrixData = null;
  let tableTools = null;

  function initTableTools() {
    const table = document.getElementById("productTable");
    if (table && window.AdminTableTools) {
      tableTools = AdminTableTools.setupTableEnhancements({
        tableEl: table,
        entityName: "sản phẩm",
        columnToggleBtnId: "productColumnToggleBtn"
      });
    }
  }

  const elements = {
    tableBody: document.getElementById("productTableBody"),
    searchInput: document.getElementById("searchInventory"),
    countBadge: document.getElementById("productCountBadge"),
    statusTabs: document.getElementById("statusFilterTabs"),
    categoryRow: document.getElementById("categoryFilterRow"),
    categorySelect: document.getElementById("categoryFilterSelect"),
    pagination: document.getElementById("pagination"),
    kpiTotalProducts: document.getElementById("kpiTotalProducts"),
    kpiTotalUnits: document.getElementById("kpiTotalUnits"),
    kpiLowStock: document.getElementById("kpiLowStock"),
    kpiOutOfStock: document.getElementById("kpiOutOfStock"),
    drawerBackdrop: document.getElementById("matrixDrawerBackdrop"),
    drawer: document.getElementById("matrixDrawer"),
    drawerCloseBtn: document.getElementById("matrixDrawerCloseBtn"),
    drawerCancelBtn: document.getElementById("matrixDrawerCancelBtn"),
    drawerSaveBtn: document.getElementById("matrixDrawerSaveBtn"),
    drawerProductImg: document.getElementById("drawerProductImg"),
    drawerProductName: document.getElementById("drawerProductName"),
    drawerProductSub: document.getElementById("drawerProductSub"),
    drawerBody: document.getElementById("matrixDrawerBody")
  };

  async function loadProducts() {
    try {
      const url = `${AdminApi.ctx()}/admin/api/page-data/products?t=${Date.now()}`;
      allProducts = await AdminApi.fetchJson(url);
      calculateKpis();
      renderCategoryFilters();
      applyFilters();
    } catch (err) {
      console.error("Lỗi khi tải kho sản phẩm:", err);
      AdminToast.error("Không thể tải danh sách sản phẩm: " + err.message);
    }
  }

  function calculateKpis() {
    let totalUnits = 0;
    let lowStock = 0;
    let outOfStock = 0;

    for (const p of allProducts) {
      const st = Number(p.stock) || 0;
      totalUnits += st;
      if (st === 0) {
        outOfStock++;
      } else if (st <= 10) {
        lowStock++;
      }
    }

    if (elements.kpiTotalProducts) elements.kpiTotalProducts.textContent = allProducts.length.toLocaleString("vi-VN");
    if (elements.kpiTotalUnits) elements.kpiTotalUnits.textContent = totalUnits.toLocaleString("vi-VN");
    if (elements.kpiLowStock) {
      elements.kpiLowStock.textContent = lowStock.toLocaleString("vi-VN");
      elements.kpiLowStock.style.color = lowStock > 0 ? "var(--av2-status-warn)" : "var(--av2-ink-500)";
    }
    if (elements.kpiOutOfStock) {
      elements.kpiOutOfStock.textContent = outOfStock.toLocaleString("vi-VN");
      elements.kpiOutOfStock.style.color = outOfStock > 0 ? "var(--av2-status-danger)" : "var(--av2-ink-500)";
    }
  }

  function renderCategoryFilters() {
    const categories = ["ALL", ...new Set(allProducts.map(p => p.categoryName).filter(Boolean))];

    if (elements.categorySelect) {
      elements.categorySelect.innerHTML = categories.map(cat => {
        const label = cat === "ALL" ? "Tất cả danh mục" : cat;
        const selected = cat === activeCategory ? " selected" : "";
        return `<option value="${AdminApi.escapeHtml(cat)}"${selected}>${AdminApi.escapeHtml(label)}</option>`;
      }).join("");
      elements.categorySelect.onchange = () => {
        activeCategory = elements.categorySelect.value || "ALL";
        currentPage = 1;
        applyFilters();
      };
    }

    if (!elements.categoryRow) return;
    elements.categoryRow.innerHTML = categories.map(cat => {
      const label = cat === "ALL" ? "Tất cả danh mục" : cat;
      const isActive = cat === activeCategory;
      return `<button class="av2-chip ${isActive ? "is-active" : ""}" type="button" data-cat="${AdminApi.escapeHtml(cat)}">${AdminApi.escapeHtml(label)}</button>`;
    }).join("");

    elements.categoryRow.querySelectorAll("[data-cat]").forEach(btn => {
      btn.addEventListener("click", () => {
        activeCategory = btn.dataset.cat;
        currentPage = 1;
        renderCategoryFilters();
        applyFilters();
      });
    });
  }

  function applyFilters() {
    const q = (elements.searchInput?.value || "").trim().toLowerCase();

    filteredList = allProducts.filter(p => {
      // Status filter
      if (activeStatus === "ACTIVE" && p.stock <= 0) return false;
      if (activeStatus === "FEW_LEFT" && (p.stock <= 0 || p.stock > 10)) return false;
      if (activeStatus === "OUT_OF_STOCK" && p.stock > 0) return false;

      // Category filter
      if (activeCategory !== "ALL" && p.categoryName !== activeCategory) return false;

      // Search query
      if (q) {
        const hay = [p.name, p.categoryName, p.description, p.statusLabel].join(" ").toLowerCase();
        if (!hay.includes(q)) return false;
      }
      return true;
    });

    if (elements.countBadge) {
      elements.countBadge.textContent = `${filteredList.length} / ${allProducts.length} sản phẩm`;
    }

    renderTable();
    renderPagination();
  }

  function renderTable() {
    if (!elements.tableBody) return;

    if (!filteredList.length) {
      elements.tableBody.innerHTML = window.AdminTableTools
        ? AdminTableTools.emptyRow(8, "Không tìm thấy sản phẩm", "Thử thay đổi bộ lọc trạng thái, danh mục hoặc từ khóa SKU.")
        : `<tr><td colspan="8" style="text-align:center; padding:48px 0; color:var(--av2-ink-500);">Không tìm thấy sản phẩm phù hợp.</td></tr>`;
      return;
    }

    const start = (currentPage - 1) * PAGE_SIZE;
    const paged = filteredList.slice(start, start + PAGE_SIZE);

    elements.tableBody.innerHTML = paged.map((p, idx) => {
      const fallbackImg = `${AdminApi.ctx()}/images/admin/feature/nike-just-do-it.webp`;
      const img = AdminApi.safeUrl(p.imageUrl, fallbackImg);
      const stock = Number(p.stock) || 0;

      let stockBadgeCls = "av2-badge-neutral";
      let stockLabel = `${stock.toLocaleString("vi-VN")} đôi`;
      if (stock === 0) {
        stockBadgeCls = "av2-badge-danger";
        stockLabel = "Hết hàng";
      } else if (stock <= 10) {
        stockBadgeCls = "av2-badge-warn";
        stockLabel = `${stock.toLocaleString("vi-VN")} đôi`;
      }

      const colorsCount = p.colorNames ? p.colorNames.length : 0;
      const sizesCount = p.sizes ? p.sizes.length : 0;

      return `
        <tr data-product-id="${p.id}" data-id="${p.id}">
          <td style="font-family:var(--av2-font-mono); font-size:0.75rem; color:var(--av2-ink-500);">${start + idx + 1}</td>
          <td>
            <div style="display:flex; align-items:center; gap:12px;">
              <img class="av2-thumb-sq" src="${img}" alt="${AdminApi.escapeHtml(p.name)}" onerror="this.src='${fallbackImg}'" />
              <div>
                <a href="${AdminApi.ctx()}/admin/product/edit/${p.id}" style="font-weight:500; font-size:0.875rem; color:var(--av2-ink-950); text-decoration:none;">
                  ${AdminApi.escapeHtml(p.name)}
                </a>
                <div style="font-size:0.75rem; color:var(--av2-ink-500); font-family:var(--av2-font-mono);">NK-${String(p.id).padStart(4, "0")}</div>
              </div>
            </div>
          </td>
          <td style="color:var(--av2-ink-700); font-size:0.8125rem;">
            ${AdminApi.escapeHtml(p.categoryName || "Chưa phân loại")}
          </td>
          <td style="text-align:right; white-space:nowrap;">
            <div style="font-family:var(--av2-font-mono); font-weight:500;">${AdminApi.currency(p.salePrice || p.price)}</div>
            ${p.salePrice && p.salePrice < p.price ? `<div style="font-size:0.75rem; color:var(--av2-ink-500); text-decoration:line-through; font-family:var(--av2-font-mono);">${AdminApi.currency(p.price)}</div>` : ""}
          </td>
          <td style="text-align:right; font-family:var(--av2-font-mono); white-space:nowrap;">
            ${stock > 10 ? `<span style="color:var(--av2-ink-950); font-weight:500;">${stockLabel}</span>` : `<span class="av2-badge ${stockBadgeCls}">${stockLabel}</span>`}
          </td>
          <td>
            <div style="font-size:0.8125rem; color:var(--av2-ink-700); font-variant-numeric:tabular-nums;">
              ${colorsCount} màu · ${sizesCount} size
            </div>
          </td>
          <td>
            <span class="av2-badge ${AdminApi.badgeClass(p.statusLabel)}">${AdminApi.escapeHtml(p.statusLabel)}</span>
          </td>
          <td style="text-align:right;">
            <div style="display:inline-flex; align-items:center; gap:6px;">
              <button class="av2-btn av2-btn-outline av2-btn-sm" type="button" data-action="matrix" data-id="${p.id}">
                Điều chỉnh kho
              </button>
              <a class="av2-btn av2-btn-ghost av2-btn-sm" style="padding:0 8px;" href="${AdminApi.ctx()}/admin/product/edit/${p.id}" title="Sửa sản phẩm" aria-label="Sửa sản phẩm">
                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M17 3a2.85 2.83 0 1 1 4 4L7.5 20.5 2 22l1.5-5.5Z"/></svg>
              </a>
              <button class="av2-btn av2-btn-ghost av2-btn-sm" style="padding:0 8px; color:var(--av2-status-danger);" type="button" data-action="delete" data-id="${p.id}" title="Xóa sản phẩm" aria-label="Xóa sản phẩm">
                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 6h18"/><path d="M19 6v14c0 1-1 2-2 2H7c-1 0-2-1-2-2V6"/><path d="M8 6V4c0-1 1-2 2-2h4c1 0 2 1 2 2v2"/></svg>
              </button>
            </div>
          </td>
        </tr>
      `;
    }).join("");

    // Bind action buttons
    elements.tableBody.querySelectorAll("[data-action='matrix']").forEach(btn => {
      btn.addEventListener("click", () => openMatrixDrawer(Number(btn.dataset.id)));
    });

    elements.tableBody.querySelectorAll("[data-action='delete']").forEach(btn => {
      btn.addEventListener("click", () => deleteProduct(Number(btn.dataset.id)));
    });

    if (tableTools) tableTools.wireRowCheckboxes();
    if (window.AdminApi && typeof AdminApi.reveal === "function") AdminApi.reveal(elements.tableBody);
  }

  function renderPagination() {
    if (!elements.pagination) return;

    const totalPages = Math.ceil(filteredList.length / PAGE_SIZE);
    if (totalPages <= 1) {
      elements.pagination.innerHTML = "";
      return;
    }

    let html = "";
    if (currentPage > 1) {
      html += `<button class="av2-page-btn" type="button" data-page="${currentPage - 1}">&larr; Trước</button>`;
    }

    for (let p = 1; p <= totalPages; p++) {
      if (p === 1 || p === totalPages || (p >= currentPage - 1 && p <= currentPage + 1)) {
        html += `<button class="av2-page-btn ${p === currentPage ? "is-active" : ""}" type="button" data-page="${p}">${p}</button>`;
      } else if (p === currentPage - 2 || p === currentPage + 2) {
        html += `<span style="padding:0 4px; color:var(--av2-ink-400);">...</span>`;
      }
    }

    if (currentPage < totalPages) {
      html += `<button class="av2-page-btn" type="button" data-page="${currentPage + 1}">Sau &rarr;</button>`;
    }

    elements.pagination.innerHTML = html;
    elements.pagination.querySelectorAll("[data-page]").forEach(btn => {
      btn.addEventListener("click", () => {
        currentPage = Number(btn.dataset.page);
        renderTable();
        renderPagination();
      });
    });
  }

  async function openMatrixDrawer(productId) {
    if (!elements.drawerBackdrop) return;

    elements.drawerBackdrop.classList.add("is-open");
    const drawerEl = elements.drawerBackdrop.querySelector(".av2-drawer");
    if (drawerEl) drawerEl.classList.add("is-open");
    elements.drawerBody.innerHTML = `
      <div style="display:flex; flex-direction:column; gap:12px;">
        <div class="av2-skeleton" style="height:100px;"></div>
        <div class="av2-skeleton" style="height:100px;"></div>
      </div>
    `;

    try {
      const url = `${AdminApi.ctx()}/admin/api/products/${productId}/matrix`;
      activeMatrixData = await AdminApi.fetchJson(url);

      const fallbackImg = `${AdminApi.ctx()}/images/admin/feature/nike-just-do-it.webp`;
      elements.drawerProductImg.src = AdminApi.safeUrl(activeMatrixData.imageUrl, fallbackImg);
      elements.drawerProductName.textContent = activeMatrixData.productName;
      elements.drawerProductSub.textContent = `${activeMatrixData.categoryName} • Tổng tồn: ${activeMatrixData.totalStock} đôi`;

      renderMatrixContent(activeMatrixData);
    } catch (err) {
      console.error("Lỗi khi tải ma trận biến thể:", err);
      AdminToast.error("Không thể tải ma trận biến thể: " + err.message);
      closeMatrixDrawer();
    }
  }

  function renderMatrixContent(matrix) {
    if (!elements.drawerBody) return;

    if (!matrix.colorways || !matrix.colorways.length) {
      elements.drawerBody.innerHTML = `<div style="padding:24px; text-align:center; color:var(--av2-ink-500);">Sản phẩm này chưa có biến thể màu sắc hoặc kích cỡ nào.</div>`;
      return;
    }

    elements.drawerBody.innerHTML = matrix.colorways.map(cw => {
      const colorImg = AdminApi.safeUrl(cw.imageUrl, `${AdminApi.ctx()}/images/admin/feature/nike-just-do-it.webp`);
      const hex = cw.hexCode ? cw.hexCode : "#111111";

      const variantsHtml = (cw.variants || []).map(v => `
        <div class="av2-variant-cell" style="display:flex; align-items:center; justify-content:space-between; padding:8px 12px; background:var(--av2-surface-subtle); border-radius:var(--av2-radius-sm); border:1px solid var(--av2-hairline);">
          <div>
            <div style="font-weight:700; font-size:0.85rem;">Size ${AdminApi.escapeHtml(v.size)}</div>
            <div style="font-size:0.7rem; color:var(--av2-ink-500); font-family:var(--av2-font-mono);">SKU: ${AdminApi.escapeHtml(v.sku || "N/A")}</div>
          </div>
          <div style="display:flex; align-items:center; gap:6px;">
            <button class="av2-btn av2-btn-outline" type="button" style="padding:2px 8px; font-weight:700;" data-step="-1" data-variant-id="${v.variantId}">-</button>
            <input class="av2-input" type="number" min="0" value="${v.stock}" 
                   style="width:65px; text-align:center; padding:4px 6px; font-family:var(--av2-font-mono); font-weight:700;" 
                   data-variant-input="${v.variantId}" data-version="${v.version || 0}" />
            <button class="av2-btn av2-btn-outline" type="button" style="padding:2px 8px; font-weight:700;" data-step="1" data-variant-id="${v.variantId}">+</button>
          </div>
        </div>
      `).join("");

      return `
        <div style="margin-bottom:20px; background:var(--av2-surface-bezel); border:1px solid var(--av2-hairline); border-radius:var(--av2-radius-md); padding:16px;">
          <div style="display:flex; align-items:center; gap:10px; margin-bottom:12px;">
            <span style="width:14px; height:14px; border-radius:50%; background:${hex}; border:1px solid var(--av2-hairline-strong);"></span>
            <span style="font-weight:700; font-size:0.92rem; color:var(--av2-ink-950);">${AdminApi.escapeHtml(cw.colorName)}</span>
          </div>
          <div style="display:grid; grid-template-columns:repeat(auto-fit, minmax(200px, 1fr)); gap:10px;">
            ${variantsHtml}
          </div>
        </div>
      `;
    }).join("");

    // Bind step buttons
    elements.drawerBody.querySelectorAll("[data-step]").forEach(btn => {
      btn.addEventListener("click", () => {
        const step = Number(btn.dataset.step);
        const vId = btn.dataset.variantId;
        const input = elements.drawerBody.querySelector(`[data-variant-input='${vId}']`);
        if (input) {
          const current = Math.max(0, Number(input.value) || 0);
          input.value = Math.max(0, current + step);
        }
      });
    });
  }

  function closeMatrixDrawer() {
    if (elements.drawerBackdrop) {
      elements.drawerBackdrop.classList.remove("is-open");
      const drawerEl = elements.drawerBackdrop.querySelector(".av2-drawer");
      if (drawerEl) drawerEl.classList.remove("is-open");
    }
    activeMatrixData = null;
  }

  async function saveMatrixStock() {
    if (!activeMatrixData) return;

    const inputs = elements.drawerBody.querySelectorAll("[data-variant-input]");
    const items = [];

    inputs.forEach(inp => {
      const vId = Number(inp.dataset.variantInput);
      const stock = Math.max(0, Number(inp.value) || 0);
      const version = Number(inp.dataset.version) || 0;
      items.push({
        variantId: vId,
        stock: stock,
        expectedVersion: version
      });
    });

    try {
      elements.drawerSaveBtn.disabled = true;
      elements.drawerSaveBtn.innerHTML = `<span>Đang lưu...</span>`;

      const url = `${AdminApi.ctx()}/admin/api/products/${activeMatrixData.productId}/stock`;
      const updated = await AdminApi.fetchJson(url, {
        method: "PATCH",
        body: JSON.stringify({ items })
      });

      AdminToast.success("Đã cập nhật tồn kho biến thể thành công!");
      closeMatrixDrawer();

      // Refresh product in memory
      const p = allProducts.find(item => item.id === activeMatrixData.productId);
      if (p) {
        p.stock = updated.totalStock;
        p.statusLabel = updated.statusLabel;
      }
      calculateKpis();
      applyFilters();
    } catch (err) {
      console.error("Lỗi cập nhật tồn kho:", err);
      AdminToast.error("Không thể lưu tồn kho: " + err.message);
    } finally {
      elements.drawerSaveBtn.disabled = false;
      elements.drawerSaveBtn.innerHTML = `<span>Lưu cập nhật tồn kho</span>`;
    }
  }

  async function deleteProduct(productId) {
    const product = allProducts.find(p => p.id === productId);
    const name = product ? product.name : `#${productId}`;

    const ok = await AdminModal.confirm({
      title: "Xóa sản phẩm",
      message: `Bạn có chắc chắn muốn xóa sản phẩm "${name}" khỏi hệ thống? Thao tác này không thể hoàn tác.`,
      confirmText: "Xóa sản phẩm",
      cancelText: "Hủy",
      isDanger: true
    });
    if (!ok) return;

    try {
      const url = `${AdminApi.ctx()}/admin/api/products/${productId}`;
      await AdminApi.fetchJson(url, { method: "DELETE" });
      AdminToast.success(`Đã xóa sản phẩm "${name}" thành công.`);
      allProducts = allProducts.filter(p => p.id !== productId);
      calculateKpis();
      applyFilters();
    } catch (err) {
      console.error("Lỗi khi xóa sản phẩm:", err);
      AdminToast.error("Không thể xóa sản phẩm: " + err.message);
    }
  }

  function init() {
    // Search input
    elements.searchInput?.addEventListener("input", () => {
      currentPage = 1;
      applyFilters();
    });

    // Status tabs
    elements.statusTabs?.querySelectorAll("[data-status]").forEach(btn => {
      btn.addEventListener("click", () => {
        elements.statusTabs.querySelectorAll("[data-status]").forEach(c => c.classList.remove("is-active"));
        btn.classList.add("is-active");
        activeStatus = btn.dataset.status;
        currentPage = 1;
        applyFilters();
      });
    });

    // Drawer events
    elements.drawerCloseBtn?.addEventListener("click", closeMatrixDrawer);
    elements.drawerCancelBtn?.addEventListener("click", closeMatrixDrawer);
    elements.drawerSaveBtn?.addEventListener("click", saveMatrixStock);

    elements.drawerBackdrop?.addEventListener("click", (e) => {
      if (e.target === elements.drawerBackdrop) {
        closeMatrixDrawer();
      }
    });

    document.addEventListener("keydown", (e) => {
      if (e.key === "Escape" && elements.drawerBackdrop?.classList.contains("is-open")) {
        closeMatrixDrawer();
      }
    });

    initTableTools();

    const exportBtn = document.getElementById("exportProductsXlsxBtn");
    const exportLabel = document.getElementById("exportProductsXlsxLabel");

    function getSelectedProductIds() {
      return Array.from(document.querySelectorAll("#productTableBody input.av2-row-checkbox:checked"))
        .map(cb => cb.closest("tr")?.dataset.id)
        .filter(Boolean);
    }

    function refreshExportBtnLabel() {
      if (!exportLabel) return;
      const count = getSelectedProductIds().length;
      exportLabel.textContent = count > 0 ? `Xuất Excel (${count})` : "Xuất Excel (.xlsx)";
    }

    document.getElementById("productTable")?.addEventListener("change", (e) => {
      if (e.target && e.target.type === "checkbox") {
        refreshExportBtnLabel();
      }
    });

    exportBtn?.addEventListener("click", async () => {
      const params = new URLSearchParams();
      const selectedIds = getSelectedProductIds();
      if (selectedIds.length > 0) {
        params.set("ids", selectedIds.join(","));
      } else {
        if (activeStatus && activeStatus !== "ALL") params.set("status", activeStatus);
        if (activeCategory && activeCategory !== "ALL") params.set("category", activeCategory);
        const q = (elements.searchInput?.value || "").trim();
        if (q) params.set("q", q);
      }

      const prevText = exportLabel ? exportLabel.textContent : "";
      exportBtn.disabled = true;
      if (exportLabel) exportLabel.textContent = "Đang xuất...";
      try {
        const res = await fetch(`${AdminApi.ctx()}/admin/api/export/products.xlsx?${params.toString()}`, {
          method: "GET",
          credentials: "same-origin"
        });
        if (!res.ok) {
          let errMsg = `Lỗi xuất Excel (${res.status})`;
          try { const j = await res.json(); if (j.message) errMsg = j.message; } catch (_) {}
          throw new Error(errMsg);
        }
        const blob = await res.blob();
        const cd = res.headers.get("Content-Disposition") || "";
        const match = /filename="([^"]+)"/.exec(cd);
        const filename = match ? match[1] : "nike-direct-products.xlsx";
        const url = URL.createObjectURL(blob);
        const a = document.createElement("a");
        a.href = url;
        a.download = filename;
        document.body.appendChild(a);
        a.click();
        document.body.removeChild(a);
        URL.revokeObjectURL(url);
        AdminToast.success(`Đã xuất tệp Excel "${filename}".`);
      } catch (err) {
        console.error("Product Excel export failed:", err);
        AdminToast.error(err.message || "Không thể xuất tệp Excel sản phẩm.");
      } finally {
        exportBtn.disabled = false;
        if (exportLabel) exportLabel.textContent = prevText || "Xuất Excel (.xlsx)";
        refreshExportBtnLabel();
      }
    });

    loadProducts();
  }

  init();
})();
