(function () {
    'use strict';

    let overlayEl = null;

    function ensureOverlay() {
        if (overlayEl) {
            return overlayEl;
        }
        overlayEl = document.createElement('div');
        overlayEl.id = 'pageWaitingOverlay';
        overlayEl.className = 'page-waiting-overlay';
        overlayEl.setAttribute('aria-hidden', 'true');
        overlayEl.setAttribute('aria-busy', 'true');
        document.body.appendChild(overlayEl);
        return overlayEl;
    }

    function show() {
        const el = ensureOverlay();
        el.classList.add('is-visible');
        document.body.classList.add('is-waiting-locked');
    }

    function hide() {
        if (overlayEl) {
            overlayEl.classList.remove('is-visible');
        }
        document.body.classList.remove('is-waiting-locked');
    }

    window.WaitingOverlay = { show: show, hide: hide };

    window.addEventListener('pageshow', function () {
        hide();
    });

    document.addEventListener('DOMContentLoaded', function () {
        document.addEventListener('submit', function (event) {
            const form = event.target;
            if (!form || form.tagName !== 'FORM' || event.defaultPrevented) {
                return;
            }
            const action = (form.getAttribute('action') || '').toLowerCase();
            if (
                form.hasAttribute('data-waiting-message') ||
                action.endsWith('/login') ||
                action.endsWith('/register') ||
                action.endsWith('/signup') ||
                action.endsWith('/logout')
            ) {
                show();
            }
        });

        document.addEventListener('click', function (event) {
            const trigger = event.target.closest('[data-waiting-message], a[href$="/checkout"]');
            if (!trigger || trigger.tagName === 'FORM' || event.defaultPrevented) {
                return;
            }
            if (trigger.disabled || trigger.getAttribute('aria-disabled') === 'true') {
                return;
            }
            if (trigger.tagName === 'A' && (trigger.target === '_blank' || event.metaKey || event.ctrlKey || event.shiftKey)) {
                return;
            }
            show();
        });
    });
})();
