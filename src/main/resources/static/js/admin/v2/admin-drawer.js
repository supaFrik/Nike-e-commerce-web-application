/**
 * NIKE ADMIN V2 — SLIDE-OVER SHEET DRAWER (admin-drawer.js)
 * Fully hardened with Focus Trapping, ARIA Modal attributes, and Focus Restoration
 */
(function (root) {
  let activeDrawerId = null;
  let previousActiveElement = null;

  const FOCUSABLE_SELECTOR = [
    'button:not([disabled])',
    'a[href]',
    'input:not([disabled]):not([type="hidden"])',
    'select:not([disabled])',
    'textarea:not([disabled])',
    '[tabindex]:not([tabindex="-1"])'
  ].join(', ');

  function getBackdrop() {
    let backdrop = document.getElementById("av2DrawerBackdrop");
    if (!backdrop) {
      backdrop = document.createElement("div");
      backdrop.id = "av2DrawerBackdrop";
      backdrop.className = "av2-drawer-backdrop";
      backdrop.setAttribute("aria-hidden", "true");
      document.body.appendChild(backdrop);

      backdrop.addEventListener("click", () => {
        if (activeDrawerId) {
          close(activeDrawerId);
        }
      });
    }
    return backdrop;
  }

  function handleKeydown(e) {
    if (!activeDrawerId) return;

    if (e.key === "Escape") {
      e.preventDefault();
      close(activeDrawerId);
      return;
    }

    if (e.key === "Tab") {
      const drawer = document.getElementById(activeDrawerId);
      if (!drawer) return;

      const focusables = Array.from(drawer.querySelectorAll(FOCUSABLE_SELECTOR)).filter(
        el => el.offsetParent !== null && window.getComputedStyle(el).visibility !== "hidden"
      );

      if (focusables.length === 0) {
        e.preventDefault();
        return;
      }

      const firstEl = focusables[0];
      const lastEl = focusables[focusables.length - 1];

      if (e.shiftKey) {
        if (document.activeElement === firstEl || !drawer.contains(document.activeElement)) {
          e.preventDefault();
          lastEl.focus();
        }
      } else {
        if (document.activeElement === lastEl || !drawer.contains(document.activeElement)) {
          e.preventDefault();
          firstEl.focus();
        }
      }
    }
  }

  function open(drawerId) {
    const drawer = document.getElementById(drawerId);
    if (!drawer) return;

    previousActiveElement = document.activeElement;

    // Accessibility attributes
    drawer.setAttribute("role", "dialog");
    drawer.setAttribute("aria-modal", "true");
    drawer.setAttribute("aria-hidden", "false");

    const backdrop = getBackdrop();
    backdrop.classList.add("is-open");
    drawer.classList.add("is-open");
    document.body.style.overflow = "hidden";
    activeDrawerId = drawerId;

    const closeBtn = drawer.querySelector(".av2-drawer-close");
    if (closeBtn) {
      closeBtn.onclick = () => close(drawerId);
    }

    // Auto-focus first focusable element inside drawer or close button
    requestAnimationFrame(() => {
      const focusables = drawer.querySelectorAll(FOCUSABLE_SELECTOR);
      if (focusables.length > 0) {
        focusables[0].focus();
      } else if (closeBtn) {
        closeBtn.focus();
      }
    });

    document.removeEventListener("keydown", handleKeydown);
    document.addEventListener("keydown", handleKeydown);
  }

  function close(drawerId) {
    const id = drawerId || activeDrawerId;
    if (!id) return;

    const drawer = document.getElementById(id);
    if (drawer) {
      drawer.classList.remove("is-open");
      drawer.removeAttribute("aria-modal");
      drawer.setAttribute("aria-hidden", "true");
    }

    const backdrop = getBackdrop();
    backdrop.classList.remove("is-open");
    document.body.style.overflow = "";
    activeDrawerId = null;

    document.removeEventListener("keydown", handleKeydown);

    // Restore focus back to the triggering element
    if (previousActiveElement && typeof previousActiveElement.focus === "function") {
      try {
        previousActiveElement.focus();
      } catch (err) {
        // Ignored if element was unmounted
      }
      previousActiveElement = null;
    }
  }

  root.AdminDrawer = {
    open,
    close
  };
})(window);
