<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" %>
<%@ include file="/WEB-INF/views/common/variables.jsp" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Nike Direct — AI KPIs &amp; Eval</title>
    <jsp:include page="/WEB-INF/views/administrator/layout/css.jsp" />
</head>
<body data-admin-v2 data-page="ai-kpis">
<div class="av2-shell">
    <jsp:include page="/WEB-INF/views/administrator/layout/sidebar.jsp">
        <jsp:param name="activeNav" value="ai-kpis" />
    </jsp:include>

    <main class="av2-main">
        <jsp:include page="/WEB-INF/views/administrator/layout/header.jsp">
            <jsp:param name="pageTitle" value="Chỉ số AI" />
        </jsp:include>

        <div class="av2-content-wrap">
            <div class="av2-page-header">
                <div class="av2-page-header-left">
                    <h1 class="av2-page-title">Chỉ số AI</h1>
                </div>
                <div class="av2-page-header-actions">
                    <button type="button" class="av2-btn av2-btn-outline" id="aiKpisRefreshBtn">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <path d="M21 12a9 9 0 0 0-9-9 9.75 9.75 0 0 0-6.74 2.74L3 8"/><path d="M3 3v5h5"/><path d="M3 12a9 9 0 0 0 9 9 9.75 9.75 0 0 0 6.74-2.74L21 16"/><path d="M16 16h5v5"/>
                        </svg>
                        <span>Làm mới</span>
                    </button>
                </div>
            </div>

            <!-- 4 Compact AI & Business KPI Cards (Frame-0 Structured Skeletons) -->
            <section id="aiKpiCards" class="av2-kpi-grid" aria-label="Chỉ số vận hành AI">
                <article class="av2-card"><div class="av2-card-body av2-kpi-card"><span class="av2-skeleton av2-sk-sub" style="width:72px;" aria-hidden="true"></span><span class="av2-skeleton av2-sk-kpi-sm" aria-hidden="true"></span><span class="av2-skeleton av2-sk-sub" style="width:128px;" aria-hidden="true"></span></div></article>
                <article class="av2-card"><div class="av2-card-body av2-kpi-card"><span class="av2-skeleton av2-sk-sub" style="width:88px;" aria-hidden="true"></span><span class="av2-skeleton av2-sk-kpi-sm" aria-hidden="true"></span><span class="av2-skeleton av2-sk-sub" style="width:140px;" aria-hidden="true"></span></div></article>
                <article class="av2-card"><div class="av2-card-body av2-kpi-card"><span class="av2-skeleton av2-sk-sub" style="width:104px;" aria-hidden="true"></span><span class="av2-skeleton av2-sk-kpi" aria-hidden="true"></span><span class="av2-skeleton av2-sk-sub" style="width:120px;" aria-hidden="true"></span></div></article>
                <article class="av2-card"><div class="av2-card-body av2-kpi-card"><span class="av2-skeleton av2-sk-sub" style="width:96px;" aria-hidden="true"></span><span class="av2-skeleton av2-sk-kpi-sm" style="width:88px;" aria-hidden="true"></span><span class="av2-skeleton av2-sk-sub" style="width:96px;" aria-hidden="true"></span></div></article>
            </section>

            <!-- Recent Negative Feedback (Eval Curation Queue) Table Card -->
            <section class="av2-card">
                <div class="av2-card-body" style="display:flex; flex-direction:column; gap:16px;">
                    <div class="av2-card-header" style="margin-bottom:0;">
                        <div>
                            <h2 class="av2-card-title">Phản hồi cần xem xét</h2>
                            <p class="av2-card-desc">Đưa phiên hội thoại chưa hài lòng vào bộ kiểm thử hồi quy AI</p>
                        </div>
                        <span style="font-family:var(--av2-font-mono); font-size:0.75rem; color:var(--av2-ink-500);" id="aiNegFeedbackCount"><span class="av2-skeleton av2-sk-sub" style="width:76px;" aria-hidden="true"></span></span>
                    </div>

                    <div class="av2-table-wrap">
                        <table class="av2-table">
                            <thead>
                            <tr>
                                <th>Mã phiên</th>
                                <th>Kênh</th>
                                <th>Vai trò</th>
                                <th>Nhận xét</th>
                                <th style="text-align:right;">Bộ kiểm thử</th>
                            </tr>
                            </thead>
                            <tbody id="aiNegFeedbackBody">
                            <tr aria-hidden="true"><td><span class="av2-skeleton av2-sk-line-sm" style="width:96px;"></span></td><td><span class="av2-skeleton av2-sk-badge"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:64px;"></span></td><td><span class="av2-skeleton av2-sk-line" style="width:200px;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-btn" style="width:96px; margin-left:auto;"></span></td></tr>
                            <tr aria-hidden="true"><td><span class="av2-skeleton av2-sk-line-sm" style="width:96px;"></span></td><td><span class="av2-skeleton av2-sk-badge"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:64px;"></span></td><td><span class="av2-skeleton av2-sk-line" style="width:168px;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-btn" style="width:96px; margin-left:auto;"></span></td></tr>
                            <tr aria-hidden="true"><td><span class="av2-skeleton av2-sk-line-sm" style="width:96px;"></span></td><td><span class="av2-skeleton av2-sk-badge"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:64px;"></span></td><td><span class="av2-skeleton av2-sk-line" style="width:184px;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-btn" style="width:96px; margin-left:auto;"></span></td></tr>
                            </tbody>
                        </table>
                    </div>
                </div>
            </section>
        </div>
    </main>
</div>

<jsp:include page="/WEB-INF/views/administrator/layout/js.jsp" />
<script src="${env}/js/admin/v2/ai-kpis.js"></script>
</body>
</html>
