/**
 * NIKE ADMIN V2 — PROMOTIONS & COUPON CONTROLS (coupons.js)
 */
(function () {
  "use strict";

  let coupons = [];
  let currentFilter = "ALL";

  const elements = {
    tableBody: document.getElementById("couponTableBody"),
    search: document.getElementById("couponSearch"),
    filterTabs: document.getElementById("couponStatusFilter"),
    countBadge: document.getElementById("couponCountBadge"),
    kpiTotal: document.getElementById("kpiTotalCoupons"),
    kpiActive: document.getElementById("kpiActiveCoupons"),
    kpiInactive: document.getElementById("kpiInactiveCoupons"),
    kpiUsage: document.getElementById("kpiTotalUsage"),
    openDrawerBtn: document.getElementById("openCreateCouponBtn"),
    drawerBackdrop: document.getElementById("couponDrawerBackdrop"),
    closeDrawerBtn: document.getElementById("couponDrawerCloseBtn"),
    cancelDrawerBtn: document.getElementById("couponDrawerCancelBtn"),
    submitBtn: document.getElementById("couponDrawerSubmitBtn"),
    codeInp: document.getElementById("formCouponCode"),
    descInp: document.getElementById("formCouponDesc"),
    typeInp: document.getElementById("formDiscountType"),
    valInp: document.getElementById("formDiscountValue"),
    minOrderInp: document.getElementById("formMinOrder"),
    maxDiscountInp: document.getElementById("formMaxDiscount"),
    startDateInp: document.getElementById("formStartDate"),
    endDateInp: document.getElementById("formEndDate"),
    limitInp: document.getElementById("formUsageLimit")
  };

  async function loadCoupons() {
    try {
      const url = `${AdminApi.ctx()}/api/coupons/admin/list`;
      coupons = await AdminApi.fetchJson(url);
      updateKpis();
      renderTable();
    } catch (err) {
      console.error("Lỗi tải danh sách coupon:", err);
      AdminToast.error("Không thể tải danh sách coupon: " + err.message);
    }
  }

  function updateKpis() {
    let active = 0;
    let inactive = 0;
    let totalUsage = 0;

    for (const c of coupons) {
      if (Boolean(c.active)) active++;
      else inactive++;
      totalUsage += Number(c.usageCount) || 0;
    }

    if (elements.kpiTotal) elements.kpiTotal.textContent = coupons.length.toLocaleString("vi-VN");
    if (elements.kpiActive) elements.kpiActive.textContent = active.toLocaleString("vi-VN");
    if (elements.kpiInactive) elements.kpiInactive.textContent = inactive.toLocaleString("vi-VN");
    if (elements.kpiUsage) elements.kpiUsage.textContent = totalUsage.toLocaleString("vi-VN");
  }

  function renderTable() {
    if (!elements.tableBody) return;

    const q = (elements.search?.value || "").trim().toLowerCase();

    const filtered = coupons.filter(c => {
      if (currentFilter === "ACTIVE" && !c.active) return false;
      if (currentFilter === "INACTIVE" && c.active) return false;
      if (q) {
        const hay = [c.code, c.description, c.discountType].join(" ").toLowerCase();
        if (!hay.includes(q)) return false;
      }
      return true;
    });

    if (elements.countBadge) {
      elements.countBadge.textContent = `${filtered.length} / ${coupons.length} mã`;
    }

    if (!filtered.length) {
      elements.tableBody.innerHTML = `
        <tr><td colspan="7" style="text-align:center; padding:36px 0; color:var(--av2-ink-500);">Không có mã ưu đãi nào phù hợp.</td></tr>
      `;
      return;
    }

    elements.tableBody.innerHTML = filtered.map(c => {
      const isPercent = c.discountType === "PERCENTAGE";
      const valStr = isPercent ? `${c.discountValue}%` : AdminApi.currency(c.discountValue);
      const minOrderStr = c.minimumOrderAmount ? `Đơn từ ${AdminApi.currency(c.minimumOrderAmount)}` : "Mọi đơn hàng";
      const maxDiscountStr = c.maximumDiscount ? `Tối đa ${AdminApi.currency(c.maximumDiscount)}` : "Không trần";

      const start = c.startDate ? c.startDate.replace("T", " ").substring(0, 16) : "";
      const end = c.endDate ? c.endDate.replace("T", " ").substring(0, 16) : "";

      const usageStr = `${c.usageCount || 0} / ${c.usageLimit != null ? c.usageLimit : "&infin;"}`;
      const isActive = Boolean(c.active);

      return `
        <tr>
          <td>
            <div style="display:flex; align-items:center; gap:8px;">
              <code style="font-family:var(--av2-font-mono); font-weight:800; font-size:0.95rem; background:var(--av2-surface-subtle); padding:3px 8px; border-radius:4px; letter-spacing:0.04em;">
                ${AdminApi.escapeHtml(c.code)}
              </code>
            </div>
          </td>
          <td>
            <div style="font-weight:600; font-size:0.86rem; color:var(--av2-ink-950);">${AdminApi.escapeHtml(c.description || "Ưu đãi trực tiếp")}</div>
            <div style="font-size:0.75rem; color:var(--av2-ink-500);">${isPercent ? "Tỷ lệ phần trăm" : "Cố định VNĐ"}</div>
          </td>
          <td>
            <span class="av2-badge ${isPercent ? "av2-badge-info" : "av2-badge-success"}" style="font-weight:700;">
              -${valStr}
            </span>
          </td>
          <td style="font-size:0.8rem; color:var(--av2-ink-700);">
            <div>${minOrderStr}</div>
            <div style="font-size:0.72rem; color:var(--av2-ink-400);">${maxDiscountStr}</div>
          </td>
          <td style="font-size:0.76rem; font-family:var(--av2-font-mono); color:var(--av2-ink-600);">
            <div>${start}</div>
            <div>&darr;</div>
            <div>${end}</div>
          </td>
          <td style="text-align:center; font-family:var(--av2-font-mono); font-weight:700;">
            ${usageStr}
          </td>
          <td>
            <button class="av2-btn ${isActive ? "av2-btn-outline" : "av2-btn-secondary"}" 
                    style="font-size:0.75rem; padding:3px 10px;" 
                    type="button" data-action="toggle" data-id="${c.id}">
              <span class="av2-eyebrow-dot" style="background:${isActive ? "#22c55e" : "#ef4444"}; width:6px; height:6px;"></span>
              <span>${isActive ? "Hoạt động" : "Tạm dừng"}</span>
            </button>
          </td>
          <td style="text-align:right;">
            <button class="av2-btn av2-btn-outline" style="font-size:0.75rem; padding:4px 8px; color:var(--av2-status-danger);" type="button" data-action="delete" data-id="${c.id}" data-code="${AdminApi.escapeHtml(c.code)}">
              Xóa
            </button>
          </td>
        </tr>
      `;
    }).join("");

    // Bind action listeners
    elements.tableBody.querySelectorAll("[data-action='toggle']").forEach(btn => {
      btn.addEventListener("click", () => toggleCoupon(Number(btn.dataset.id)));
    });

    elements.tableBody.querySelectorAll("[data-action='delete']").forEach(btn => {
      btn.addEventListener("click", () => deleteCoupon(Number(btn.dataset.id), btn.dataset.code));
    });
  }

  async function toggleCoupon(id) {
    try {
      const url = `${AdminApi.ctx()}/api/coupons/admin/${id}/toggle-active`;
      const updated = await AdminApi.fetchJson(url, { method: "PATCH" });
      AdminToast.success(`Mã ${updated.code} hiện đã ${updated.active ? "KÍCH HOẠT" : "TẠM DỪNG"}.`);
      const c = coupons.find(item => item.id === id);
      if (c) c.active = updated.active;
      updateKpis();
      renderTable();
    } catch (err) {
      console.error("Lỗi toggle coupon:", err);
      AdminToast.error("Không thể thay đổi trạng thái mã: " + err.message);
    }
  }

  async function deleteCoupon(id, code) {
    const ok = await AdminModal.confirm({
      title: "Xóa mã giảm giá",
      message: `Bạn có chắc chắn muốn xóa mã giảm giá "${code}" khỏi hệ thống?`,
      confirmText: "Xóa mã",
      cancelText: "Hủy",
      isDanger: true
    });
    if (!ok) return;

    try {
      const url = `${AdminApi.ctx()}/api/coupons/admin/${id}`;
      await AdminApi.fetchJson(url, { method: "DELETE" });
      AdminToast.success(`Đã xóa mã "${code}" thành công.`);
      coupons = coupons.filter(item => item.id !== id);
      updateKpis();
      renderTable();
    } catch (err) {
      console.error("Lỗi xóa coupon:", err);
      AdminToast.error("Không thể xóa mã giảm giá: " + err.message);
    }
  }

  function openCreateDrawer() {
    elements.codeInp.value = "";
    elements.descInp.value = "";
    elements.valInp.value = "";
    elements.minOrderInp.value = "0";
    elements.maxDiscountInp.value = "";
    elements.limitInp.value = "";

    const now = new Date();
    const nextMonth = new Date(Date.now() + 30 * 24 * 60 * 60 * 1000);
    elements.startDateInp.value = now.toISOString().slice(0, 16);
    elements.endDateInp.value = nextMonth.toISOString().slice(0, 16);

    elements.drawerBackdrop.classList.add("is-open");
    elements.codeInp.focus();
  }

  function closeCreateDrawer() {
    elements.drawerBackdrop.classList.remove("is-open");
  }

  async function submitCreateCoupon() {
    const code = (elements.codeInp.value || "").trim().toUpperCase();
    if (!code) {
      AdminToast.error("Vui lòng nhập mã ưu đãi.");
      elements.codeInp.focus();
      return;
    }

    const val = Number(elements.valInp.value);
    if (!val || val <= 0) {
      AdminToast.error("Giá trị giảm giá phải lớn hơn 0.");
      elements.valInp.focus();
      return;
    }

    const payload = {
      code,
      description: (elements.descInp.value || "").trim(),
      discountType: elements.typeInp.value,
      discountValue: val,
      minimumOrderAmount: Number(elements.minOrderInp.value) || 0,
      maximumDiscount: elements.maxDiscountInp.value ? Number(elements.maxDiscountInp.value) : null,
      startDate: elements.startDateInp.value ? elements.startDateInp.value + ":00" : null,
      endDate: elements.endDateInp.value ? elements.endDateInp.value + ":00" : null,
      usageLimit: elements.limitInp.value ? Number(elements.limitInp.value) : null
    };

    try {
      elements.submitBtn.disabled = true;
      elements.submitBtn.innerHTML = `<span>Đang tạo...</span>`;

      const url = `${AdminApi.ctx()}/api/coupons/admin/create`;
      await AdminApi.fetchJson(url, {
        method: "POST",
        body: JSON.stringify(payload)
      });

      AdminToast.success(`Mã giảm giá "${code}" đã được kích hoạt thành công!`);
      closeCreateDrawer();
      await loadCoupons();
    } catch (err) {
      console.error("Lỗi tạo coupon:", err);
      AdminToast.error("Không thể tạo coupon: " + err.message);
    } finally {
      elements.submitBtn.disabled = false;
      elements.submitBtn.innerHTML = `<span>Khởi tạo mã</span>`;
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

    if (elements.drawerBackdrop) {
      elements.openDrawerBtn?.addEventListener("click", openCreateDrawer);
    }
    elements.closeDrawerBtn?.addEventListener("click", closeCreateDrawer);
    elements.cancelDrawerBtn?.addEventListener("click", closeCreateDrawer);
    elements.submitBtn?.addEventListener("click", submitCreateCoupon);

    elements.drawerBackdrop?.addEventListener("click", (e) => {
      if (e.target === elements.drawerBackdrop) closeCreateDrawer();
    });

    document.addEventListener("keydown", (e) => {
      if (e.key === "Escape" && elements.drawerBackdrop?.classList.contains("is-open")) {
        closeCreateDrawer();
      }
    });

    loadCoupons();
  }

  init();
})();
