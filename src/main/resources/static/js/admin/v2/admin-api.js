/**
 * NIKE ADMIN V2 — CORE API & SECURITY UTILITIES (admin-api.js)
 */
(function (root) {
  function getContextPath() {
    const runtime = document.getElementById("appRuntime");
    if (runtime && runtime.dataset.appCtx) {
      return runtime.dataset.appCtx.replace(/\/$/, "");
    }
    return (window.APP_CTX || "").replace(/\/$/, "");
  }

  function getCsrf() {
    const runtime = document.getElementById("appRuntime");
    if (runtime && runtime.dataset.csrfToken && runtime.dataset.csrfHeader) {
      return {
        token: runtime.dataset.csrfToken,
        headerName: runtime.dataset.csrfHeader
      };
    }
    return window.APP_CSRF || {};
  }

  function csrfHeaders() {
    const csrf = getCsrf();
    if (csrf.token && csrf.headerName) {
      return { [csrf.headerName]: csrf.token };
    }
    return {};
  }

  function escapeHtml(str) {
    if (str == null) return "";
    return String(str)
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;")
      .replace(/"/g, "&quot;")
      .replace(/'/g, "&#39;");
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
    if (s.includes("DELIVERED") || s.includes("SUCCESS") || s.includes("ACTIVE") || s.includes("PAID") || s.includes("ĐÃ GIAO")) {
      return "av2-badge-success";
    }
    if (s.includes("PROCESSING") || s.includes("SHIPPING") || s.includes("PENDING") || s.includes("SCHEDULED") || s.includes("ĐANG")) {
      return "av2-badge-warn";
    }
    if (s.includes("CANCELLED") || s.includes("FAILED") || s.includes("LOCKED") || s.includes("EXPIRED") || s.includes("HỦY")) {
      return "av2-badge-danger";
    }
    if (s.includes("INFO") || s.includes("NEW")) {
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

  root.AdminApi = {
    ctx: getContextPath,
    csrfHeaders,
    escapeHtml,
    safeUrl,
    currency,
    badgeClass,
    fetchJson
  };
})(window);
