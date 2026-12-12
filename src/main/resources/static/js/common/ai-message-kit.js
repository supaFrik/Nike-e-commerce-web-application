/**
 * VietWear / Nike Direct Shared AI Message Kit
 * - Bespoke Kinetic Monochrome Prism/Spark SVG Avatar
 * - Floating Bubble Avatar Launcher with Live Status Dot
 * - Official shadcn/ui Base UI Message + Bubble + MessageScroller + Marker (.shimmer)
 * - Safe Markdown renderer (headings, lists, code, GFM tables, safe links)
 * - Action bar: Copy (2s check state), Thumbs Up/Down (aria-pressed), Retry
 */
(function (global) {
    'use strict';

    // VietWear Bloub Mascot SVG (inspired by bloub.vercel.app/#etat=wide&stop)
    // Organic monochrome pebble blob + curious tilted wide pill eyes + reactive states
    function avatarSvg(className, state) {
        const cls = ['vw-bloub-svg', className || ''].filter(Boolean).join(' ');
        const st = state || 'wide';
        return `
            <svg class="${cls}" data-bloub-state="${st}" viewBox="-158 -158 316 316" fill="none" xmlns="http://www.w3.org/2000/svg" role="img" aria-hidden="true">
                <g class="vw-bloub-body">
                    <path d="M0 -116 C65 -116 117 -65 117 0 C117 65 65 116 0 116 C-65 116 -117 65 -117 0 C-117 -65 -65 -116 0 -116 Z" fill="var(--vw-bloub-body, #0a0a0c)"/>
                    <g class="vw-bloub-eyes">
                        <g transform="translate(-26, 26) rotate(11)">
                            <rect class="vw-bloub-eye vw-bloub-eye--left" x="-18" y="-44" width="36" height="88" rx="18" fill="var(--vw-bloub-eye, #f9f9f9)"/>
                        </g>
                        <g transform="translate(36, 36) rotate(5)">
                            <rect class="vw-bloub-eye vw-bloub-eye--right" x="-18" y="-44" width="36" height="88" rx="18" fill="var(--vw-bloub-eye, #f9f9f9)"/>
                        </g>
                    </g>
                </g>
                <g class="vw-bloub-dots" aria-hidden="true">
                    <circle class="vw-bloub-dot-1" cx="84" cy="-84" r="14" fill="var(--vw-bloub-dot, #2496e8)"/>
                    <circle class="vw-bloub-dot-2" cx="108" cy="-58" r="8.5" fill="var(--vw-bloub-dot, #2496e8)" fill-opacity="0.72"/>
                </g>
            </svg>
        `.trim();
    }

    function attachEyeTracking(svgEl, maxShift) {
        if (!svgEl || (global.matchMedia && global.matchMedia('(prefers-reduced-motion: reduce)').matches)) {
            return;
        }
        const limit = typeof maxShift === 'number' ? maxShift : 11;
        let rafId = null;
        let lastX = 0;
        let lastY = 0;

        function update() {
            rafId = null;
            if (!svgEl.isConnected) return;
            const rect = svgEl.getBoundingClientRect();
            if (!rect.width || !rect.height) return;
            const cx = rect.left + rect.width / 2;
            const cy = rect.top + rect.height / 2;
            const dx = lastX - cx;
            const dy = lastY - cy;
            const dist = Math.hypot(dx, dy) || 1;
            const factor = Math.min(1, dist / 240);
            const tx = (dx / dist) * limit * factor;
            const ty = (dy / dist) * limit * factor;
            svgEl.style.setProperty('--vw-eye-x', tx.toFixed(1) + 'px');
            svgEl.style.setProperty('--vw-eye-y', ty.toFixed(1) + 'px');
        }

        global.addEventListener('pointermove', (e) => {
            lastX = e.clientX;
            lastY = e.clientY;
            if (!rafId) rafId = global.requestAnimationFrame(update);
        }, { passive: true });
    }

    const ICONS = {
        close: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M18 6 6 18"/><path d="m6 6 12 12"/></svg>',
        reset: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 12a9 9 0 1 0 9-9 9.75 9.75 0 0 0-6.74 2.74L3 8"/><path d="M3 3v5h5"/></svg>',
        send: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m5 12 7-7 7 7"/><path d="M12 19V5"/></svg>',
        copy: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect width="14" height="14" x="8" y="8" rx="2" ry="2"/><path d="M4 16c-1.1 0-2-.9-2-2V4c0-1.1.9-2 2-2h10c1.1 0 2 .9 2 2"/></svg>',
        check: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M20 6 9 17l-5-5"/></svg>',
        thumbUp: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M7 10v12"/><path d="M15 5.88 14 10h5.83a2 2 0 0 1 1.92 2.56l-2.33 8A2 2 0 0 1 17.5 22H4a2 2 0 0 1-2-2v-8a2 2 0 0 1 2-2h2.76a2 2 0 0 0 1.79-1.11L12 2a3.13 3.13 0 0 1 3 3.88Z"/></svg>',
        thumbDown: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M17 14V2"/><path d="M9 18.12 10 14H4.17a2 2 0 0 1-1.92-2.56l2.33-8A2 2 0 0 1 6.5 2H20a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2h-2.76a2 2 0 0 0-1.79 1.11L12 22a3.13 3.13 0 0 1-3-3.88Z"/></svg>',
        retry: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M21 12a9 9 0 0 0-9-9 9.75 9.75 0 0 0-6.74 2.74L3 8"/><path d="M3 3v5h5"/><path d="M3 12a9 9 0 0 0 9 9 9.75 9.75 0 0 0 6.74-2.74L21 16"/><path d="M16 16h5v5"/></svg>',
        chevronDown: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m6 9 6 6 6-6"/></svg>',
        spinner: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><path d="M21 12a9 9 0 1 1-6.219-8.56"/></svg>'
    };

    function escapeHtml(str) {
        return String(str || '')
            .replace(/&/g, '&amp;')
            .replace(/</g, '&lt;')
            .replace(/>/g, '&gt;')
            .replace(/"/g, '&quot;')
            .replace(/'/g, '&#39;');
    }

    function formatInline(escaped) {
        let s = escaped;
        s = s.replace(/`([^`]+)`/g, '<code>$1</code>');
        s = s.replace(/\*\*([^*]+)\*\*/g, '<strong>$1</strong>');
        s = s.replace(/__([^_]+)__/g, '<strong>$1</strong>');
        s = s.replace(/(^|[\s(])\*([^*\n]+)\*(?=$|[\s).,!?:;])/g, '$1<em>$2</em>');
        s = s.replace(/\[([^\]]+)\]\((https?:\/\/[^\s)]+|\/[^\s)]+)\)/g, (_m, label, url) => {
            const safeUrl = url.replace(/"/g, '&quot;');
            return `<a href="${safeUrl}" target="_blank" rel="noopener noreferrer">${label}</a>`;
        });
        return s;
    }

    function splitTableRow(line) {
        const trimmed = line.trim().replace(/^\|/, '').replace(/\|$/, '');
        return trimmed.split('|').map(c => c.trim());
    }

    function isTableSeparator(line) {
        return /^\s*\|?(\s*:?-{3,}:?\s*\|)+\s*:?-{3,}:?\s*\|?\s*$/.test(line);
    }

    function renderSafeMarkdown(rawText) {
        const text = String(rawText || '').replace(/\r\n/g, '\n');
        const lines = text.split('\n');
        const out = [];
        let i = 0;

        while (i < lines.length) {
            const line = lines[i];

            if (/^\s*```/.test(line)) {
                const codeLines = [];
                i++;
                while (i < lines.length && !/^\s*```/.test(lines[i])) {
                    codeLines.push(lines[i]);
                    i++;
                }
                i++;
                out.push(`<pre><code>${escapeHtml(codeLines.join('\n'))}</code></pre>`);
                continue;
            }

            if (line.includes('|') && i + 1 < lines.length && isTableSeparator(lines[i + 1])) {
                const headers = splitTableRow(line);
                i += 2;
                const rows = [];
                while (i < lines.length && lines[i].includes('|') && lines[i].trim() !== '') {
                    rows.push(splitTableRow(lines[i]));
                    i++;
                }
                let html = '<div class="vw-ai-table-wrap"><table><thead><tr>';
                for (const h of headers) html += `<th>${formatInline(escapeHtml(h))}</th>`;
                html += '</tr></thead><tbody>';
                for (const r of rows) {
                    html += '<tr>';
                    for (let c = 0; c < headers.length; c++) {
                        html += `<td>${formatInline(escapeHtml(r[c] || ''))}</td>`;
                    }
                    html += '</tr>';
                }
                html += '</tbody></table></div>';
                out.push(html);
                continue;
            }

            const headingMatch = line.match(/^\s*(#{1,4})\s+(.+)$/);
            if (headingMatch) {
                const tag = headingMatch[1].length <= 2 ? 'h3' : 'h4';
                out.push(`<${tag}>${formatInline(escapeHtml(headingMatch[2]))}</${tag}>`);
                i++;
                continue;
            }

            if (/^\s*[-*•]\s+/.test(line)) {
                const items = [];
                while (i < lines.length && /^\s*[-*•]\s+/.test(lines[i])) {
                    items.push(lines[i].replace(/^\s*[-*•]\s+/, ''));
                    i++;
                }
                out.push('<ul>' + items.map(it => `<li>${formatInline(escapeHtml(it))}</li>`).join('') + '</ul>');
                continue;
            }

            if (/^\s*\d+\.\s+/.test(line)) {
                const items = [];
                while (i < lines.length && /^\s*\d+\.\s+/.test(lines[i])) {
                    items.push(lines[i].replace(/^\s*\d+\.\s+/, ''));
                    i++;
                }
                out.push('<ol>' + items.map(it => `<li>${formatInline(escapeHtml(it))}</li>`).join('') + '</ol>');
                continue;
            }

            if (line.trim() === '') {
                i++;
                continue;
            }

            const paraLines = [];
            while (
                i < lines.length &&
                lines[i].trim() !== '' &&
                !/^\s*```/.test(lines[i]) &&
                !/^\s*#{1,4}\s+/.test(lines[i]) &&
                !/^\s*[-*•]\s+/.test(lines[i]) &&
                !/^\s*\d+\.\s+/.test(lines[i]) &&
                !(lines[i].includes('|') && i + 1 < lines.length && isTableSeparator(lines[i + 1]))
            ) {
                paraLines.push(lines[i]);
                i++;
            }
            out.push(`<p>${paraLines.map(l => formatInline(escapeHtml(l))).join('<br>')}</p>`);
        }

        return out.join('');
    }

    function nowTime() {
        return new Date().toLocaleTimeString('vi-VN', { hour: '2-digit', minute: '2-digit' });
    }

    function createAgentChat(options) {
        const cfg = Object.assign({
            idPrefix: 'vwAi',
            assistantName: 'VietWear AI',
            subtitle: 'Online',
            placeholder: 'Nhập câu hỏi của bạn...',
            greeting: 'Xin chào! Tôi có thể giúp gì cho bạn?',
            quickPrompts: [],
            enableFeedback: true,
            enabled: true,
            streamUrl: '/api/ai/chat/stream',
            feedbackUrl: '/api/ai/feedback',
            csrfToken: '',
            csrfHeader: 'X-CSRF-TOKEN',
            tooltip: 'Chat với AI',
            idleNudge: null,
            mascotIdleAnimation: true,
            accentColor: '#111111'
        }, options || {});

        let conversationId = (global.crypto && global.crypto.randomUUID)
            ? global.crypto.randomUUID()
            : String(Date.now());
        let history = [];
        let isStreaming = false;
        let autoFollow = true;

        // 1. Floating Bubble Avatar Launcher
        const launcher = document.createElement('button');
        launcher.type = 'button';
        launcher.id = `${cfg.idPrefix}BubbleLauncher`;
        launcher.className = 'vw-ai-bubble-launcher';
        launcher.setAttribute('aria-label', cfg.tooltip);
        launcher.setAttribute('aria-expanded', 'false');
        launcher.hidden = !cfg.enabled;
        launcher.innerHTML = `
            ${avatarSvg('vw-ai-bubble-launcher__svg')}
            <span class="vw-ai-bubble-launcher__close" aria-hidden="true">${ICONS.close}</span>
            <span class="vw-ai-bubble-launcher__dot" aria-hidden="true"></span>
            <span class="vw-ai-bubble-launcher__tip" aria-hidden="true">${escapeHtml(cfg.tooltip)}</span>
        `;

        // 2. Chat Panel with Official shadcn MessageScroller
        const panel = document.createElement('aside');
        panel.id = `${cfg.idPrefix}Panel`;
        panel.className = 'vw-ai-panel';
        panel.setAttribute('role', 'dialog');
        panel.setAttribute('aria-label', cfg.assistantName);
        panel.hidden = true;
        panel.innerHTML = `
            <header class="vw-ai-header">
                <div class="vw-ai-header__identity">
                    <span class="vw-ai-header__avatar">${avatarSvg()}</span>
                    <div class="vw-ai-header__meta">
                        <span class="vw-ai-title">${escapeHtml(cfg.assistantName)}</span>
                        <span class="vw-ai-subtitle">
                            <span class="vw-ai-subtitle__dot" aria-hidden="true"></span>
                            <span>${escapeHtml(cfg.subtitle)}</span>
                        </span>
                    </div>
                </div>
                <div class="vw-ai-header__actions">
                    <button type="button" class="vw-ai-icon-btn" data-action="reset" title="Hội thoại mới" aria-label="Hội thoại mới">${ICONS.reset}</button>
                    <button type="button" class="vw-ai-icon-btn" data-action="close" title="Đóng" aria-label="Đóng">${ICONS.close}</button>
                </div>
            </header>
            <div data-slot="message-scroller">
                <div data-slot="message-scroller-viewport" aria-live="polite">
                    <div data-slot="message-scroller-content"></div>
                </div>
                <button type="button" data-slot="message-scroller-button" data-direction="end" data-active="false" title="Cuộn xuống mới nhất" aria-label="Cuộn xuống mới nhất">
                    ${ICONS.chevronDown}
                </button>
            </div>
            <form class="vw-ai-form">
                <input type="text" class="vw-ai-input" maxlength="2000" placeholder="${escapeHtml(cfg.placeholder)}" autocomplete="off" required />
                <button type="submit" class="vw-ai-send" aria-label="Gửi tin nhắn" title="Gửi">${ICONS.send}</button>
            </form>
        `;

        document.body.appendChild(launcher);
        document.body.appendChild(panel);

        // Optional Storefront-only proactive idle nudge bubble
        let nudgeEl = null;
        let nudgeTimer = null;
        let nudgeRotateTimer = null;
        let nudgeIndex = 0;
        let nudgeInteracted = false;
        let nudgeCfg = (cfg.idleNudge && cfg.idleNudge.enabled && Array.isArray(cfg.idleNudge.messages) && cfg.idleNudge.messages.length)
            ? cfg.idleNudge
            : null;
        const nudgeStorageKey = `${cfg.idPrefix}_nudge_dismissed`;

        function isNudgeDismissed() {
            try {
                return sessionStorage.getItem(nudgeStorageKey) === '1';
            } catch (_e) {
                return false;
            }
        }

        function hideNudge(persistDismiss) {
            if (nudgeTimer) {
                clearTimeout(nudgeTimer);
                nudgeTimer = null;
            }
            if (nudgeRotateTimer) {
                clearInterval(nudgeRotateTimer);
                nudgeRotateTimer = null;
            }
            if (nudgeEl) {
                nudgeEl.hidden = true;
            }
            if (persistDismiss) {
                try {
                    sessionStorage.setItem(nudgeStorageKey, '1');
                } catch (_e) {
                    // Ignore storage errors
                }
            }
        }

        if (nudgeCfg && !isNudgeDismissed()) {
            nudgeEl = document.createElement('div');
            nudgeEl.id = `${cfg.idPrefix}IdleNudge`;
            nudgeEl.className = 'vw-ai-nudge';
            nudgeEl.setAttribute('role', 'status');
            nudgeEl.setAttribute('aria-live', 'polite');
            nudgeEl.hidden = true;
            nudgeEl.innerHTML = `
                <button type="button" class="vw-ai-nudge__body">
                    <span class="vw-ai-nudge__dot" aria-hidden="true"></span>
                    <span class="vw-ai-nudge__text"></span>
                </button>
                <button type="button" class="vw-ai-nudge__close" aria-label="Ẩn thông báo" title="Ẩn">${ICONS.close}</button>
            `;
            document.body.appendChild(nudgeEl);

            const nudgeTextEl = nudgeEl.querySelector('.vw-ai-nudge__text');
            const nudgeBodyBtn = nudgeEl.querySelector('.vw-ai-nudge__body');
            const nudgeCloseBtn = nudgeEl.querySelector('.vw-ai-nudge__close');

            const setNudgeCopy = (idx) => {
                nudgeTextEl.textContent = nudgeCfg.messages[idx % nudgeCfg.messages.length];
            };
            setNudgeCopy(0);

            nudgeBodyBtn.addEventListener('click', () => {
                nudgeInteracted = true;
                hideNudge(false);
                setOpen(true);
            });
            nudgeCloseBtn.addEventListener('click', (e) => {
                e.stopPropagation();
                nudgeInteracted = true;
                hideNudge(true);
            });

            launcher.addEventListener('mouseenter', () => {
                nudgeInteracted = true;
                hideNudge(false);
            });

            const delayMs = typeof nudgeCfg.delayMs === 'number' ? nudgeCfg.delayMs : 20000;
            const rotateMs = typeof nudgeCfg.rotateMs === 'number' ? nudgeCfg.rotateMs : 12000;
            nudgeTimer = setTimeout(() => {
                if (!nudgeCfg || !nudgeCfg.enabled || nudgeInteracted || !panel.hidden || launcher.hidden || isNudgeDismissed()) return;
                nudgeEl.hidden = false;
                if (nudgeCfg.messages.length > 1) {
                    nudgeRotateTimer = setInterval(() => {
                        if (!nudgeCfg || nudgeEl.hidden) return;
                        nudgeIndex = (nudgeIndex + 1) % nudgeCfg.messages.length;
                        setNudgeCopy(nudgeIndex);
                    }, rotateMs);
                }
            }, delayMs);
        }

        const launcherSvg = launcher.querySelector('.vw-bloub-svg');
        const headerSvg = panel.querySelector('.vw-ai-header__avatar .vw-bloub-svg');
        attachEyeTracking(launcherSvg, 12);

        // Idle Bloub expression loop on floating launcher (matches bloub.vercel.app states)
        const reduceMotion = global.matchMedia && global.matchMedia('(prefers-reduced-motion: reduce)').matches;
        if (launcherSvg && !reduceMotion) {
            const idleMoods = ['wink', 'peek', 'happy', 'alert', 'sleep'];
            let moodIdx = 0;
            setInterval(() => {
                if (!cfg.mascotIdleAnimation || launcher.hidden || !panel.hidden || isStreaming) return;
                const mood = idleMoods[moodIdx++ % idleMoods.length];
                launcherSvg.setAttribute('data-bloub-state', mood);
                setTimeout(() => {
                    if (launcherSvg.getAttribute('data-bloub-state') === mood) {
                        launcherSvg.setAttribute('data-bloub-state', 'wide');
                    }
                }, mood === 'sleep' ? 2200 : 1700);
            }, 5200);
        }

        function applyAccentColor(hex) {
            const clean = /^#[0-9a-fA-F]{6}$/.test(hex || '') ? hex.toLowerCase() : '#111111';
            cfg.accentColor = clean;
            if (clean === '#111111') {
                panel.style.removeProperty('--vw-ai-primary');
                panel.style.removeProperty('--vw-bloub-body');
                launcher.style.removeProperty('--vw-bloub-body');
            } else {
                panel.style.setProperty('--vw-ai-primary', clean);
                panel.style.setProperty('--vw-bloub-body', clean);
                launcher.style.setProperty('--vw-bloub-body', clean);
            }
        }
        applyAccentColor(cfg.accentColor);

        function setMascotState(state, targetSvg) {
            if (headerSvg) headerSvg.setAttribute('data-bloub-state', state);
            if (targetSvg) targetSvg.setAttribute('data-bloub-state', state);
        }

        const titleEl = panel.querySelector('.vw-ai-title');
        const subtitleTextEl = panel.querySelector('.vw-ai-subtitle span:last-child');
        const tipEl = launcher.querySelector('.vw-ai-bubble-launcher__tip');
        const viewportEl = panel.querySelector('[data-slot="message-scroller-viewport"]');
        const contentEl = panel.querySelector('[data-slot="message-scroller-content"]');
        const scrollBtn = panel.querySelector('[data-slot="message-scroller-button"]');
        const formEl = panel.querySelector('.vw-ai-form');
        const inputEl = panel.querySelector('.vw-ai-input');
        const sendBtn = panel.querySelector('.vw-ai-send');
        const closeBtn = panel.querySelector('[data-action="close"]');
        const resetBtn = panel.querySelector('[data-action="reset"]');

        function isNearBottom() {
            return viewportEl.scrollHeight - viewportEl.scrollTop - viewportEl.clientHeight <= 48;
        }

        function updateScrollBtn() {
            const atBottom = isNearBottom();
            scrollBtn.setAttribute('data-active', atBottom ? 'false' : 'true');
            if (atBottom) autoFollow = true;
        }

        function scrollToBottom(force) {
            if (force || autoFollow) {
                viewportEl.scrollTop = viewportEl.scrollHeight;
                updateScrollBtn();
            }
        }

        viewportEl.addEventListener('scroll', () => {
            if (!isNearBottom()) autoFollow = false;
            updateScrollBtn();
        }, { passive: true });

        scrollBtn.addEventListener('click', () => {
            autoFollow = true;
            viewportEl.scrollTo({ top: viewportEl.scrollHeight, behavior: 'smooth' });
        });

        function buildHeaders() {
            const h = { 'Content-Type': 'application/json', 'Accept': 'text/event-stream' };
            if (cfg.csrfToken) h[cfg.csrfHeader] = cfg.csrfToken;
            return h;
        }

        async function sendFeedback(traceId, rating, upBtn, downBtn) {
            try {
                const h = { 'Content-Type': 'application/json' };
                if (cfg.csrfToken) h[cfg.csrfHeader] = cfg.csrfToken;
                const resp = await fetch(cfg.feedbackUrl, {
                    method: 'POST',
                    credentials: 'same-origin',
                    headers: h,
                    body: JSON.stringify({
                        traceId: traceId || conversationId,
                        rating,
                        locale: 'vi'
                    })
                });
                if (resp.ok) {
                    upBtn.setAttribute('aria-pressed', rating === 'UP' ? 'true' : 'false');
                    downBtn.setAttribute('aria-pressed', rating === 'DOWN' ? 'true' : 'false');
                }
            } catch (_e) {
                // Silent fail for non-blocking feedback
            }
        }

        function createUserMessage(text) {
            const item = document.createElement('div');
            item.setAttribute('data-slot', 'message-scroller-item');
            item.innerHTML = `
                <div data-slot="message" data-align="end">
                    <div data-slot="message-content">
                        <div data-slot="bubble" data-variant="muted" data-align="end">
                            <div data-slot="bubble-content"></div>
                        </div>
                    </div>
                </div>
            `;
            item.querySelector('[data-slot="bubble-content"]').textContent = text;
            contentEl.appendChild(item);
            scrollToBottom(true);
            return item;
        }

        function createAssistantMessage(opts) {
            const { initialText, showActions, userPrompt, isStreamingInit } = Object.assign({
                initialText: '',
                showActions: false,
                userPrompt: '',
                isStreamingInit: false
            }, opts || {});

            const item = document.createElement('div');
            item.setAttribute('data-slot', 'message-scroller-item');
            item.innerHTML = `
                <div data-slot="message" data-align="start">
                    <div data-slot="message-avatar">${avatarSvg()}</div>
                    <div data-slot="message-content">
                        <div data-slot="message-header">
                            <span class="vw-ai-msg-name">${escapeHtml(cfg.assistantName)}</span>
                            <span>${escapeHtml(nowTime())}</span>
                        </div>
                        <div data-slot="bubble" data-variant="ghost" data-align="start">
                            <div data-slot="bubble-content" class="vw-ai-md"></div>
                        </div>
                    </div>
                </div>
            `;

            const msgContent = item.querySelector('[data-slot="message-content"]');
            const bubbleContent = item.querySelector('[data-slot="bubble-content"]');

            if (isStreamingInit) {
                bubbleContent.innerHTML = `
                    <div data-slot="marker" role="status">
                        <span data-slot="marker-icon" aria-hidden="true">${ICONS.spinner}</span>
                        <span data-slot="marker-content" class="vw-ai-shimmer">Đang suy nghĩ...</span>
                    </div>
                `;
            } else if (initialText) {
                bubbleContent.innerHTML = renderSafeMarkdown(initialText);
            }

            let rawText = initialText || '';
            let traceId = null;

            function attachFooter(footerOpts) {
                const isError = Boolean(footerOpts && footerOpts.isError);
                if (msgContent.querySelector('[data-slot="message-footer"]')) return;
                const footer = document.createElement('div');
                footer.setAttribute('data-slot', 'message-footer');

                if (!isError) {
                    // Copy button
                    const copyBtn = document.createElement('button');
                    copyBtn.type = 'button';
                    copyBtn.className = 'vw-ai-icon-btn';
                    copyBtn.title = 'Sao chép';
                    copyBtn.setAttribute('aria-label', 'Sao chép');
                    copyBtn.innerHTML = ICONS.copy;
                    copyBtn.addEventListener('click', async () => {
                        try {
                            await navigator.clipboard.writeText(rawText);
                            copyBtn.innerHTML = ICONS.check;
                            copyBtn.setAttribute('data-state', 'copied');
                            copyBtn.title = 'Đã sao chép';
                            setTimeout(() => {
                                copyBtn.innerHTML = ICONS.copy;
                                copyBtn.removeAttribute('data-state');
                                copyBtn.title = 'Sao chép';
                            }, 2000);
                        } catch (_e) {
                            // Clipboard fallback ignored
                        }
                    });
                    footer.appendChild(copyBtn);

                    // Feedback Thumbs Up / Down
                    if (cfg.enableFeedback) {
                        const upBtn = document.createElement('button');
                        upBtn.type = 'button';
                        upBtn.className = 'vw-ai-icon-btn';
                        upBtn.title = 'Hữu ích';
                        upBtn.setAttribute('aria-label', 'Hữu ích');
                        upBtn.setAttribute('aria-pressed', 'false');
                        upBtn.innerHTML = ICONS.thumbUp;

                        const downBtn = document.createElement('button');
                        downBtn.type = 'button';
                        downBtn.className = 'vw-ai-icon-btn';
                        downBtn.title = 'Chưa chính xác';
                        downBtn.setAttribute('aria-label', 'Chưa chính xác');
                        downBtn.setAttribute('aria-pressed', 'false');
                        downBtn.innerHTML = ICONS.thumbDown;

                        upBtn.addEventListener('click', () => sendFeedback(traceId, 'UP', upBtn, downBtn));
                        downBtn.addEventListener('click', () => sendFeedback(traceId, 'DOWN', upBtn, downBtn));

                        footer.appendChild(upBtn);
                        footer.appendChild(downBtn);
                    }
                }

                // Retry button
                if (userPrompt) {
                    const retryBtn = document.createElement('button');
                    retryBtn.type = 'button';
                    retryBtn.className = 'vw-ai-icon-btn';
                    retryBtn.title = 'Thử lại';
                    retryBtn.setAttribute('aria-label', 'Thử lại');
                    retryBtn.innerHTML = ICONS.retry;
                    retryBtn.addEventListener('click', () => {
                        if (!isStreaming) submitPrompt(userPrompt);
                    });
                    footer.appendChild(retryBtn);
                }

                if (footer.childElementCount > 0) {
                    msgContent.appendChild(footer);
                }
            }

            if (showActions) {
                attachFooter();
            }

            contentEl.appendChild(item);
            scrollToBottom(false);

            return {
                item,
                avatarSvgEl: item.querySelector('[data-slot="message-avatar"] .vw-bloub-svg'),
                setMarkdown(md) {
                    rawText = md || '';
                    bubbleContent.innerHTML = renderSafeMarkdown(rawText);
                    scrollToBottom(false);
                },
                setTraceId(id) {
                    traceId = id;
                },
                setCacheHit(hit) {
                    item.setAttribute('data-cache-hit', hit ? 'true' : 'false');
                },
                setCards(cards) {
                    if (!Array.isArray(cards) || !cards.length) return;
                    const existing = msgContent.querySelector('.vw-ai-cards');
                    if (existing) existing.remove();
                    const fmtVnd = (n) => {
                        const num = Number(n);
                        if (!Number.isFinite(num) || num <= 0) return '';
                        return Math.round(num).toLocaleString('vi-VN') + '₫';
                    };
                    const wrap = document.createElement('div');
                    wrap.className = 'vw-ai-cards';
                    for (const c of cards.slice(0, 5)) {
                        const a = document.createElement('a');
                        a.className = 'vw-ai-card';
                        a.href = c.url || `/products/${c.id}`;
                        a.target = '_blank';
                        a.rel = 'noopener noreferrer';
                        const hasSale = c.salePrice && Number(c.salePrice) > 0 && c.price && Number(c.salePrice) < Number(c.price);
                        const priceHtml = hasSale
                            ? `<span class="vw-ai-card__price">${escapeHtml(fmtVnd(c.salePrice))}</span><span class="vw-ai-card__old-price">${escapeHtml(fmtVnd(c.price))}</span>`
                            : `<span class="vw-ai-card__price">${escapeHtml(fmtVnd(c.price))}</span>`;
                        const badgeHtml = hasSale ? '<span class="vw-ai-card__badge">SALE</span>' : '';
                        const thumbHtml = c.imageUrl
                            ? `<img class="vw-ai-card__img" src="${escapeHtml(c.imageUrl)}" alt="${escapeHtml(c.name || 'Nike')}" loading="lazy" />`
                            : `<span class="vw-ai-card__placeholder" aria-hidden="true">NIKE</span>`;
                        a.innerHTML = `
                            <div class="vw-ai-card__thumb">${thumbHtml}${badgeHtml}</div>
                            <div class="vw-ai-card__body">
                                <span class="vw-ai-card__cat">${escapeHtml(c.category || '')}</span>
                                <span class="vw-ai-card__title">${escapeHtml(c.name || '')}</span>
                                <div class="vw-ai-card__prices">${priceHtml}</div>
                            </div>
                        `;
                        wrap.appendChild(a);
                    }
                    msgContent.appendChild(wrap);
                    scrollToBottom(false);
                },
                setSuggestions(list) {
                    if (!Array.isArray(list) || !list.length) return;
                    const existing = msgContent.querySelector('.vw-ai-suggestions');
                    if (existing) existing.remove();
                    const chipsWrap = document.createElement('div');
                    chipsWrap.className = 'vw-ai-suggestions';
                    for (const q of list.slice(0, 4)) {
                        const chip = document.createElement('button');
                        chip.type = 'button';
                        chip.className = 'vw-ai-chip';
                        chip.textContent = q;
                        chip.addEventListener('click', () => {
                            if (!isStreaming) submitPrompt(q);
                        });
                        chipsWrap.appendChild(chip);
                    }
                    msgContent.appendChild(chipsWrap);
                    scrollToBottom(false);
                },
                finalize(opts) {
                    attachFooter(opts);
                    scrollToBottom(false);
                }
            };
        }

        function renderWelcomeAndSuggestions() {
            contentEl.innerHTML = '';
            const welcome = createAssistantMessage({
                initialText: cfg.greeting,
                showActions: false
            });

            if (Array.isArray(cfg.quickPrompts) && cfg.quickPrompts.length > 0) {
                const chipsWrap = document.createElement('div');
                chipsWrap.className = 'vw-ai-suggestions';
                for (const q of cfg.quickPrompts) {
                    const chip = document.createElement('button');
                    chip.type = 'button';
                    chip.className = 'vw-ai-chip';
                    chip.textContent = q;
                    chip.addEventListener('click', () => {
                        if (!isStreaming) submitPrompt(q);
                    });
                    chipsWrap.appendChild(chip);
                }
                const msgContent = welcome.item.querySelector('[data-slot="message-content"]');
                msgContent.appendChild(chipsWrap);
            }
            scrollToBottom(true);
        }

        async function submitPrompt(message) {
            const clean = String(message || '').trim();
            if (!clean || isStreaming) return;

            isStreaming = true;
            sendBtn.disabled = true;
            autoFollow = true;

            // Remove quick chips once conversation starts
            const oldChips = contentEl.querySelector('.vw-ai-suggestions');
            if (oldChips) oldChips.remove();

            createUserMessage(clean);
            const assistant = createAssistantMessage({
                isStreamingInit: true,
                userPrompt: clean
            });
            setMascotState('thinking', assistant.avatarSvgEl);

            let fullText = '';
            let pendingSuggestions = [];
            let pendingCards = [];
            try {
                const resp = await fetch(cfg.streamUrl, {
                    method: 'POST',
                    credentials: 'same-origin',
                    headers: buildHeaders(),
                    body: JSON.stringify({
                        message: clean,
                        conversationId,
                        history: history.slice(-6)
                    })
                });

                if (!resp.ok || !resp.body) {
                    assistant.setMarkdown(`Trợ lý AI tạm thời chưa sẵn sàng (HTTP ${resp.status}). Vui lòng thử lại sau.`);
                    assistant.finalize({ isError: true });
                    return;
                }

                const reader = resp.body.getReader();
                const decoder = new TextDecoder('utf-8');
                let buffer = '';

                while (true) {
                    const { value, done } = await reader.read();
                    if (done) break;
                    buffer += decoder.decode(value, { stream: true });
                    const frames = buffer.split('\n\n');
                    buffer = frames.pop() || '';
                    for (const frame of frames) {
                        const lines = frame.split('\n');
                        let eventName = 'message';
                        let dataStr = '';
                        for (const l of lines) {
                            if (l.startsWith('event:')) eventName = l.slice(6).trim();
                            if (l.startsWith('data:')) dataStr += l.slice(5).trim();
                        }
                        if (!dataStr) continue;
                        let data;
                        try {
                            data = JSON.parse(dataStr);
                        } catch (_e) {
                            continue;
                        }
                        if (eventName === 'meta') {
                            if (typeof data.cache_hit === 'boolean') {
                                assistant.setCacheHit(data.cache_hit);
                            }
                            if (Array.isArray(data.suggestions) && data.suggestions.length) {
                                pendingSuggestions = data.suggestions;
                            }
                            if (Array.isArray(data.cards) && data.cards.length) {
                                pendingCards = data.cards;
                            }
                        } else if (eventName === 'token') {
                            fullText += data.text || '';
                            assistant.setMarkdown(fullText);
                        } else if (eventName === 'guardrail_replace') {
                            fullText = data.text || '';
                            assistant.setMarkdown(fullText);
                        } else if (eventName === 'fallback' || eventName === 'error') {
                            fullText = data.message || 'Hệ thống AI đang bận, vui lòng thử lại.';
                            assistant.setMarkdown(fullText);
                        } else if (eventName === 'done') {
                            if (data.trace_id) assistant.setTraceId(data.trace_id);
                        }
                    }
                }

                if (!fullText) {
                    fullText = 'Không nhận được phản hồi từ hệ thống AI.';
                    assistant.setMarkdown(fullText);
                }
                assistant.finalize();
                if (pendingCards.length) {
                    assistant.setCards(pendingCards);
                }
                if (pendingSuggestions.length) {
                    assistant.setSuggestions(pendingSuggestions);
                }
                history.push({ role: 'user', content: clean });
                history.push({ role: 'assistant', content: fullText });
            } catch (_err) {
                assistant.setMarkdown('Không thể kết nối tới trợ lý AI. Vui lòng thử lại.');
                assistant.finalize({ isError: true });
            } finally {
                isStreaming = false;
                sendBtn.disabled = false;
                setMascotState('happy', assistant.avatarSvgEl);
                setTimeout(() => setMascotState('wide', assistant.avatarSvgEl), 1250);
                inputEl.focus();
            }
        }

        function setOpen(open) {
            panel.hidden = !open;
            launcher.setAttribute('aria-expanded', open ? 'true' : 'false');
            if (open) {
                nudgeInteracted = true;
                hideNudge(false);
                inputEl.focus();
                scrollToBottom(true);
            }
        }

        launcher.addEventListener('click', () => setOpen(panel.hidden));
        closeBtn.addEventListener('click', () => setOpen(false));
        resetBtn.addEventListener('click', () => {
            if (isStreaming) return;
            history = [];
            conversationId = (global.crypto && global.crypto.randomUUID)
                ? global.crypto.randomUUID()
                : String(Date.now());
            renderWelcomeAndSuggestions();
            inputEl.focus();
        });

        document.addEventListener('keydown', (e) => {
            if (e.key === 'Escape' && !panel.hidden) {
                setOpen(false);
            }
        });

        formEl.addEventListener('submit', (e) => {
            e.preventDefault();
            const msg = inputEl.value.trim();
            if (!msg || isStreaming) return;
            inputEl.value = '';
            submitPrompt(msg);
        });

        renderWelcomeAndSuggestions();

        return {
            open: () => setOpen(true),
            close: () => setOpen(false),
            updateConfig(next) {
                if (!next) return;
                if (typeof next.enabled === 'boolean') {
                    cfg.enabled = next.enabled;
                    launcher.hidden = !cfg.enabled;
                    if (!cfg.enabled) setOpen(false);
                }
                if (next.assistantName) {
                    cfg.assistantName = next.assistantName;
                    titleEl.textContent = cfg.assistantName;
                    panel.setAttribute('aria-label', cfg.assistantName);
                }
                if (typeof next.subtitle === 'string' && next.subtitle.trim() && subtitleTextEl) {
                    cfg.subtitle = next.subtitle.trim();
                    subtitleTextEl.textContent = cfg.subtitle;
                }
                if (typeof next.placeholder === 'string' && next.placeholder.trim()) {
                    cfg.placeholder = next.placeholder.trim();
                    inputEl.placeholder = cfg.placeholder;
                }
                if (typeof next.tooltip === 'string' && next.tooltip.trim()) {
                    cfg.tooltip = next.tooltip.trim();
                    launcher.setAttribute('aria-label', cfg.tooltip);
                    if (tipEl) tipEl.textContent = cfg.tooltip;
                }
                if (typeof next.mascotIdleAnimation === 'boolean') {
                    cfg.mascotIdleAnimation = next.mascotIdleAnimation;
                    if (!cfg.mascotIdleAnimation && launcherSvg) {
                        launcherSvg.setAttribute('data-bloub-state', 'wide');
                    }
                }
                if (typeof next.accentColor === 'string') {
                    applyAccentColor(next.accentColor);
                }
                if (next.idleNudge && typeof next.idleNudge === 'object') {
                    if (!next.idleNudge.enabled || !Array.isArray(next.idleNudge.messages) || !next.idleNudge.messages.length) {
                        nudgeCfg = null;
                        hideNudge(false);
                    } else if (nudgeEl && !isNudgeDismissed()) {
                        nudgeCfg = next.idleNudge;
                        const textNode = nudgeEl.querySelector('.vw-ai-nudge__text');
                        if (textNode) textNode.textContent = nudgeCfg.messages[0];
                        hideNudge(false);
                        const dMs = typeof nudgeCfg.delayMs === 'number' ? nudgeCfg.delayMs : 20000;
                        const rMs = typeof nudgeCfg.rotateMs === 'number' ? nudgeCfg.rotateMs : 12000;
                        nudgeTimer = setTimeout(() => {
                            if (!nudgeCfg || !nudgeCfg.enabled || nudgeInteracted || !panel.hidden || launcher.hidden || isNudgeDismissed()) return;
                            nudgeEl.hidden = false;
                            if (nudgeCfg.messages.length > 1) {
                                nudgeRotateTimer = setInterval(() => {
                                    if (!nudgeCfg || nudgeEl.hidden) return;
                                    nudgeIndex = (nudgeIndex + 1) % nudgeCfg.messages.length;
                                    if (textNode) textNode.textContent = nudgeCfg.messages[nudgeIndex];
                                }, rMs);
                            }
                        }, dMs);
                    }
                }
                if (typeof next.enableFeedback === 'boolean') {
                    cfg.enableFeedback = next.enableFeedback;
                }
                if (typeof next.greeting === 'string' && next.greeting.trim()) {
                    cfg.greeting = next.greeting.trim();
                }
                if (Array.isArray(next.quickPrompts)) {
                    cfg.quickPrompts = next.quickPrompts;
                }
                if (history.length === 0) {
                    renderWelcomeAndSuggestions();
                }
            }
        };
    }

    global.VwAiKit = {
        avatarSvg,
        attachEyeTracking,
        renderSafeMarkdown,
        createAgentChat
    };
})(window);
