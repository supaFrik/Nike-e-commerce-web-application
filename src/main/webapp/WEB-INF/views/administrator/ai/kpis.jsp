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
            <jsp:param name="pageTitle" value="AI KPIs & Eval" />
        </jsp:include>

        <div class="av2-content-wrap">
            <!-- Single Clean Page Action Header -->
            <div class="av2-page-header">
                <div class="av2-page-header-left">
                    <h1 class="av2-page-title">AI KPIs &amp; Eval</h1>
                </div>
                <div class="av2-page-header-actions">
                    <button type="button" class="av2-btn av2-btn-outline" id="aiKpisRefreshBtn">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <path d="M21 12a9 9 0 0 0-9-9 9.75 9.75 0 0 0-6.74 2.74L3 8"/><path d="M3 3v5h5"/><path d="M3 12a9 9 0 0 0 9 9 9.75 9.75 0 0 0 6.74-2.74L21 16"/><path d="M16 16h5v5"/>
                        </svg>
                        <span>Làm mới</span>
                    </button>
                </div>
            </div>

            <!-- 4 Compact AI & Business KPI Cards -->
            <section id="aiKpiCards" class="av2-kpi-grid" aria-label="Chỉ số vận hành AI">
                <div class="av2-card"><div class="av2-card-body av2-kpi-card"><div class="av2-skeleton" style="height:76px;"></div></div></div>
                <div class="av2-card"><div class="av2-card-body av2-kpi-card"><div class="av2-skeleton" style="height:76px;"></div></div></div>
                <div class="av2-card"><div class="av2-card-body av2-kpi-card"><div class="av2-skeleton" style="height:76px;"></div></div></div>
                <div class="av2-card"><div class="av2-card-body av2-kpi-card"><div class="av2-skeleton" style="height:76px;"></div></div></div>
            </section>

            <!-- Recent Negative Feedback (Eval Curation Queue) Table Card -->
            <section class="av2-card">
                <div class="av2-card-body" style="display:flex; flex-direction:column; gap:14px;">
                    <div class="av2-card-header" style="margin-bottom:0;">
                        <div>
                            <h2 class="av2-card-title">Recent Negative Feedback (Eval Curation Queue)</h2>
                            <p class="av2-card-desc">Đưa các phiên hội thoại bị đánh giá chưa hài lòng vào bộ kiểm thử hồi quy AI (Eval Dataset).</p>
                        </div>
                        <span class="av2-badge av2-badge-neutral" id="aiNegFeedbackCount">Đang tải...</span>
                    </div>

                    <div class="av2-table-wrap">
                        <table class="av2-table">
                            <thead>
                            <tr>
                                <th>Trace ID</th>
                                <th>Channel</th>
                                <th>Role</th>
                                <th>Comment</th>
                                <th style="text-align:right;">Eval Dataset</th>
                            </tr>
                            </thead>
                            <tbody id="aiNegFeedbackBody">
                            <tr>
                                <td colspan="5" style="padding:28px 12px; text-align:center; color:var(--av2-ink-500);">Đang tải dữ liệu AI KPIs...</td>
                            </tr>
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
