/**
 * Shadcn UI Style Toast Library for Nike E-Commerce
 */
(function () {
  'use strict';

  let viewport = null;

  function ensureViewport() {
    if (!viewport || !document.body.contains(viewport)) {
      viewport = document.createElement('div');
      viewport.className = 'shadcn-toast-viewport';
      viewport.setAttribute('role', 'region');
      viewport.setAttribute('aria-label', 'Thông báo');
      document.body.appendChild(viewport);
    }
    return viewport;
  }

  function escapeHtml(str) {
    if (!str) return '';
    return String(str)
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;')
      .replace(/'/g, '&#039;');
  }

  /**
   * Show a Shadcn toast
   * @param {Object} options
   * @param {string} [options.title]
   * @param {string} [options.description]
   * @param {'default'|'destructive'|'success'|'warning'} [options.variant='default']
   * @param {number} [options.duration=4000]
   * @param {Object} [options.action] - { label: string, onClick: Function }
   */
  function toast(options) {
    if (!options) return;
    if (typeof options === 'string') {
      options = { description: options };
    }

    const vp = ensureViewport();
    const variant = options.variant || 'default';
    const duration = typeof options.duration === 'number' ? options.duration : 4000;

    const toastEl = document.createElement('div');
    toastEl.className = `shadcn-toast shadcn-toast--${variant}`;
    toastEl.setAttribute('role', variant === 'destructive' ? 'alert' : 'status');

    let actionHtml = '';
    if (options.action && options.action.label) {
      actionHtml = `<button type="button" class="shadcn-toast__action-btn">${escapeHtml(options.action.label)}</button>`;
    }

    toastEl.innerHTML = `
      <div class="shadcn-toast__content">
        ${options.title ? `<div class="shadcn-toast__title">${escapeHtml(options.title)}</div>` : ''}
        ${options.description ? `<div class="shadcn-toast__desc">${escapeHtml(options.description)}</div>` : ''}
      </div>
      <div class="shadcn-toast__actions">
        ${actionHtml}
        <button type="button" class="shadcn-toast__close-btn" aria-label="Đóng thông báo">
          <svg viewBox="0 0 24 24"><line x1="18" y1="6" x2="6" y2="18"></line><line x1="6" y1="6" x2="18" y2="18"></line></svg>
        </button>
      </div>
    `;

    vp.appendChild(toastEl);

    // Trigger open animation
    requestAnimationFrame(() => {
      toastEl.classList.add('is-open');
    });

    let dismissTimer = null;

    function dismiss() {
      if (dismissTimer) clearTimeout(dismissTimer);
      toastEl.classList.remove('is-open');
      toastEl.classList.add('is-closing');
      setTimeout(() => {
        if (toastEl.parentElement) {
          toastEl.parentElement.removeChild(toastEl);
        }
      }, 250);
    }

    if (duration > 0) {
      dismissTimer = setTimeout(dismiss, duration);
    }

    const closeBtn = toastEl.querySelector('.shadcn-toast__close-btn');
    if (closeBtn) {
      closeBtn.addEventListener('click', dismiss);
    }

    if (options.action && options.action.onClick) {
      const actionBtn = toastEl.querySelector('.shadcn-toast__action-btn');
      if (actionBtn) {
        actionBtn.addEventListener('click', (e) => {
          options.action.onClick(e);
          dismiss();
        });
      }
    }

    return {
      id: Math.random().toString(36).slice(2),
      dismiss: dismiss
    };
  }

  toast.success = function (title, description, duration) {
    return toast({ title, description, variant: 'success', duration });
  };

  toast.error = function (title, description, duration) {
    return toast({ title, description, variant: 'destructive', duration });
  };

  toast.warning = function (title, description, duration) {
    return toast({ title, description, variant: 'warning', duration });
  };

  window.shadcnToast = toast;
  window.toast = toast;
})();
