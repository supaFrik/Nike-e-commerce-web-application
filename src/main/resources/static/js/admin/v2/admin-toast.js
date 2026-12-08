/**
 * NIKE DIRECT ADMIN V2 — OFFICIAL SHADCN SONNER TOASTS (admin-toast.js)
 * Uses crisp 16x16 SVG status icons (CircleCheck, Info, TriangleAlert, OctagonX)
 */
(function (root) {
  "use strict";

  let container = null;

  const ICONS = {
    success: `<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="10"/><path d="m9 12 2 2 4-4"/></svg>`,
    error: `<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><polygon points="7.86 2 16.14 2 22 7.86 22 16.14 16.14 22 7.86 22 2 16.14 2 7.86 7.86 2"/><path d="m15 9-6 6"/><path d="m9 9 6 6"/></svg>`,
    warn: `<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m21.73 18-8-14a2 2 0 0 0-3.48 0l-8 14A2 2 0 0 0 4 21h16a2 2 0 0 0 1.73-3Z"/><path d="M12 9v4"/><path d="M12 17h.01"/></svg>`,
    info: `<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="10"/><path d="M12 16v-4"/><path d="M12 8h.01"/></svg>`
  };

  function ensureContainer() {
    if (!container || !document.body.contains(container)) {
      container = document.createElement("div");
      container.className = "av2-toast-container";
      container.setAttribute("data-slot", "sonner");
      container.setAttribute("role", "status");
      container.setAttribute("aria-live", "polite");
      container.setAttribute("aria-atomic", "true");
      document.body.appendChild(container);
    }
    return container;
  }

  function show(message, type = "info", duration = 3500) {
    const parent = ensureContainer();
    const toast = document.createElement("div");
    toast.className = `av2-toast av2-toast-${type}`;
    toast.setAttribute("role", type === "error" ? "alert" : "status");

    const icon = document.createElement("span");
    icon.className = "av2-toast-icon";
    icon.innerHTML = ICONS[type] || ICONS.info;

    const msg = document.createElement("span");
    msg.className = "av2-toast-msg";
    msg.textContent = message;

    toast.appendChild(icon);
    toast.appendChild(msg);
    parent.appendChild(toast);

    const timer = setTimeout(() => dismiss(toast), duration);

    toast.addEventListener("click", () => {
      clearTimeout(timer);
      dismiss(toast);
    });
  }

  function dismiss(toast) {
    toast.classList.add("is-closing");
    toast.addEventListener("transitionend", () => toast.remove(), { once: true });
    setTimeout(() => {
      if (toast.isConnected) toast.remove();
    }, 300);
  }

  root.AdminToast = {
    show,
    success: (msg, dur) => show(msg, "success", dur),
    error: (msg, dur) => show(msg, "error", dur || 4500),
    warn: (msg, dur) => show(msg, "warn", dur),
    info: (msg, dur) => show(msg, "info", dur)
  };
})(window);
