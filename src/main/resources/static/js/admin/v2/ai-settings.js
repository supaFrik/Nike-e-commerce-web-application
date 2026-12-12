(function () {
    const form = document.getElementById('aiSettingsForm');
    if (!form) return;

    const runtime = document.getElementById('appRuntime');
    const appCtx = (runtime && runtime.dataset.appCtx) || '';
    const csrfToken = (runtime && runtime.dataset.csrfToken) || '';
    const csrfHeader = (runtime && runtime.dataset.csrfHeader) || 'X-CSRF-TOKEN';

    const els = {
        storefrontEnabled: document.getElementById('cfgStorefrontEnabled'),
        adminCopilotEnabled: document.getElementById('cfgAdminCopilotEnabled'),
        enableFeedback: document.getElementById('cfgEnableFeedback'),
        mascotIdleAnimation: document.getElementById('cfgMascotIdleAnimation'),
        accentColor: document.getElementById('cfgAccentColor'),
        accentColorPicker: document.getElementById('cfgAccentColorPicker'),
        assistantName: document.getElementById('cfgAssistantName'),
        storefrontSubtitle: document.getElementById('cfgStorefrontSubtitle'),
        storefrontTooltip: document.getElementById('cfgStorefrontTooltip'),
        storefrontPlaceholder: document.getElementById('cfgStorefrontPlaceholder'),
        idleNudgeEnabled: document.getElementById('cfgIdleNudgeEnabled'),
        idleNudgeDelaySec: document.getElementById('cfgIdleNudgeDelaySec'),
        idleNudgeMessages: document.getElementById('cfgIdleNudgeMessages'),
        adminAssistantName: document.getElementById('cfgAdminAssistantName'),
        adminSubtitle: document.getElementById('cfgAdminSubtitle'),
        adminPlaceholder: document.getElementById('cfgAdminPlaceholder'),
        modelTier: document.getElementById('cfgModelTier'),
        temperature: document.getElementById('cfgTemperature'),
        tempDisplay: document.getElementById('cfgTempDisplay'),
        ragTopK: document.getElementById('cfgRagTopK'),
        hitlLimit: document.getElementById('cfgHitlLimit'),
        sidecarUrl: document.getElementById('cfgSidecarUrl'),
        proxyTimeout: document.getElementById('cfgProxyTimeout'),
        updatedAt: document.getElementById('aiSettingsUpdatedAt'),
        storefrontGreeting: document.getElementById('cfgStorefrontGreeting'),
        storefrontPrompts: document.getElementById('cfgStorefrontPrompts'),
        adminGreeting: document.getElementById('cfgAdminGreeting'),
        adminPrompts: document.getElementById('cfgAdminPrompts'),
        llmProvider: document.getElementById('cfgLlmProvider'),
        llmModel: document.getElementById('cfgLlmModel'),
        llmApiBase: document.getElementById('cfgLlmApiBase'),
        llmApiKey: document.getElementById('cfgLlmApiKey'),
        clearApiKey: document.getElementById('cfgClearApiKey'),
        apiKeyStatusBadge: document.getElementById('cfgApiKeyStatusBadge'),
        testLlmBtn: document.getElementById('aiTestLlmBtn'),
        testLlmResult: document.getElementById('aiTestLlmResult'),
        testLlmResultText: document.getElementById('aiTestLlmResultText'),
        saveBtn: document.getElementById('aiSettingsSaveBtn'),
        resetBtn: document.getElementById('aiSettingsResetBtn'),
        openCopilotBtn: document.getElementById('aiSettingsOpenCopilotBtn')
    };

    const PROVIDER_DEFAULTS = {
        openrouter: { model: 'meta-llama/llama-3.3-70b-instruct:free', apiBase: 'https://openrouter.ai/api/v1', keyHint: 'sk-or-v1-...' },
        gemini: { model: 'gemini-2.5-flash', apiBase: '', keyHint: 'AIza...' },
        groq: { model: 'llama-3.3-70b-versatile', apiBase: 'https://api.groq.com/openai/v1', keyHint: 'gsk_...' },
        openai: { model: 'gpt-4o-mini', apiBase: '', keyHint: 'sk-proj-...' },
        openai_compatible: { model: 'gpt-4o-mini', apiBase: 'https://models.inference.ai.azure.com', keyHint: 'API Key / PAT' }
    };

    function notify(type, message) {
        if (window.AdminToast && typeof window.AdminToast[type] === 'function') {
            window.AdminToast[type](message);
        }
    }

    function headers(json) {
        const h = {};
        if (json) h['Content-Type'] = 'application/json';
        if (csrfToken) h[csrfHeader] = csrfToken;
        return h;
    }

    function parseLines(text) {
        return String(text || '')
            .split(/\r?\n/)
            .map(s => s.trim())
            .filter(Boolean)
            .slice(0, 6);
    }

    function formatDateTime(iso) {
        if (!iso) return '--';
        const d = new Date(iso);
        if (Number.isNaN(d.getTime())) return String(iso);
        return d.toLocaleString('vi-VN', {
            hour: '2-digit',
            minute: '2-digit',
            day: '2-digit',
            month: '2-digit',
            year: 'numeric'
        });
    }

    function hydrate(data) {
        if (!data) return;
        els.storefrontEnabled.checked = Boolean(data.storefrontEnabled);
        els.adminCopilotEnabled.checked = Boolean(data.adminCopilotEnabled);
        els.enableFeedback.checked = Boolean(data.enableFeedback);
        if (els.mascotIdleAnimation) els.mascotIdleAnimation.checked = data.mascotIdleAnimation !== false;
        const accent = /^#[0-9a-fA-F]{6}$/.test(data.accentColor || '') ? data.accentColor : '#111111';
        if (els.accentColor) els.accentColor.value = accent;
        if (els.accentColorPicker) els.accentColorPicker.value = accent;
        applyMascotPreviewAccent(accent);
        els.assistantName.value = data.assistantName || 'VietWear AI';
        if (els.storefrontSubtitle) els.storefrontSubtitle.value = data.storefrontSubtitle || '';
        if (els.storefrontTooltip) els.storefrontTooltip.value = data.storefrontTooltip || '';
        if (els.storefrontPlaceholder) els.storefrontPlaceholder.value = data.storefrontPlaceholder || '';
        if (els.idleNudgeEnabled) els.idleNudgeEnabled.checked = data.idleNudgeEnabled !== false;
        if (els.idleNudgeDelaySec) els.idleNudgeDelaySec.value = Number(data.idleNudgeDelaySec ?? 20);
        if (els.idleNudgeMessages) {
            els.idleNudgeMessages.value = Array.isArray(data.idleNudgeMessages)
                ? data.idleNudgeMessages.join('\n')
                : '';
        }
        if (els.adminAssistantName) els.adminAssistantName.value = data.adminAssistantName || 'Nike Direct AI Copilot';
        if (els.adminSubtitle) els.adminSubtitle.value = data.adminSubtitle || '';
        if (els.adminPlaceholder) els.adminPlaceholder.value = data.adminPlaceholder || '';
        els.modelTier.value = data.modelTier || 'balanced';
        const temp = Number(data.temperature ?? 0.3);
        els.temperature.value = temp.toFixed(2);
        els.tempDisplay.textContent = temp.toFixed(2);
        els.ragTopK.value = Number(data.ragTopK ?? 5);
        els.hitlLimit.value = Number(data.hitlAutoRefundLimit ?? 1000000);
        els.sidecarUrl.textContent = data.sidecarUrl || '--';
        els.proxyTimeout.textContent = (data.proxyTimeoutMs || 30000) + ' ms';
        els.updatedAt.textContent = data.updatedAt ? 'Cập nhật: ' + formatDateTime(data.updatedAt) : 'Mặc định';
        els.storefrontGreeting.value = data.storefrontGreeting || '';
        els.storefrontPrompts.value = Array.isArray(data.storefrontQuickPrompts)
            ? data.storefrontQuickPrompts.join('\n')
            : '';
        els.adminGreeting.value = data.adminGreeting || '';
        els.adminPrompts.value = Array.isArray(data.adminQuickPrompts)
            ? data.adminQuickPrompts.join('\n')
            : '';

        if (els.llmProvider) {
            const prov = data.llmProvider || 'openrouter';
            els.llmProvider.value = prov;
            els.llmModel.value = data.llmModel || (PROVIDER_DEFAULTS[prov] && PROVIDER_DEFAULTS[prov].model) || '';
            els.llmApiBase.value = data.llmApiBase || '';
            els.llmApiKey.value = '';
            els.llmApiKey.placeholder = (PROVIDER_DEFAULTS[prov] && PROVIDER_DEFAULTS[prov].keyHint) || '';
            if (els.clearApiKey) els.clearApiKey.checked = false;
            if (els.apiKeyStatusBadge) {
                if (data.hasApiKey) {
                    els.apiKeyStatusBadge.textContent = 'Đã lưu key: ' + (data.apiKeyMasked || '••••');
                    els.apiKeyStatusBadge.className = 'av2-badge av2-badge-success';
                } else {
                    els.apiKeyStatusBadge.textContent = 'Chưa lưu key';
                    els.apiKeyStatusBadge.className = 'av2-badge av2-badge-neutral';
                }
            }
        }
    }

    async function loadSettings() {
        try {
            const resp = await fetch(`${appCtx}/admin/api/ai/settings`, { credentials: 'same-origin' });
            if (!resp.ok) throw new Error('HTTP ' + resp.status);
            const data = await resp.json();
            hydrate(data);
        } catch (_err) {
            notify('error', 'Không thể tải cấu hình AI.');
        }
    }

    els.temperature.addEventListener('input', () => {
        const v = Number(els.temperature.value);
        if (!Number.isNaN(v)) {
            els.tempDisplay.textContent = Math.max(0, Math.min(1, v)).toFixed(2);
        }
    });

    form.addEventListener('submit', async (e) => {
        e.preventDefault();
        els.saveBtn.disabled = true;
        try {
            const payload = {
                storefrontEnabled: els.storefrontEnabled.checked,
                adminCopilotEnabled: els.adminCopilotEnabled.checked,
                enableFeedback: els.enableFeedback.checked,
                assistantName: els.assistantName.value.trim(),
                modelTier: els.modelTier.value,
                temperature: Number(els.temperature.value) || 0.3,
                ragTopK: Number(els.ragTopK.value) || 5,
                hitlAutoRefundLimit: Number(els.hitlLimit.value) || 0,
                storefrontGreeting: els.storefrontGreeting.value.trim(),
                storefrontQuickPrompts: parseLines(els.storefrontPrompts.value),
                adminGreeting: els.adminGreeting.value.trim(),
                adminQuickPrompts: parseLines(els.adminPrompts.value),
                llmProvider: els.llmProvider ? els.llmProvider.value : 'openrouter',
                llmModel: els.llmModel ? els.llmModel.value.trim() : '',
                llmApiBase: els.llmApiBase ? els.llmApiBase.value.trim() : '',
                llmApiKey: els.llmApiKey ? els.llmApiKey.value.trim() : '',
                clearApiKey: els.clearApiKey ? els.clearApiKey.checked : false,
                storefrontSubtitle: els.storefrontSubtitle ? els.storefrontSubtitle.value.trim() : '',
                storefrontPlaceholder: els.storefrontPlaceholder ? els.storefrontPlaceholder.value.trim() : '',
                storefrontTooltip: els.storefrontTooltip ? els.storefrontTooltip.value.trim() : '',
                adminAssistantName: els.adminAssistantName ? els.adminAssistantName.value.trim() : '',
                adminSubtitle: els.adminSubtitle ? els.adminSubtitle.value.trim() : '',
                adminPlaceholder: els.adminPlaceholder ? els.adminPlaceholder.value.trim() : '',
                idleNudgeEnabled: els.idleNudgeEnabled ? els.idleNudgeEnabled.checked : true,
                idleNudgeDelaySec: els.idleNudgeDelaySec ? (Number(els.idleNudgeDelaySec.value) || 20) : 20,
                idleNudgeMessages: els.idleNudgeMessages ? parseLines(els.idleNudgeMessages.value) : [],
                mascotIdleAnimation: els.mascotIdleAnimation ? els.mascotIdleAnimation.checked : true,
                accentColor: els.accentColor ? els.accentColor.value.trim() : '#111111'
            };
            const resp = await fetch(`${appCtx}/admin/api/ai/settings`, {
                method: 'PUT',
                credentials: 'same-origin',
                headers: headers(true),
                body: JSON.stringify(payload)
            });
            if (!resp.ok) throw new Error('HTTP ' + resp.status);
            const saved = await resp.json();
            hydrate(saved);
            window.dispatchEvent(new CustomEvent('vw:ai-settings-updated', { detail: saved }));
            notify('success', 'Đã lưu cấu hình AI Copilot & đồng bộ Storefront.');
        } catch (_err) {
            notify('error', 'Lưu cấu hình thất bại.');
        } finally {
            els.saveBtn.disabled = false;
        }
    });

    els.resetBtn.addEventListener('click', async () => {
        const confirmed = window.AdminModal && typeof window.AdminModal.confirm === 'function'
            ? await window.AdminModal.confirm({
                title: 'Khôi phục cấu hình AI mặc định?',
                message: 'Toàn bộ lời chào, gợi ý nhanh và tham số mô hình sẽ trở về mặc định.',
                confirmLabel: 'Khôi phục'
            })
            : window.confirm('Khôi phục cấu hình AI mặc định?');
        if (!confirmed) return;

        els.resetBtn.disabled = true;
        try {
            const resp = await fetch(`${appCtx}/admin/api/ai/settings/reset`, {
                method: 'POST',
                credentials: 'same-origin',
                headers: headers(false)
            });
            if (!resp.ok) throw new Error('HTTP ' + resp.status);
            const resetData = await resp.json();
            hydrate(resetData);
            window.dispatchEvent(new CustomEvent('vw:ai-settings-updated', { detail: resetData }));
            notify('success', 'Đã khôi phục cấu hình AI mặc định.');
        } catch (_err) {
            notify('error', 'Không thể khôi phục cấu hình.');
        } finally {
            els.resetBtn.disabled = false;
        }
    });

    if (els.llmProvider) {
        els.llmProvider.addEventListener('change', () => {
            const preset = PROVIDER_DEFAULTS[els.llmProvider.value];
            if (!preset) return;
            els.llmModel.value = preset.model;
            els.llmApiBase.value = preset.apiBase;
            els.llmApiKey.placeholder = preset.keyHint;
        });
    }

    if (els.testLlmBtn) {
        els.testLlmBtn.addEventListener('click', async () => {
            els.testLlmBtn.disabled = true;
            els.testLlmResult.hidden = false;
            els.testLlmResultText.textContent = 'Đang kiểm tra kết nối tới LLM...';
            try {
                const payload = {
                    llmProvider: els.llmProvider.value,
                    llmModel: els.llmModel.value.trim(),
                    llmApiBase: els.llmApiBase.value.trim(),
                    llmApiKey: els.llmApiKey.value.trim()
                };
                const resp = await fetch(`${appCtx}/admin/api/ai/settings/test-llm`, {
                    method: 'POST',
                    credentials: 'same-origin',
                    headers: headers(true),
                    body: JSON.stringify(payload)
                });
                const res = await resp.json();
                if (res && res.ok) {
                    els.testLlmResultText.textContent = `Kết nối thành công (${res.provider} / ${res.model}) — ${res.latencyMs} ms · Phản hồi: "${res.reply}"`;
                    notify('success', `LLM sẵn sàng (${res.latencyMs} ms).`);
                } else {
                    const errText = (res && res.error) || 'Không thể kết nối tới LLM provider.';
                    els.testLlmResultText.textContent = `Chưa kết nối được (${res ? res.provider + ' / ' + res.model : ''}): ${errText}`;
                    notify('error', 'Kiểm tra kết nối LLM chưa thành công.');
                }
            } catch (_err) {
                els.testLlmResultText.textContent = 'Lỗi kết nối tới Spring Boot / AI sidecar.';
                notify('error', 'Lỗi kiểm tra kết nối LLM.');
            } finally {
                els.testLlmBtn.disabled = false;
            }
        });
    }

    if (els.openCopilotBtn) {
        els.openCopilotBtn.addEventListener('click', () => {
            window.dispatchEvent(new CustomEvent('vw:open-admin-copilot'));
        });
    }

    // Mount live interactive VietWear Bloub mascot preview
    const mascotStage = document.getElementById('aiMascotPreviewStage');
    function applyMascotPreviewAccent(hex) {
        if (!mascotStage) return;
        const clean = /^#[0-9a-fA-F]{6}$/.test(hex || '') ? hex.toLowerCase() : '#111111';
        if (clean === '#111111') {
            mascotStage.style.removeProperty('--vw-bloub-body');
        } else {
            mascotStage.style.setProperty('--vw-bloub-body', clean);
        }
    }
    if (els.accentColorPicker && els.accentColor) {
        els.accentColorPicker.addEventListener('input', () => {
            els.accentColor.value = els.accentColorPicker.value;
            applyMascotPreviewAccent(els.accentColorPicker.value);
        });
        els.accentColor.addEventListener('input', () => {
            const v = els.accentColor.value.trim();
            if (/^#[0-9a-fA-F]{6}$/.test(v)) {
                els.accentColorPicker.value = v;
                applyMascotPreviewAccent(v);
            }
        });
    }
    if (mascotStage && window.VwAiKit && typeof window.VwAiKit.avatarSvg === 'function') {
        mascotStage.innerHTML = window.VwAiKit.avatarSvg('vw-mascot-preview-svg', 'wide');
        const previewSvg = mascotStage.querySelector('.vw-bloub-svg');
        if (previewSvg && typeof window.VwAiKit.attachEyeTracking === 'function') {
            window.VwAiKit.attachEyeTracking(previewSvg, 13);
        }
        const stateBtns = document.querySelectorAll('[data-mascot-state]');
        stateBtns.forEach((btn) => {
            btn.addEventListener('click', () => {
                const st = btn.getAttribute('data-mascot-state') || 'wide';
                if (previewSvg) previewSvg.setAttribute('data-bloub-state', st);
                stateBtns.forEach((b) => b.classList.toggle('is-active', b === btn));
            });
        });
    }

    loadSettings();
})();
