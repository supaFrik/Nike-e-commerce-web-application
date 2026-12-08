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
            <jsp:param name="pageTitle" value="Danh sách sản phẩm" />
        </jsp:include>

        <div class="av2-content-wrap">
            <!-- Standardized Shadcn Page Header -->
            <div class="av2-page-header">
                <div>
                    <h1 class="av2-page-title">Kho Hàng &amp; Sản Phẩm</h1>
                </div>
                <div class="av2-page-header-actions">
                    <button class="av2-btn av2-btn-outline" id="exportProductsXlsxBtn" type="button" title="Xuất danh sách sản phẩm và biến thể SKU ra Excel (.xlsx)">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="7 10 12 15 17 10"/><line x1="12" y1="15" x2="12" y2="3"/>
                        </svg>
                        <span id="exportProductsXlsxLabel">Xuất Excel (.xlsx)</span>
                    </button>
                    <a class="av2-btn av2-btn-outline" href="${env}/admin/category/list">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <path d="M12 2H2v10l9.29 9.29c.94.94 2.48.94 3.42 0l6.58-6.58c.94-.94.94-2.48 0-3.42L12 2Z"/><path d="M7 7h.01"/>
                        </svg>
                        <span>Danh mục</span>
                    </a>
                    <a class="av2-btn av2-btn-primary" href="${env}/admin/product/add">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <path d="M5 12h14"/><path d="M12 5v14"/>
                        </svg>
                        <span>Thêm sản phẩm</span>
                    </a>
                </div>
            </div>

            <!-- Compact 4-Card KPI Grid (shadcnuikit Product List Parity) -->
            <section class="av2-kpi-grid" id="productKpiGrid" aria-label="Thống kê tồn kho sản phẩm">
                <div class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <div class="av2-kpi-header">
                            <span class="av2-kpi-label">Tổng sản phẩm</span>
                            <svg class="av2-kpi-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                <path d="m7.5 4.27 9 5.15"/><path d="M21 8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16Z"/><path d="m3.3 7 8.7 5 8.7-5"/><path d="M12 22V12"/>
                            </svg>
                        </div>
                        <div class="av2-kpi-value" id="kpiTotalProducts">0</div>
                    </div>
                </div>

                <div class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <div class="av2-kpi-header">
                            <span class="av2-kpi-label">Tồn kho</span>
                            <svg class="av2-kpi-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                <path d="m12.83 2.18a2 2 0 0 0-1.66 0L2.6 6.08a1 1 0 0 0 0 1.83l8.58 3.91a2 2 0 0 0 1.66 0l8.58-3.9a1 1 0 0 0 0-1.83Z"/><path d="m22 17.65-9.17 4.16a2 2 0 0 1-1.66 0L2 17.65"/><path d="m22 12.65-9.17 4.16a2 2 0 0 1-1.66 0L2 12.65"/>
                            </svg>
                        </div>
                        <div class="av2-kpi-value" id="kpiTotalUnits">0</div>
                    </div>
                </div>

                <div class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <div class="av2-kpi-header">
                            <span class="av2-kpi-label">Sắp hết (&le; 10)</span>
                            <svg class="av2-kpi-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                <path d="m21.73 18-8-14a2 2 0 0 0-3.48 0l-8 14A2 2 0 0 0 4 21h16a2 2 0 0 0 1.73-3Z"/><path d="M12 9v4"/><path d="M12 17h.01"/>
                            </svg>
                        </div>
                        <div class="av2-kpi-value" id="kpiLowStock" style="color:var(--av2-status-warn);">0</div>
                    </div>
                </div>

                <div class="av2-card">
                    <div class="av2-card-body av2-kpi-card">
                        <div class="av2-kpi-header">
                            <span class="av2-kpi-label">Hết hàng</span>
                            <svg class="av2-kpi-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                <circle cx="12" cy="12" r="10"/><path d="m15 9-6 6"/><path d="m9 9 6 6"/>
                            </svg>
                        </div>
                        <div class="av2-kpi-value" id="kpiOutOfStock" style="color:var(--av2-status-danger);">0</div>
                    </div>
                </div>
            </section>

            <!-- Single Shadcn Table Card -->
            <section class="av2-card">
                <div class="av2-card-body" style="display:flex; flex-direction:column; gap:14px;">
                    <div class="av2-card-header" style="margin-bottom:0;">
                        <div>
                            <h2 class="av2-card-title">Danh mục kiểm kê kho hàng</h2>
                            <p class="av2-card-desc">Bấm vào nút "Điều chỉnh kho" trên từng sản phẩm để mở ma trận Màu &times; Kích cỡ.</p>
                        </div>
                    </div>

                    <!-- Responsive Toolbar: Segmented Tabs + Search + Columns -->
                    <div class="av2-toolbar">
                        <div class="av2-tabs-list" id="statusFilterTabs" role="tablist" aria-label="Bộ lọc trạng thái tồn kho">
                            <button class="av2-tabs-trigger is-active" type="button" data-status="ALL">Tất cả</button>
                            <button class="av2-tabs-trigger" type="button" data-status="ACTIVE">Đang bán</button>
                            <button class="av2-tabs-trigger" type="button" data-status="FEW_LEFT">Sắp hết hàng</button>
                            <button class="av2-tabs-trigger" type="button" data-status="OUT_OF_STOCK">Hết hàng</button>
                        </div>

                        <div style="display:flex; align-items:center; gap:8px; flex-wrap:wrap; flex:1 1 220px; justify-content:flex-end;">
                            <input class="av2-input" id="searchInventory" type="search" placeholder="Tìm tên giày, danh mục, SKU..." style="flex:1 1 200px; max-width:280px; width:100%;">
                            <button class="av2-btn av2-btn-outline" id="productColumnToggleBtn" type="button">
                                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                    <rect width="18" height="18" x="3" y="3" rx="2"/><path d="M9 3v18"/><path d="M15 3v18"/>
                                </svg>
                                <span>Cột</span>
                            </button>
                        </div>
                    </div>

                    <!-- Category Filter Chips -->
                    <div class="av2-chip-row" id="categoryFilterRow"></div>

                    <!-- Data Table -->
                    <div class="av2-table-wrap">
                        <table class="av2-table" id="productTable">
                            <thead>
                            <tr>
                                <th style="width:48px;">#</th>
                                <th>Sản phẩm &amp; SKU</th>
                                <th>Danh mục</th>
                                <th style="text-align:right;">Giá niêm yết</th>
                                <th style="text-align:center;">Tồn kho vật lý</th>
                                <th>Phân bổ biến thể</th>
                                <th>Trạng thái</th>
                                <th style="text-align:right;">Thao tác</th>
                            </tr>
                            </thead>
                            <tbody id="productTableBody">
                            <tr>
                                <td colspan="8" style="text-align:center; padding:40px 0; color:var(--av2-ink-500);">Đang tải dữ liệu kho hàng...</td>
                            </tr>
                            </tbody>
                        </table>
                    </div>

                    <!-- Table Footer with Count Badge & Pagination -->
                    <div class="av2-table-footer">
                        <span id="productCountBadge">Đang tải...</span>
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
