(function () {
  const runtime = document.getElementById("appRuntime");
  const ctxValue = runtime ? (runtime.dataset.appCtx || "") : (window.APP_CTX || "");
  const csrfToken = runtime ? (runtime.dataset.csrfToken || "") : (window.APP_CSRF?.token || "");
  const csrfHeader = runtime ? (runtime.dataset.csrfHeader || "") : (window.APP_CSRF?.headerName || "");

  if (runtime) {
    window.APP_CTX = ctxValue;
    window.APP_CSRF = {
      token: csrfToken,
      headerName: csrfHeader
    };
  }

  function ctx() {
    return (window.APP_CTX || ctxValue || "").replace(/\/$/, "");
  }

  function csrfHeaders() {
    const token = window.APP_CSRF?.token || document.querySelector('meta[name="_csrf"]')?.getAttribute("content");
    const headerName = window.APP_CSRF?.headerName || document.querySelector('meta[name="_csrf_header"]')?.getAttribute("content");
    return token && headerName ? { [headerName]: token } : {};
  }

  function escapeHtml(value) {
    if (value == null) return "";
    return String(value)
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;")
      .replace(/"/g, "&quot;")
      .replace(/'/g, "&#39;");
  }

  function resolveImagePath(path) {
    const normalized = String(path || "").trim();
    if (!normalized) return "";
    if (/^\/https?:\/\//i.test(normalized)) return normalized.slice(1);
    if (/^(blob:|data:|https?:)/i.test(normalized)) return normalized;
    const base = ctx();
    return normalized.startsWith("/") ? `${base}${normalized}` : `${base}/${normalized}`;
  }

  function formatVnd(value) {
    const n = Math.round(Number(value) || 0);
    return n.toLocaleString("vi-VN") + "₫";
  }

  window.NikeRuntime = {
    ctx,
    csrfHeaders,
    escapeHtml,
    resolveImagePath,
    formatVnd
  };
})();
