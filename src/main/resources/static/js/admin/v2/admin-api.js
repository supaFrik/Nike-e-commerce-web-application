/**
 * NIKE ADMIN V2 — CORE API & SECURITY UTILITIES (admin-api.js)
 */
(function (root) {
  function getContextPath() {
    return window.NikeRuntime.ctx();
  }

  function csrfHeaders() {
    return window.NikeRuntime.csrfHeaders();
  }

  function escapeHtml(str) {
    return window.NikeRuntime.escapeHtml(str);
  }

  function safeUrl(url) {
    if (!url) return "";
    const clean = String(url).trim();
    if (/^(https?:|\/|blob:|data:image\/(png|jpeg|webp|gif);base64,)/i.test(clean)) {
      if (clean.startsWith("//") || clean.includes("data:image/svg+xml")) {
        return "";
      }
      return clean;
    }
    return "";
  }

  function currency(amount) {
    const n = Math.round(Number(amount) || 0);
    return n.toLocaleString("vi-VN") + "₫";
  }

  function badgeClass(status) {
    const s = String(status || "").toUpperCase();
    if (s.includes("DELIVERED") || s.includes("SUCCESS") || s.includes("ACTIVE") || s.includes("PAID") || s.includes("ĐÃ GIAO") || s.includes("ĐANG BÁN") || s.includes("CÒN HÀNG") || s.includes("ĐÃ GIẢI QUYẾT")) {
      return "av2-badge-success";
    }
    if (s.includes("CANCELLED") || s.includes("FAILED") || s.includes("LOCKED") || s.includes("EXPIRED") || s.includes("HỦY") || s.includes("HẾT HÀNG") || s.includes("NGỪNG")) {
      return "av2-badge-danger";
    }
    if (s.includes("PROCESSING") || s.includes("SHIPPING") || s.includes("PENDING") || s.includes("SCHEDULED") || s.includes("CHỜ") || s.includes("ĐANG XỬ LÝ") || s.includes("ĐANG GIAO") || s.includes("SẮP HẾT")) {
      return "av2-badge-warn";
    }
    if (s.includes("INFO") || s.includes("NEW") || s.includes("MỚI")) {
      return "av2-badge-info";
    }
    return "av2-badge-neutral";
  }

  async function fetchJson(url, options = {}) {
    const defaultHeaders = {
      "Accept": "application/json",
      ...csrfHeaders()
    };

    if (options.body && !(options.body instanceof FormData)) {
      defaultHeaders["Content-Type"] = "application/json";
    }

    const mergedOptions = {
      ...options,
      headers: {
        ...defaultHeaders,
        ...(options.headers || {})
      }
    };

    const res = await fetch(url, mergedOptions);
    if (!res.ok) {
      let errorData;
      try {
        errorData = await res.json();
      } catch (e) {
        errorData = { message: res.statusText || "Lỗi yêu cầu máy chủ." };
      }
      const err = new Error(errorData.message || "Lỗi thao tác.");
      err.status = res.status;
      err.data = errorData;
      throw err;
    }

    if (res.status === 204) {
      return null;
    }
    return res.json();
  }

  /**
   * Generate layout-matched table skeleton rows.
   * colTypes: array of tokens — 'id' | 'media' | 'avatar' | 'text' | 'text-sm' | 'badge' | 'num' | 'action'
   */
  function skeletonRows(colTypes, rowCount) {
    const count = Math.max(1, Number(rowCount) || 5);
    const cols = Array.isArray(colTypes) && colTypes.length ? colTypes : ["id", "text", "badge", "num", "action"];
    const cellHtml = (type, r) => {
      const w = 55 + ((r * 17) % 35);
      switch (type) {
        case "id":
          return `<td><span class="av2-skeleton av2-sk-line" style="width:44px;"></span></td>`;
        case "media":
          return `<td><div class="av2-sk-cell-media"><span class="av2-skeleton av2-sk-thumb"></span><div class="av2-sk-stack"><span class="av2-skeleton av2-sk-line" style="width:${w}%;"></span><span class="av2-skeleton av2-sk-line-sm" style="width:42%;"></span></div></div></td>`;
        case "avatar":
          return `<td><div class="av2-sk-cell-media"><span class="av2-skeleton av2-sk-avatar"></span><div class="av2-sk-stack"><span class="av2-skeleton av2-sk-line" style="width:${w}%;"></span><span class="av2-skeleton av2-sk-line-sm" style="width:48%;"></span></div></div></td>`;
        case "badge":
          return `<td><span class="av2-skeleton av2-sk-badge"></span></td>`;
        case "num":
          return `<td style="text-align:right;"><span class="av2-skeleton av2-sk-line" style="width:76px; margin-left:auto;"></span></td>`;
        case "action":
          return `<td style="text-align:right;"><span class="av2-skeleton av2-sk-btn" style="margin-left:auto;"></span></td>`;
        case "text-sm":
          return `<td><span class="av2-skeleton av2-sk-line-sm" style="width:${Math.max(40, w - 10)}%;"></span></td>`;
        default:
          return `<td><span class="av2-skeleton av2-sk-line" style="width:${w}%;"></span></td>`;
      }
    };
    let html = "";
    for (let r = 0; r < count; r++) {
      html += `<tr class="av2-sk-row" aria-hidden="true">${cols.map((t) => cellHtml(t, r)).join("")}</tr>`;
    }
    return html;
  }

  function reveal(el) {
    if (!el) return;
    el.classList.remove("av2-fade-in");
    void el.offsetWidth;
    el.classList.add("av2-fade-in");
  }

  root.AdminApi = {
    ctx: getContextPath,
    csrfHeaders,
    escapeHtml,
    safeUrl,
    currency,
    badgeClass,
    fetchJson,
    skeletonRows,
    reveal
  };
})(window);
