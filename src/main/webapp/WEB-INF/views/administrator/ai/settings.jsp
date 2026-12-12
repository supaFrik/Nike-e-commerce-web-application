<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" %>
<%@ include file="/WEB-INF/views/common/variables.jsp" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Nike Direct — AI Copilot Settings</title>
    <jsp:include page="/WEB-INF/views/administrator/layout/css.jsp" />
    <style>
        .av2-ai-settings-grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 16px;
        }
        @media (max-width: 960px) {
            .av2-ai-settings-grid {
                grid-template-columns: 1fr;
            }
        }
        .av2-setting-row {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 16px;
            padding: 12px 0;
            border-bottom: 1px solid var(--av2-hairline);
        }
        .av2-setting-row:first-of-type {
            padding-top: 2px;
        }
        .av2-setting-row:last-of-type {
            border-bottom: none;
            padding-bottom: 0;
        }
        .av2-setting-label {
            font-size: 0.84rem;
            font-weight: 600;
            color: var(--av2-ink-950);
        }
        .av2-setting-hint {
            font-size: 0.75rem;
            color: var(--av2-ink-500);
            margin-top: 2px;
        }
        .av2-field-stack {
            display: flex;
            flex-direction: column;
            gap: 14px;
        }
        .av2-field-row-2 {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 12px;
        }
        @media (max-width: 560px) {
            .av2-field-row-2 {
                grid-template-columns: 1fr;
            }
        }
        .av2-field-group {
            display: flex;
            flex-direction: column;
            gap: 6px;
        }
        .av2-field-group label {
            font-size: 0.8rem;
            font-weight: 500;
            color: var(--av2-ink-700);
            display: flex;
            align-items: center;
            justify-content: space-between;
        }
        .av2-textarea {
            width: 100%;
            min-height: 88px;
            resize: vertical;
            padding: 10px 12px;
            font-family: var(--av2-font-ui);
            font-size: 0.84rem;
            line-height: 1.5;
            color: var(--av2-ink-950);
            background: var(--av2-surface-core);
            border: 1px solid var(--av2-hairline-strong);
            border-radius: var(--av2-radius-control);
            transition: border-color var(--av2-dur-fast) ease, box-shadow var(--av2-dur-fast) ease;
        }
        .av2-textarea:focus {
            outline: none;
            border-color: var(--av2-ink-950);
            box-shadow: 0 0 0 3px var(--av2-ring-focus);
        }
        .av2-meta-strip {
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 10px;
            padding: 10px 14px;
            border-radius: var(--av2-radius-control);
            background: var(--av2-surface-subtle);
            border: 1px solid var(--av2-hairline);
            font-size: 0.78rem;
            color: var(--av2-ink-600);
        }
        .av2-meta-strip code {
            font-family: ui-monospace, SFMono-Regular, Menlo, Consolas, monospace;
            font-size: 0.76rem;
            color: var(--av2-ink-950);
        }
        .av2-mascot-card {
            grid-column: 1 / -1;
        }
        .av2-mascot-preview-row {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 20px;
            flex-wrap: wrap;
        }
        .av2-mascot-stage {
            display: flex;
            align-items: center;
            gap: 16px;
        }
        .av2-mascot-canvas {
            width: 84px;
            height: 84px;
            border-radius: 20px;
            background: var(--av2-surface-subtle);
            border: 1px solid var(--av2-hairline);
            display: inline-flex;
            align-items: center;
            justify-content: center;
            flex-shrink: 0;
        }
        .av2-mascot-canvas svg {
            width: 68px;
            height: 68px;
            display: block;
        }
        .av2-mascot-controls {
            display: flex;
            align-items: center;
            gap: 6px;
            flex-wrap: wrap;
        }
        .av2-mascot-state-btn.is-active {
            background: var(--av2-primary);
            color: var(--av2-primary-fg);
            border-color: var(--av2-primary);
        }
    </style>
</head>
<body data-admin-v2 data-page="ai-settings">
<div class="av2-shell">
    <jsp:include page="/WEB-INF/views/administrator/layout/sidebar.jsp">
        <jsp:param name="activeNav" value="ai-settings" />
    </jsp:include>

    <main class="av2-main">
        <jsp:include page="/WEB-INF/views/administrator/layout/header.jsp">
            <jsp:param name="pageTitle" value="Cấu hình AI" />
        </jsp:include>

        <div class="av2-content-wrap">
            <div class="av2-page-header">
                <div class="av2-page-header-left">
                    <h1 class="av2-page-title">Cấu hình trợ lý AI</h1>
                </div>
                <div class="av2-page-header-actions">
                    <button type="button" class="av2-btn av2-btn-outline" id="aiSettingsResetBtn">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <path d="M3 12a9 9 0 1 0 9-9 9.75 9.75 0 0 0-6.74 2.74L3 8"/><path d="M3 3v5h5"/>
                        </svg>
                        <span>Mặc định</span>
                    </button>
                    <button type="submit" form="aiSettingsForm" class="av2-btn av2-btn-primary" id="aiSettingsSaveBtn">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <path d="M19 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h11l5 5v11a2 2 0 0 1-2 2z"/><polyline points="17 21 17 13 7 13 7 21"/><polyline points="7 3 7 8 15 8"/>
                        </svg>
                        <span>Lưu cấu hình</span>
                    </button>
                </div>
            </div>

            <form id="aiSettingsForm" class="av2-ai-settings-grid" novalidate>
                <!-- Interactive Mascot Card: Linh vật VietWear (Bloub) -->
                <section class="av2-card av2-mascot-card">
                    <div class="av2-card-body">
                        <div class="av2-mascot-preview-row">
                            <div class="av2-mascot-stage">
                                <div class="av2-mascot-canvas" id="aiMascotPreviewStage" aria-label="Linh vật VietWear Bloub"></div>
                                <div>
                                    <h2 class="av2-card-title" style="margin:0;">Linh vật VietWear</h2>
                                    <div class="av2-setting-hint" style="margin-top:4px;">Biểu cảm SVG phản hồi theo trạng thái hội thoại</div>
                                </div>
                            </div>
                            <div class="av2-mascot-controls" role="group" aria-label="Xem thử biểu cảm linh vật">
                                <button type="button" class="av2-btn av2-btn-outline av2-btn-sm av2-mascot-state-btn is-active" data-mascot-state="wide">Wide</button>
                                <button type="button" class="av2-btn av2-btn-outline av2-btn-sm av2-mascot-state-btn" data-mascot-state="wink">Wink</button>
                                <button type="button" class="av2-btn av2-btn-outline av2-btn-sm av2-mascot-state-btn" data-mascot-state="thinking">Thinking</button>
                                <button type="button" class="av2-btn av2-btn-outline av2-btn-sm av2-mascot-state-btn" data-mascot-state="happy">Happy</button>
                            </div>
                        </div>
                    </div>
                </section>

                <!-- LLM Provider & Model Manager Card (No .env editing needed) -->
                <section class="av2-card av2-mascot-card">
                    <div class="av2-card-body av2-field-stack">
                        <div class="av2-card-header" style="margin-bottom:0;">
                            <div>
                                <h2 class="av2-card-title">LLM Provider &amp; API Key</h2>
                                <div class="av2-setting-hint">Hỗ trợ OpenRouter (:free), Google Gemini, Groq, OpenAI — mã hóa AES-256-GCM trong DB, không cần sửa .env</div>
                            </div>
                            <div style="display:flex; align-items:center; gap:8px; flex-wrap:wrap;">
                                <span class="av2-badge av2-badge-neutral" id="cfgApiKeyStatusBadge">Chưa lưu key</span>
                                <button type="button" class="av2-btn av2-btn-outline av2-btn-sm" id="aiTestLlmBtn">
                                    <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                        <polygon points="5 3 19 12 5 21 5 3"/>
                                    </svg>
                                    <span>Kiểm tra kết nối</span>
                                </button>
                            </div>
                        </div>

                        <div class="av2-field-row-2">
                            <div class="av2-field-group">
                                <label for="cfgLlmProvider">Provider</label>
                                <select class="av2-select" id="cfgLlmProvider" name="llmProvider">
                                    <option value="openrouter">OpenRouter (Free Tier :free + Đa model — Khuyên dùng)</option>
                                    <option value="gemini">Google Gemini (AI Studio Free Tier — AIza...)</option>
                                    <option value="groq">Groq Cloud (Free Tier Siêu Nhanh — gsk_...)</option>
                                    <option value="openai">OpenAI (GPT-4o / GPT-4o-mini)</option>
                                    <option value="openai_compatible">OpenAI-Compatible (Custom Endpoint)</option>
                                </select>
                            </div>
                            <div class="av2-field-group">
                                <label for="cfgLlmModel">Model Name</label>
                                <input type="text" class="av2-input" id="cfgLlmModel" name="llmModel" maxlength="120" placeholder="meta-llama/llama-3.3-70b-instruct:free" />
                            </div>
                        </div>

                        <div class="av2-field-row-2">
                            <div class="av2-field-group">
                                <label for="cfgLlmApiBase">API Base URL</label>
                                <input type="text" class="av2-input" id="cfgLlmApiBase" name="llmApiBase" maxlength="255" placeholder="https://openrouter.ai/api/v1" />
                            </div>
                            <div class="av2-field-group">
                                <label for="cfgLlmApiKey">
                                    <span>API Key (để trống để giữ nguyên key đã lưu)</span>
                                    <label style="display:inline-flex; align-items:center; gap:5px; font-size:0.74rem; color:var(--av2-ink-500); cursor:pointer;">
                                        <input type="checkbox" id="cfgClearApiKey" />
                                        <span>Xóa key</span>
                                    </label>
                                </label>
                                <input type="password" class="av2-input" id="cfgLlmApiKey" name="llmApiKey" autocomplete="new-password" placeholder="sk-or-v1-..." />
                            </div>
                        </div>

                        <div class="av2-meta-strip" id="aiTestLlmResult" hidden>
                            <span id="aiTestLlmResultText"></span>
                        </div>
                    </div>
                </section>

                <!-- Card 1: Channels & Visibility -->
                <section class="av2-card">
                    <div class="av2-card-body av2-field-stack">
                        <div class="av2-card-header" style="margin-bottom:0;">
                            <h2 class="av2-card-title">Kênh hiển thị</h2>
                            <span class="av2-badge av2-badge-success" id="aiSettingsLiveBadge">Live Sync</span>
                        </div>

                        <div class="av2-setting-row">
                            <div>
                                <div class="av2-setting-label">Storefront AI Bubble</div>
                                <div class="av2-setting-hint">Hiển thị bong bóng chat AI cho khách mua hàng</div>
                            </div>
                            <label class="av2-switch">
                                <input type="checkbox" id="cfgStorefrontEnabled" name="storefrontEnabled" checked />
                                <span class="av2-switch-slider"></span>
                            </label>
                        </div>

                        <div class="av2-setting-row">
                            <div>
                                <div class="av2-setting-label">Admin AI Copilot Bubble</div>
                                <div class="av2-setting-hint">Hiển thị bong bóng Copilot nổi ở góc dưới quản trị</div>
                            </div>
                            <label class="av2-switch">
                                <input type="checkbox" id="cfgAdminCopilotEnabled" name="adminCopilotEnabled" checked />
                                <span class="av2-switch-slider"></span>
                            </label>
                        </div>

                        <div class="av2-setting-row">
                            <div>
                                <div class="av2-setting-label">Đánh giá câu trả lời (CSAT)</div>
                                <div class="av2-setting-hint">Bật nút Thích / Không thích trong thanh thao tác tin nhắn</div>
                            </div>
                            <label class="av2-switch">
                                <input type="checkbox" id="cfgEnableFeedback" name="enableFeedback" checked />
                                <span class="av2-switch-slider"></span>
                            </label>
                        </div>

                        <div class="av2-setting-row">
                            <div>
                                <div class="av2-setting-label">Biểu cảm tự động Bloub (Idle)</div>
                                <div class="av2-setting-hint">Chớp mắt, ngó quanh, ngủ gật khi bong bóng chat ở trạng thái chờ</div>
                            </div>
                            <label class="av2-switch">
                                <input type="checkbox" id="cfgMascotIdleAnimation" name="mascotIdleAnimation" checked />
                                <span class="av2-switch-slider"></span>
                            </label>
                        </div>

                        <div class="av2-field-row-2" style="margin-top:4px;">
                            <div class="av2-field-group">
                                <label for="cfgAssistantName">Tên hiển thị Storefront</label>
                                <input type="text" class="av2-input" id="cfgAssistantName" name="assistantName" maxlength="80" placeholder="VietWear AI" required />
                            </div>
                            <div class="av2-field-group">
                                <label for="cfgAccentColor">Màu chủ đạo (Accent)</label>
                                <div style="display:flex; align-items:center; gap:8px;">
                                    <input type="color" id="cfgAccentColorPicker" value="#111111" style="width:40px; height:36px; border:1px solid var(--av2-hairline-strong); border-radius:8px; padding:2px; background:transparent; cursor:pointer;" aria-label="Chọn màu chủ đạo" />
                                    <input type="text" class="av2-input" id="cfgAccentColor" name="accentColor" maxlength="20" placeholder="#111111" style="flex:1;" />
                                </div>
                            </div>
                        </div>
                    </div>
                </section>

                <!-- Card 2: Model, RAG & HITL Guardrails -->
                <section class="av2-card">
                    <div class="av2-card-body av2-field-stack">
                        <div class="av2-card-header" style="margin-bottom:0;">
                            <h2 class="av2-card-title">Mô hình &amp; Guardrails</h2>
                            <span class="av2-badge av2-badge-neutral" id="aiSettingsUpdatedAt">--</span>
                        </div>

                        <div class="av2-field-group">
                            <label for="cfgModelTier">Model Tier</label>
                            <select class="av2-select" id="cfgModelTier" name="modelTier">
                                <option value="fast">Fast — Phản hồi nhanh, độ trễ thấp</option>
                                <option value="balanced">Balanced — Cân bằng tốc độ &amp; độ chính xác</option>
                                <option value="reasoning">Reasoning — Suy luận sâu cho SOP &amp; khiếu nại</option>
                            </select>
                        </div>

                        <div class="av2-field-row-2">
                            <div class="av2-field-group">
                                <label for="cfgTemperature">
                                    <span>Temperature</span>
                                    <span id="cfgTempDisplay" style="font-variant-numeric:tabular-nums; color:var(--av2-ink-950);">0.30</span>
                                </label>
                                <input type="number" class="av2-input" id="cfgTemperature" name="temperature" min="0" max="1" step="0.05" value="0.30" />
                            </div>
                            <div class="av2-field-group">
                                <label for="cfgRagTopK">RAG Top-K (1–15)</label>
                                <input type="number" class="av2-input" id="cfgRagTopK" name="ragTopK" min="1" max="15" step="1" value="5" />
                            </div>
                        </div>

                        <div class="av2-field-group">
                            <label for="cfgHitlLimit">Ngưỡng duyệt HITL hoàn tiền (VND)</label>
                            <input type="number" class="av2-input" id="cfgHitlLimit" name="hitlAutoRefundLimit" min="0" max="100000000" step="50000" value="1000000" />
                        </div>

                        <div class="av2-meta-strip">
                            <span>Sidecar: <code id="cfgSidecarUrl">--</code></span>
                            <span>Timeout: <code id="cfgProxyTimeout">--</code></span>
                        </div>
                    </div>
                </section>

                <!-- Card 3: Storefront Greeting & Quick Prompts -->
                <section class="av2-card">
                    <div class="av2-card-body av2-field-stack">
                        <div class="av2-card-header" style="margin-bottom:0;">
                            <h2 class="av2-card-title">Storefront Chat</h2>
                            <a class="av2-btn av2-btn-ghost av2-btn-sm" href="${env}/" target="_blank" rel="noopener">Mở Storefront ↗</a>
                        </div>

                        <div class="av2-field-row-2">
                            <div class="av2-field-group">
                                <label for="cfgStorefrontSubtitle">Phụ đề trạng thái</label>
                                <input type="text" class="av2-input" id="cfgStorefrontSubtitle" name="storefrontSubtitle" maxlength="100" placeholder="Trợ lý mua sắm 24/7" />
                            </div>
                            <div class="av2-field-group">
                                <label for="cfgStorefrontTooltip">Tooltip khi rê chuột</label>
                                <input type="text" class="av2-input" id="cfgStorefrontTooltip" name="storefrontTooltip" maxlength="80" placeholder="Chat với VietWear AI" />
                            </div>
                        </div>

                        <div class="av2-field-group">
                            <label for="cfgStorefrontPlaceholder">Placeholder ô nhập</label>
                            <input type="text" class="av2-input" id="cfgStorefrontPlaceholder" name="storefrontPlaceholder" maxlength="160" placeholder="Hỏi về sản phẩm, chọn size, đơn hàng..." />
                        </div>

                        <div class="av2-field-group">
                            <label for="cfgStorefrontGreeting">Lời chào mở đầu</label>
                            <textarea class="av2-textarea" id="cfgStorefrontGreeting" name="storefrontGreeting" maxlength="600" rows="3"></textarea>
                        </div>

                        <div class="av2-field-group">
                            <label for="cfgStorefrontPrompts">Gợi ý nhanh (mỗi dòng 1 câu, tối đa 6)</label>
                            <textarea class="av2-textarea" id="cfgStorefrontPrompts" name="storefrontQuickPrompts" maxlength="1000" rows="4"></textarea>
                        </div>

                        <div class="av2-setting-row" style="border-top:1px solid var(--av2-hairline); padding-top:12px;">
                            <div>
                                <div class="av2-setting-label">Bong bóng gợi ý chủ động (Idle Nudge)</div>
                                <div class="av2-setting-hint">Hiện lời nhắn cạnh Bloub khi khách dừng xem trang</div>
                            </div>
                            <label class="av2-switch">
                                <input type="checkbox" id="cfgIdleNudgeEnabled" name="idleNudgeEnabled" checked />
                                <span class="av2-switch-slider"></span>
                            </label>
                        </div>

                        <div class="av2-field-group">
                            <label for="cfgIdleNudgeDelaySec">Thời gian chờ hiện Nudge (giây, 5–120)</label>
                            <input type="number" class="av2-input" id="cfgIdleNudgeDelaySec" name="idleNudgeDelaySec" min="5" max="120" step="1" value="20" />
                        </div>

                        <div class="av2-field-group">
                            <label for="cfgIdleNudgeMessages">Danh sách lời nhắn Nudge (mỗi dòng 1 câu, tối đa 6)</label>
                            <textarea class="av2-textarea" id="cfgIdleNudgeMessages" name="idleNudgeMessages" maxlength="1000" rows="3"></textarea>
                        </div>
                    </div>
                </section>

                <!-- Card 4: Admin Copilot Greeting & Quick Prompts -->
                <section class="av2-card">
                    <div class="av2-card-body av2-field-stack">
                        <div class="av2-card-header" style="margin-bottom:0;">
                            <h2 class="av2-card-title">Admin AI Copilot</h2>
                            <button type="button" class="av2-btn av2-btn-ghost av2-btn-sm" id="aiSettingsOpenCopilotBtn">Mở thử Copilot</button>
                        </div>

                        <div class="av2-field-row-2">
                            <div class="av2-field-group">
                                <label for="cfgAdminAssistantName">Tên hiển thị Copilot</label>
                                <input type="text" class="av2-input" id="cfgAdminAssistantName" name="adminAssistantName" maxlength="80" placeholder="Nike Direct AI Copilot" />
                            </div>
                            <div class="av2-field-group">
                                <label for="cfgAdminSubtitle">Phụ đề trạng thái</label>
                                <input type="text" class="av2-input" id="cfgAdminSubtitle" name="adminSubtitle" maxlength="100" placeholder="Internal Ops Assistant" />
                            </div>
                        </div>

                        <div class="av2-field-group">
                            <label for="cfgAdminPlaceholder">Placeholder ô nhập nội bộ</label>
                            <input type="text" class="av2-input" id="cfgAdminPlaceholder" name="adminPlaceholder" maxlength="160" placeholder="Truy vấn đơn hàng, tồn kho SKU, Customer 360, SOP..." />
                        </div>

                        <div class="av2-field-group">
                            <label for="cfgAdminGreeting">Lời chào mở đầu</label>
                            <textarea class="av2-textarea" id="cfgAdminGreeting" name="adminGreeting" maxlength="600" rows="3"></textarea>
                        </div>

                        <div class="av2-field-group">
                            <label for="cfgAdminPrompts">Gợi ý nhanh nội bộ (mỗi dòng 1 câu, tối đa 6)</label>
                            <textarea class="av2-textarea" id="cfgAdminPrompts" name="adminQuickPrompts" maxlength="1000" rows="4"></textarea>
                        </div>
                    </div>
                </section>
            </form>
        </div>
    </main>
</div>

<jsp:include page="/WEB-INF/views/administrator/layout/js.jsp" />
<script src="${env}/js/admin/v2/ai-settings.js"></script>
</body>
</html>
