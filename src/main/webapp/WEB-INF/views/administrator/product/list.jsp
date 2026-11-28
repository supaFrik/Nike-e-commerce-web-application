<%@ include file="/WEB-INF/views/common/variables.jsp" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Nike Inventory Matrix — Kho Hàng & Biến Thể</title>
    <jsp:include page="/WEB-INF/views/administrator/layout/css.jsp" />
</head>
<body data-admin-v2 data-page="products">
<div class="av2-shell">
    <jsp:include page="/WEB-INF/views/administrator/layout/sidebar.jsp">
        <jsp:param name="activeNav" value="products" />
    </jsp:include>

    <main class="av2-main">
        <!-- Top Global Header (Shadcn style) -->
        <jsp:include page="/WEB-INF/views/administrator/layout/header.jsp" />

        <!-- Topbar -->
        <header class="av2-topbar">
            <div class="av2-topbar-inner">
                <div>
                    <div class="av2-eyebrow">
                        <span class="av2-eyebrow-dot"></span>
                        <span>CATALOG OPERATIONS / INVENTORY MATRIX</span>
                    </div>
                    <h1 class="av2-page-title">Kho Hàng & Biến Thể Sản Phẩm</h1>
                    <p class="av2-page-subtitle">Theo dõi phân bổ màu sắc, kích cỡ, điều chỉnh tồn kho tức thì và kiểm soát ngưỡng cạn hàng.</p>
                </div>
                <div style="display:flex; align-items:center; gap:10px;">
                    <a class="av2-btn av2-btn-outline" href="${env}/admin/category/list">Danh mục</a>
                    <a class="av2-btn av2-btn-primary" href="${env}/admin/product/add">
                        <span>+ Thêm sản phẩm</span>
                    </a>
                </div>
            </div>
        </header>

        <div class="av2-content-wrap">
            <!-- 4 Double-Bezel KPI Cards -->
            <section class="av2-kpi-grid" id="productKpiGrid">
                <div class="av2-bezel">
                    <div class="av2-bezel-core av2-kpi-card">
                        <div class="av2-kpi-header">
                            <span class="av2-kpi-label">Tổng sản phẩm</span>
                        </div>
                        <div class="av2-kpi-value" id="kpiTotalProducts">0</div>
                        <div class="av2-kpi-sub">Mẫu mã đang lưu hành trong hệ thống</div>
                    </div>
                </div>

                <div class="av2-bezel">
                    <div class="av2-bezel-core av2-kpi-card">
                        <div class="av2-kpi-header">
                            <span class="av2-kpi-label">Tổng đơn vị tồn kho</span>
                        </div>
                        <div class="av2-kpi-value" id="kpiTotalUnits">0</div>
                        <div class="av2-kpi-sub">Số lượng giày trên toàn bộ biến thể</div>
                    </div>
                </div>

                <div class="av2-bezel">
                    <div class="av2-bezel-core av2-kpi-card">
                        <div class="av2-kpi-header">
                            <span class="av2-kpi-label">Sắp hết hàng</span>
                        </div>
                        <div class="av2-kpi-value" id="kpiLowStock" style="color:var(--av2-status-warn);">0</div>
                        <div class="av2-kpi-sub">Tồn kho dưới ngưỡng (&le; 10 đôi)</div>
                    </div>
                </div>

                <div class="av2-bezel">
                    <div class="av2-bezel-core av2-kpi-card">
                        <div class="av2-kpi-header">
                            <span class="av2-kpi-label">Hết hàng (Hết size)</span>
                        </div>
                        <div class="av2-kpi-value" id="kpiOutOfStock" style="color:var(--av2-status-danger);">0</div>
                        <div class="av2-kpi-sub">Cần nhập kho hoặc tái kích hoạt</div>
                    </div>
                </div>
            </section>

            <!-- Main Inventory Table in Double-Bezel -->
            <section class="av2-bezel">
                <div class="av2-bezel-core" style="display:flex; flex-direction:column; gap:20px;">
                    <div style="display:flex; align-items:center; justify-content:space-between; flex-wrap:wrap; gap:12px;">
                        <div>
                            <h3 style="margin:0; font-family:var(--av2-font-heading); font-size:1.15rem; font-weight:700;">Danh mục kiểm kê kho hàng</h3>
                            <p style="margin:4px 0 0; font-size:0.82rem; color:var(--av2-ink-500);">Bấm vào nút "Điều chỉnh kho" trên từng sản phẩm để mở ma trận Màu &times; Kích cỡ.</p>
                        </div>
                        <span class="av2-badge av2-badge-neutral" id="productCountBadge">Đang tải...</span>
                    </div>

                    <!-- Toolbar & Filters -->
                    <div class="av2-toolbar" style="flex-direction:column; align-items:stretch; gap:12px;">
                        <div style="display:flex; align-items:center; justify-content:space-between; flex-wrap:wrap; gap:12px;">
                            <!-- Status Chips -->
                            <div class="av2-chip-row" id="statusFilterTabs">
                                <button class="av2-chip is-active" type="button" data-status="ALL">Tất cả</button>
                                <button class="av2-chip" type="button" data-status="ACTIVE">Đang bán</button>
                                <button class="av2-chip" type="button" data-status="FEW_LEFT">Sắp hết hàng</button>
                                <button class="av2-chip" type="button" data-status="OUT_OF_STOCK">Hết hàng</button>
                            </div>
                            <!-- Search & Column Toggle -->
                            <div style="display:flex; align-items:center; gap:8px;">
                                <input class="av2-input" id="searchInventory" type="search" placeholder="Tìm theo tên giày, danh mục, phân loại..." style="min-width:300px;">
                                <button class="av2-btn av2-btn-outline" id="productColumnToggleBtn" type="button" style="display:flex; align-items:center; gap:6px;">
                                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 3h7a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2h-7m0-18H5a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h7m0-18v18"/></svg>
                                    <span>Cột ▾</span>
                                </button>
                            </div>
                        </div>

                        <!-- Category Filters -->
                        <div class="av2-chip-row" id="categoryFilterRow" style="padding-top:4px; border-top:1px solid var(--av2-hairline);"></div>
                    </div>

                    <!-- Table -->
                    <div class="av2-table-wrap" style="box-shadow:none; border:none; padding:0;">
                        <table class="av2-table" id="productTable">
                            <thead>
                            <tr>
                                <th style="width:50px;">#</th>
                                <th>SẢN PHẨM & SKU</th>
                                <th>DANH MỤC</th>
                                <th style="text-align:right;">GIÁ NIÊM YẾT</th>
                                <th style="text-align:center;">TỒN KHO VẬT LÝ</th>
                                <th>PHÂN BỔ BIẾN THỂ</th>
                                <th>TRẠNG THÁI</th>
                                <th style="text-align:right;">THAO TÁC</th>
                            </tr>
                            </thead>
                            <tbody id="productTableBody">
                            <tr>
                                <td colspan="8" style="text-align:center; padding:40px 0; color:var(--av2-ink-500);">Đang tải dữ liệu kho hàng...</td>
                            </tr>
                            </tbody>
                        </table>
                    </div>

                    <!-- Pagination -->
                    <nav class="av2-pagination" id="pagination" style="display:flex; justify-content:flex-end; gap:6px; margin-top:8px;"></nav>
                </div>
            </section>
        </div>
    </main>
</div>

<!-- 540px Slide-Over Drawer: 2D Matrix Stock Adjustment -->
<aside class="av2-drawer-backdrop" id="matrixDrawerBackdrop">
    <div class="av2-drawer" id="matrixDrawer" style="max-width:620px; width:100%;">
        <div class="av2-drawer-header">
            <div style="display:flex; align-items:center; gap:12px;">
                <img class="av2-thumb-sq" id="drawerProductImg" src="" alt="Thumbnail" style="width:48px; height:48px;" />
                <div>
                    <h3 class="av2-drawer-title" id="drawerProductName">Ma trận Kho biến thể</h3>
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
