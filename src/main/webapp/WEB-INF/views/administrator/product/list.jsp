<%@ include file="/WEB-INF/views/common/variables.jsp" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Nike Direct — Kho Hàng &amp; Biến Thể Sản Phẩm</title>
    <jsp:include page="/WEB-INF/views/administrator/layout/css.jsp" />
</head>
<body data-admin-v2 data-page="products">
<div class="av2-shell">
    <jsp:include page="/WEB-INF/views/administrator/layout/sidebar.jsp">
        <jsp:param name="activeNav" value="products" />
    </jsp:include>

    <main class="av2-main">
        <jsp:include page="/WEB-INF/views/administrator/layout/header.jsp">
            <jsp:param name="pageTitle" value="Sản phẩm & Kho" />
        </jsp:include>

        <div class="av2-content-wrap">
            <!-- Page Header -->
            <div class="av2-page-header">
                <div>
                    <h1 class="av2-page-title">Sản phẩm &amp; Kho</h1>
                </div>
                <div class="av2-page-header-actions">
                    <button class="av2-btn av2-btn-outline" id="exportProductsXlsxBtn" type="button" title="Xuất danh sách sản phẩm và biến thể SKU ra Excel (.xlsx)">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="7 10 12 15 17 10"/><line x1="12" y1="15" x2="12" y2="3"/>
                        </svg>
                        <span id="exportProductsXlsxLabel">Xuất Excel (.xlsx)</span>
                    </button>
                    <a class="av2-btn av2-btn-outline" href="${env}/admin/category/list">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <path d="M12 2H2v10l9.29 9.29c.94.94 2.48.94 3.42 0l6.58-6.58c.94-.94.94-2.48 0-3.42L12 2Z"/><path d="M7 7h.01"/>
                        </svg>
                        <span>Danh mục</span>
                    </a>
                    <a class="av2-btn av2-btn-primary" href="${env}/admin/product/add">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <path d="M5 12h14"/><path d="M12 5v14"/>
                        </svg>
                        <span>Thêm sản phẩm</span>
                    </a>
                </div>
            </div>

            <!-- Compact 4-Card KPI Grid (Frame-0 Skeletons) -->
            <section class="av2-kpi-grid" id="productKpiGrid" aria-label="Thống kê tồn kho sản phẩm">
                <article class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <span class="av2-kpi-label">Tổng mẫu sản phẩm</span>
                        <div class="av2-kpi-value" id="kpiTotalProducts"><span class="av2-skeleton av2-sk-kpi-sm" aria-hidden="true"></span></div>
                    </div>
                </article>

                <article class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <span class="av2-kpi-label">Tổng tồn kho</span>
                        <div class="av2-kpi-value" id="kpiTotalUnits"><span class="av2-skeleton av2-sk-kpi" style="width:96px;" aria-hidden="true"></span></div>
                    </div>
                </article>

                <article class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <span class="av2-kpi-label">Sắp hết (&le; 10)</span>
                        <div class="av2-kpi-value" id="kpiLowStock"><span class="av2-skeleton av2-sk-kpi-sm" aria-hidden="true"></span></div>
                    </div>
                </article>

                <article class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <span class="av2-kpi-label">Hết hàng</span>
                        <div class="av2-kpi-value" id="kpiOutOfStock"><span class="av2-skeleton av2-sk-kpi-sm" aria-hidden="true"></span></div>
                    </div>
                </article>
            </section>

            <!-- Single Table Card -->
            <section class="av2-card">
                <div class="av2-card-body" style="display:flex; flex-direction:column; gap:16px;">
                    <div class="av2-card-header" style="margin-bottom:0;">
                        <div>
                            <h2 class="av2-card-title">Danh mục kiểm kê kho hàng</h2>
                            <p class="av2-card-desc">Chọn Điều chỉnh kho để cập nhật tồn kho theo Màu sắc &times; Kích cỡ</p>
                        </div>
                    </div>

                    <!-- Unified Single-Row Toolbar: Status Tabs + Category Select + Search + Columns -->
                    <div class="av2-toolbar">
                        <div class="av2-tabs-list" id="statusFilterTabs" role="tablist" aria-label="Bộ lọc trạng thái tồn kho">
                            <button class="av2-tabs-trigger is-active" type="button" data-status="ALL">Tất cả</button>
                            <button class="av2-tabs-trigger" type="button" data-status="ACTIVE">Đang bán</button>
                            <button class="av2-tabs-trigger" type="button" data-status="FEW_LEFT">Sắp hết</button>
                            <button class="av2-tabs-trigger" type="button" data-status="OUT_OF_STOCK">Hết hàng</button>
                        </div>

                        <div style="display:flex; align-items:center; gap:8px; flex-wrap:wrap; flex:1 1 260px; justify-content:flex-end;">
                            <select class="av2-select" id="categoryFilterSelect" aria-label="Lọc theo danh mục" style="width:auto; min-width:152px;">
                                <option value="ALL">Tất cả danh mục</option>
                            </select>
                            <input class="av2-input" id="searchInventory" type="search" placeholder="Tìm tên giày, mã SKU" style="flex:1 1 180px; max-width:240px; width:100%;">
                            <button class="av2-btn av2-btn-outline" id="productColumnToggleBtn" type="button">
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                    <rect width="18" height="18" x="3" y="3" rx="2"/><path d="M9 3v18"/><path d="M15 3v18"/>
                                </svg>
                                <span>Cột</span>
                            </button>
                        </div>
                    </div>

                    <!-- Data Table -->
                    <div class="av2-table-wrap">
                        <table class="av2-table" id="productTable">
                            <thead>
                            <tr>
                                <th style="width:48px;">#</th>
                                <th>Sản phẩm &amp; SKU</th>
                                <th>Danh mục</th>
                                <th style="text-align:right;">Giá niêm yết</th>
                                <th style="text-align:right;">Tồn kho</th>
                                <th>Biến thể</th>
                                <th>Trạng thái</th>
                                <th style="text-align:right;">Thao tác</th>
                            </tr>
                            </thead>
                            <tbody id="productTableBody">
                            <tr aria-hidden="true"><td><span class="av2-skeleton av2-sk-line-sm" style="width:20px;"></span></td><td><div class="av2-sk-cell-media"><span class="av2-skeleton av2-sk-thumb"></span><div class="av2-sk-stack"><span class="av2-skeleton av2-sk-line" style="width:72%;"></span><span class="av2-skeleton av2-sk-line-sm" style="width:36%;"></span></div></div></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:64px;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-line" style="width:84px; margin-left:auto;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-line-sm" style="width:60px; margin-left:auto;"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:84px;"></span></td><td><span class="av2-skeleton av2-sk-badge"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-btn" style="width:116px; margin-left:auto;"></span></td></tr>
                            <tr aria-hidden="true"><td><span class="av2-skeleton av2-sk-line-sm" style="width:20px;"></span></td><td><div class="av2-sk-cell-media"><span class="av2-skeleton av2-sk-thumb"></span><div class="av2-sk-stack"><span class="av2-skeleton av2-sk-line" style="width:60%;"></span><span class="av2-skeleton av2-sk-line-sm" style="width:32%;"></span></div></div></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:56px;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-line" style="width:84px; margin-left:auto;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-line-sm" style="width:60px; margin-left:auto;"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:84px;"></span></td><td><span class="av2-skeleton av2-sk-badge"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-btn" style="width:116px; margin-left:auto;"></span></td></tr>
                            <tr aria-hidden="true"><td><span class="av2-skeleton av2-sk-line-sm" style="width:20px;"></span></td><td><div class="av2-sk-cell-media"><span class="av2-skeleton av2-sk-thumb"></span><div class="av2-sk-stack"><span class="av2-skeleton av2-sk-line" style="width:78%;"></span><span class="av2-skeleton av2-sk-line-sm" style="width:38%;"></span></div></div></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:68px;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-line" style="width:84px; margin-left:auto;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-line-sm" style="width:60px; margin-left:auto;"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:84px;"></span></td><td><span class="av2-skeleton av2-sk-badge"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-btn" style="width:116px; margin-left:auto;"></span></td></tr>
                            <tr aria-hidden="true"><td><span class="av2-skeleton av2-sk-line-sm" style="width:20px;"></span></td><td><div class="av2-sk-cell-media"><span class="av2-skeleton av2-sk-thumb"></span><div class="av2-sk-stack"><span class="av2-skeleton av2-sk-line" style="width:66%;"></span><span class="av2-skeleton av2-sk-line-sm" style="width:34%;"></span></div></div></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:60px;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-line" style="width:84px; margin-left:auto;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-line-sm" style="width:60px; margin-left:auto;"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:84px;"></span></td><td><span class="av2-skeleton av2-sk-badge"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-btn" style="width:116px; margin-left:auto;"></span></td></tr>
                            <tr aria-hidden="true"><td><span class="av2-skeleton av2-sk-line-sm" style="width:20px;"></span></td><td><div class="av2-sk-cell-media"><span class="av2-skeleton av2-sk-thumb"></span><div class="av2-sk-stack"><span class="av2-skeleton av2-sk-line" style="width:54%;"></span><span class="av2-skeleton av2-sk-line-sm" style="width:30%;"></span></div></div></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:64px;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-line" style="width:84px; margin-left:auto;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-line-sm" style="width:60px; margin-left:auto;"></span></td><td><span class="av2-skeleton av2-sk-line-sm" style="width:84px;"></span></td><td><span class="av2-skeleton av2-sk-badge"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-btn" style="width:116px; margin-left:auto;"></span></td></tr>
                            </tbody>
                        </table>
                    </div>

                    <!-- Table Footer with Count Badge & Pagination -->
                    <div class="av2-table-footer">
                        <span id="productCountBadge"><span class="av2-skeleton av2-sk-sub" style="width:104px;" aria-hidden="true"></span></span>
                        <nav class="av2-pagination" id="pagination" aria-label="Phân trang danh sách sản phẩm"></nav>
                    </div>
                </div>
            </section>
        </div>
    </main>
</div>

<!-- Slide-Over Drawer: 2D Matrix Stock Adjustment -->
<aside class="av2-drawer-backdrop" id="matrixDrawerBackdrop">
    <div class="av2-drawer" id="matrixDrawer" style="max-width:620px; width:100%;">
        <div class="av2-drawer-header">
            <div style="display:flex; align-items:center; gap:12px; min-width:0;">
                <img class="av2-thumb-sq" id="drawerProductImg" src="" alt="Thumbnail" style="width:44px; height:44px;" />
                <div style="min-width:0;">
                    <h3 class="av2-drawer-title" id="drawerProductName" style="overflow:hidden; text-overflow:ellipsis; white-space:nowrap;">Ma trận Kho biến thể</h3>
                    <div class="av2-drawer-sub" id="drawerProductSub">Điều chỉnh tồn kho theo Màu sắc &times; Kích cỡ</div>
                </div>
            </div>
            <button class="av2-drawer-close" id="matrixDrawerCloseBtn" type="button" aria-label="Đóng">&times;</button>
        </div>

        <div class="av2-drawer-body" id="matrixDrawerBody">
            <div class="av2-skeleton" style="height:120px; margin-bottom:12px;"></div>
            <div class="av2-skeleton" style="height:120px;"></div>
        </div>

        <div class="av2-drawer-footer">
            <button class="av2-btn av2-btn-outline" id="matrixDrawerCancelBtn" type="button">Hủy bỏ</button>
            <button class="av2-btn av2-btn-primary" id="matrixDrawerSaveBtn" type="button">
                <span>Lưu cập nhật tồn kho</span>
            </button>
        </div>
    </div>
</aside>

<jsp:include page="/WEB-INF/views/administrator/layout/js.jsp" />
<script src="${env}/js/admin/pages/product-list.js"></script>
</body>
</html>
