/**
 * NIKE ADMIN V2 — SONNER-STYLE STACKED TOAST NOTIFICATIONS (admin-toast.js)
 * Hardened with WCAG AA ARIA Live status announcements
 */
(function (root) {
  let container = null;

  function ensureContainer() {
    if (!container || !document.body.contains(container)) {
      container = document.createElement("div");
      container.className = "av2-toast-container";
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

    const dot = document.createElement("span");
    dot.className = "av2-toast-dot";
    dot.setAttribute("aria-hidden", "true");

    const msg = document.createElement("span");
    msg.className = "av2-toast-msg";
    msg.textContent = message;

    toast.appendChild(dot);
    toast.appendChild(msg);
    parent.appendChild(toast);

    const timer = setTimeout(() => {
      dismiss(toast);
    }, duration);

    toast.addEventListener("click", () => {
      clearTimeout(timer);
      dismiss(toast);
    });
  }

  function dismiss(toast) {
    toast.classList.add("is-closing");
    toast.addEventListener("transitionend", () => {
      toast.remove();
    });
  }

  root.AdminToast = {
    show,
    success: (msg, dur) => show(msg, "success", dur),
    error: (msg, dur) => show(msg, "error", dur || 4500),
    warn: (msg, dur) => show(msg, "warn", dur),
    info: (msg, dur) => show(msg, "info", dur)
  };
})(window);
