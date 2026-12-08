/**
 * NIKE DIRECT ADMIN V2 — OFFICIAL SHADCN/UI V4 NOVA DIALOG & ALERT DIALOG (admin-modal.js)
 * Features bg-black/10 blur overlay, rounded-xl popover, top-right ghost XIcon, bg-muted/50 footer
 */
(function (root) {
  "use strict";

  let modalContainer = null;
  let activeResolve = null;
  let previousActiveElement = null;

  const FOCUSABLE_SELECTOR = [
    "button:not([disabled])",
    "a[href]",
    'input:not([disabled]):not([type="hidden"])',
    "select:not([disabled])",
    "textarea:not([disabled])",
    '[tabindex]:not([tabindex="-1"])'
  ].join(", ");

  function ensureModalContainer() {
    if (!modalContainer || !document.body.contains(modalContainer)) {
      modalContainer = document.createElement("div");
      modalContainer.id = "av2ModalContainer";
      modalContainer.className = "av2-modal-backdrop";
      modalContainer.setAttribute("data-slot", "dialog-overlay");
      modalContainer.setAttribute("role", "dialog");
      modalContainer.setAttribute("aria-modal", "true");
      modalContainer.setAttribute("aria-hidden", "true");
      document.body.appendChild(modalContainer);

      modalContainer.addEventListener("click", (e) => {
        if (e.target === modalContainer) handleCancel();
      });
    }
    return modalContainer;
  }

  function handleKeydown(e) {
    if (!modalContainer || !modalContainer.classList.contains("is-open")) return;

    if (e.key === "Escape") {
      e.preventDefault();
      handleCancel();
      return;
    }

    if (e.key === "Tab") {
      const modal = modalContainer.querySelector(".av2-modal");
      if (!modal) return;
      const focusables = Array.from(modal.querySelectorAll(FOCUSABLE_SELECTOR)).filter(
        (el) => el.offsetParent !== null && window.getComputedStyle(el).visibility !== "hidden"
      );
      if (!focusables.length) {
        e.preventDefault();
        return;
      }
      const firstEl = focusables[0];
      const lastEl = focusables[focusables.length - 1];
      if (e.shiftKey) {
        if (document.activeElement === firstEl || !modal.contains(document.activeElement)) {
          e.preventDefault();
          lastEl.focus();
        }
      } else if (document.activeElement === lastEl || !modal.contains(document.activeElement)) {
        e.preventDefault();
        firstEl.focus();
      }
    }
  }

  function handleCancel() {
    if (activeResolve) {
      activeResolve(false);
      activeResolve = null;
    }
    close();
  }

  function close() {
    if (modalContainer) {
      modalContainer.classList.remove("is-open");
      modalContainer.setAttribute("aria-hidden", "true");
      document.body.style.overflow = "";
    }
    document.removeEventListener("keydown", handleKeydown);
    if (previousActiveElement && typeof previousActiveElement.focus === "function") {
      try {
        previousActiveElement.focus();
      } catch (err) {}
      previousActiveElement = null;
    }
  }

  function confirm(opts = {}) {
    const {
      title = "Xác nhận hành động",
      message = "Bạn có chắc chắn muốn thực hiện thao tác này?",
      confirmText = "Xác nhận",
      cancelText = "Hủy",
      isDanger = false,
      requireReason = false,
      reasonPlaceholder = "Nhập lý do..."
    } = opts;

    const esc = (v) => (root.AdminApi ? root.AdminApi.escapeHtml(v) : String(v ?? ""));
    previousActiveElement = document.activeElement;
    const container = ensureModalContainer();
    const confirmBtnClass = isDanger ? "av2-btn-destructive" : "av2-btn-primary";

    container.innerHTML = `
      <div class="av2-modal" data-slot="dialog-content" role="document">
        <button type="button" class="av2-modal-close" id="av2ModalCloseX" aria-label="Đóng hộp thoại">
          <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M18 6 6 18"/><path d="m6 6 12 12"/></svg>
        </button>
        <div class="av2-modal-core">
          <div class="av2-modal-header" data-slot="dialog-header">
            <h3 class="av2-modal-title" data-slot="dialog-title">${esc(title)}</h3>
            <p class="av2-modal-body" data-slot="dialog-description" style="margin:0;">${esc(message)}</p>
          </div>
          ${
            requireReason
              ? `<div class="av2-form-group">
                   <input type="text" id="av2ModalReasonInput" class="av2-input" placeholder="${esc(reasonPlaceholder)}">
                 </div>`
              : ""
          }
          <div class="av2-modal-footer" data-slot="dialog-footer">
            <button type="button" class="av2-btn av2-btn-outline" id="av2ModalCancelBtn">${esc(cancelText)}</button>
            <button type="button" class="av2-btn ${confirmBtnClass}" id="av2ModalConfirmBtn">${esc(confirmText)}</button>
          </div>
        </div>
      </div>
    `;

    return new Promise((resolve) => {
      activeResolve = resolve;
      container.classList.add("is-open");
      container.setAttribute("aria-hidden", "false");
      document.body.style.overflow = "hidden";

      document.removeEventListener("keydown", handleKeydown);
      document.addEventListener("keydown", handleKeydown);

      const closeX = container.querySelector("#av2ModalCloseX");
      const cancelBtn = container.querySelector("#av2ModalCancelBtn");
      const confirmBtn = container.querySelector("#av2ModalConfirmBtn");
      const reasonInput = container.querySelector("#av2ModalReasonInput");

      closeX?.addEventListener("click", handleCancel);
      cancelBtn?.addEventListener("click", handleCancel);

      confirmBtn?.addEventListener("click", () => {
        let result = true;
        if (requireReason) {
          const reasonVal = reasonInput ? reasonInput.value.trim() : "";
          if (!reasonVal) {
            if (reasonInput) {
              reasonInput.setAttribute("aria-invalid", "true");
              reasonInput.focus();
            }
            return;
          }
          result = { confirmed: true, reason: reasonVal };
        }
        resolve(result);
        activeResolve = null;
        close();
      });

      reasonInput?.addEventListener("input", () => {
        reasonInput.removeAttribute("aria-invalid");
      });

      requestAnimationFrame(() => {
        if (reasonInput) reasonInput.focus();
        else if (cancelBtn) cancelBtn.focus();
      });
    });
  }

  root.AdminModal = { confirm, close };
})(window);
