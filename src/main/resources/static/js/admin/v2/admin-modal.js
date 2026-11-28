/**
 * NIKE ADMIN V2 — BESPOKE DOUBLE-BEZEL HARDWARE MODAL (admin-modal.js)
 * High-performance, Accessible Confirmation & Prompt Modals replacing native browser alerts
 */
(function (root) {
  let modalContainer = null;
  let activeResolve = null;
  let previousActiveElement = null;

  const FOCUSABLE_SELECTOR = [
    'button:not([disabled])',
    'a[href]',
    'input:not([disabled]):not([type="hidden"])',
    'select:not([disabled])',
    'textarea:not([disabled])',
    '[tabindex]:not([tabindex="-1"])'
  ].join(', ');

  function ensureModalContainer() {
    if (!modalContainer || !document.body.contains(modalContainer)) {
      modalContainer = document.createElement("div");
      modalContainer.id = "av2ModalContainer";
      modalContainer.className = "av2-modal-backdrop";
      modalContainer.setAttribute("role", "dialog");
      modalContainer.setAttribute("aria-modal", "true");
      modalContainer.setAttribute("aria-hidden", "true");
      document.body.appendChild(modalContainer);

      modalContainer.addEventListener("click", (e) => {
        if (e.target === modalContainer) {
          handleCancel();
        }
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
        el => el.offsetParent !== null && window.getComputedStyle(el).visibility !== "hidden"
      );

      if (focusables.length === 0) {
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
      } else {
        if (document.activeElement === lastEl || !modal.contains(document.activeElement)) {
          e.preventDefault();
          firstEl.focus();
        }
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

  /**
   * Show a double-bezel confirmation modal
   * @param {Object} opts
   * @param {string} opts.title
   * @param {string} opts.message
   * @param {string} [opts.confirmText="Xác nhận"]
   * @param {string} [opts.cancelText="Hủy"]
   * @param {boolean} [opts.isDanger=false]
   * @param {boolean} [opts.requireReason=false]
   * @param {string} [opts.reasonPlaceholder=""]
   * @returns {Promise<boolean | {confirmed: boolean, reason: string}>}
   */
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

    previousActiveElement = document.activeElement;
    const container = ensureModalContainer();

    const dangerBadgeClass = isDanger ? "is-danger" : "";
    const dangerBtnClass = isDanger ? "av2-btn-danger" : "av2-btn-primary";
    const iconSvg = isDanger
      ? `<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="m21.73 18-8-14a2 2 0 0 0-3.48 0l-8 14A2 2 0 0 0 4 21h16a2 2 0 0 0 1.73-3Z"/><line x1="12" y1="9" x2="12" y2="13"/><line x1="12" y1="17" x2="12.01" y2="17"/></svg>`
      : `<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="10"/><line x1="12" y1="16" x2="12" y2="12"/><line x1="12" y1="8" x2="12.01" y2="8"/></svg>`;

    container.innerHTML = `
      <div class="av2-modal" role="document">
        <div class="av2-modal-core">
          <div class="av2-modal-header">
            <div class="av2-modal-icon-badge ${dangerBadgeClass}">
              ${iconSvg}
            </div>
            <h3 class="av2-modal-title">${root.AdminApi ? root.AdminApi.escapeHtml(title) : title}</h3>
          </div>
          <div class="av2-modal-body">
            ${root.AdminApi ? root.AdminApi.escapeHtml(message) : message}
          </div>
          ${
            requireReason
              ? `<div style="margin-top:4px;">
                   <input type="text" id="av2ModalReasonInput" class="av2-modal-prompt-input" placeholder="${root.AdminApi ? root.AdminApi.escapeHtml(reasonPlaceholder) : reasonPlaceholder}">
                 </div>`
              : ""
          }
          <div class="av2-modal-footer">
            <button type="button" class="av2-btn av2-btn-ghost" id="av2ModalCancelBtn">
              ${root.AdminApi ? root.AdminApi.escapeHtml(cancelText) : cancelText}
            </button>
            <button type="button" class="av2-btn ${dangerBtnClass}" id="av2ModalConfirmBtn">
              ${root.AdminApi ? root.AdminApi.escapeHtml(confirmText) : confirmText}
            </button>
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

      const cancelBtn = container.querySelector("#av2ModalCancelBtn");
      const confirmBtn = container.querySelector("#av2ModalConfirmBtn");
      const reasonInput = container.querySelector("#av2ModalReasonInput");

      if (cancelBtn) {
        cancelBtn.addEventListener("click", () => {
          resolve(false);
          activeResolve = null;
          close();
        });
      }

      if (confirmBtn) {
        confirmBtn.addEventListener("click", () => {
          let result = true;
          if (requireReason) {
            const reasonVal = reasonInput ? reasonInput.value.trim() : "";
            if (!reasonVal) {
              if (reasonInput) {
                reasonInput.focus();
                reasonInput.style.borderColor = "var(--av2-status-danger)";
              }
              return;
            }
            result = { confirmed: true, reason: reasonVal };
          }
          resolve(result);
          activeResolve = null;
          close();
        });
      }

      // Auto-focus input if prompt, or cancel button by default for safety
      requestAnimationFrame(() => {
        if (reasonInput) {
          reasonInput.focus();
        } else if (cancelBtn) {
          cancelBtn.focus();
        }
      });
    });
  }

  root.AdminModal = {
    confirm,
    close
  };
})(window);
