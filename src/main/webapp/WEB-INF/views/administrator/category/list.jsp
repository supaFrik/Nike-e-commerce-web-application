<%@ include file="/WEB-INF/views/common/variables.jsp" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Nike Taxonomy — Quản lý Danh mục</title>
    <jsp:include page="/WEB-INF/views/administrator/layout/css.jsp" />
</head>
<body data-admin-v2 data-page="category-list">
<div class="av2-shell">
    <jsp:include page="/WEB-INF/views/administrator/layout/sidebar.jsp">
        <jsp:param name="activeNav" value="categories" />
    </jsp:include>

    <main class="av2-main">
        <!-- Top Global Header (Shadcn style) -->
        <jsp:include page="/WEB-INF/views/administrator/layout/header.jsp" />

        <header class="av2-topbar">
            <div class="av2-topbar-inner">
                <div>
                    <h1 class="av2-page-title">Quản lý Danh mục</h1>
                    <p class="av2-page-subtitle">Cấu trúc phân loại sản phẩm trong catalog Nike Direct.</p>
                </div>
                <div style="display:flex; gap:10px;">
                    <a class="av2-btn av2-btn-outline" href="${env}/admin/product/list">Kho sản phẩm</a>
                    <button class="av2-btn av2-btn-primary" id="openAddCategoryBtn" type="button">
                        <span>+ Thêm danh mục</span>
                    </button>
                </div>
            </div>
        </header>

        <div class="av2-content-wrap">
            <section class="av2-bezel">
                <div class="av2-bezel-core" style="display:flex; flex-direction:column; gap:16px;">
                    <div style="display:flex; align-items:center; justify-content:space-between; flex-wrap:wrap; gap:12px;">
                        <div>
                            <h3 style="margin:0; font-family:var(--av2-font-heading); font-size:1.1rem; font-weight:700;">Danh sách phân loại sản phẩm</h3>
                        </div>
                        <span class="av2-badge av2-badge-neutral" id="categoryCountBadge">0 danh mục</span>
                    </div>

                    <div class="av2-toolbar">
                        <input class="av2-input" id="categorySearch" type="search" placeholder="Tìm kiếm theo tên danh mục..." style="min-width:320px;">
                    </div>

                    <div class="av2-table-wrap" style="box-shadow:none; border:none; padding:0;">
                        <table class="av2-table">
                            <thead>
                            <tr>
                                <th style="width:60px;">ID</th>
                                <th>TÊN DANH MỤC</th>
                                <th style="text-align:center;">SỐ SẢN PHẨM LIÊN KẾT</th>
                                <th style="text-align:right;">THAO TÁC</th>
                            </tr>
                            </thead>
                            <tbody id="categoryRows">
                            <tr>
                                <td colspan="4" style="text-align:center; padding:32px 0; color:var(--av2-ink-500);">Đang tải dữ liệu danh mục...</td>
                            </tr>
                            </tbody>
                        </table>
                    </div>
                </div>
            </section>
        </div>
    </main>
</div>

<!-- Category Edit/Add Dialog (Shadcn UI Standard Centered Modal) -->
<div class="av2-modal-backdrop" id="categoryDrawerBackdrop" role="dialog" aria-modal="true" aria-labelledby="catDrawerTitle">
    <div class="av2-modal" id="categoryDrawer" style="max-width: 440px;">
        <div class="av2-modal-core">
            <div class="av2-modal-header" style="display:flex; align-items:flex-start; justify-content:space-between; padding:20px 24px 14px; border-bottom:1px solid var(--av2-hairline);">
                <div>
                    <h3 class="av2-modal-title" id="catDrawerTitle" style="font-size:1.15rem; font-weight:700;">Thêm danh mục mới</h3>
                    <p style="font-size:0.8rem; color:var(--av2-ink-500); margin:4px 0 0;">Nhập tên danh mục để phân loại sản phẩm.</p>
                </div>
                <button class="av2-drawer-close" id="catDrawerCloseBtn" type="button" aria-label="Đóng" style="margin-top:-2px;">&times;</button>
            </div>
            <div class="av2-modal-body" style="padding:20px 24px;">
                <input type="hidden" id="editCategoryId" value="" />
                <div style="display:flex; flex-direction:column; gap:8px;">
                    <label for="catNameInput" style="font-size:0.75rem; font-weight:700; text-transform:uppercase; letter-spacing:0.04em; color:var(--av2-ink-700);">Tên danh mục *</label>
                    <input class="av2-input" id="catNameInput" type="text" placeholder="Ví dụ: Giày Chạy Bộ, Giày Bóng Rổ..." />
                    <span style="font-size:0.75rem; color:var(--av2-ink-400);">Tên danh mục là duy nhất trong catalog.</span>
                </div>
            </div>
            <div class="av2-modal-footer" style="padding:14px 24px 18px; display:flex; justify-content:flex-end; gap:10px; border-top:1px solid var(--av2-hairline); background:var(--av2-canvas);">
                <button class="av2-btn av2-btn-outline" id="catDrawerCancelBtn" type="button">Hủy</button>
                <button class="av2-btn av2-btn-primary" id="catDrawerSaveBtn" type="button">
                    <span>Lưu danh mục</span>
                </button>
            </div>
        </div>
    </div>
</div>

<!-- Category Product Inspector Sheet (Shadcn Sheet Right max-w-2xl) -->
<div class="av2-drawer-backdrop" id="categoryProductsBackdrop" role="dialog" aria-modal="true" aria-labelledby="catProductsTitle">
    <aside class="av2-drawer" id="categoryProductsDrawer" style="max-width: 680px; width: 100%;">
        <div class="av2-drawer-header" style="display:flex; align-items:flex-start; justify-content:space-between; padding:20px 24px; border-bottom:1px solid var(--av2-hairline);">
            <div>
                <div style="display:flex; align-items:center; gap:8px;">
                    <h3 class="av2-drawer-title" id="catProductsTitle" style="font-size:1.15rem; font-weight:700; margin:0;">Sản phẩm trong danh mục</h3>
                    <span class="av2-badge av2-badge-info" id="catProductsCountBadge">0 sản phẩm</span>
                </div>
                <p style="font-size:0.8rem; color:var(--av2-ink-500); margin:4px 0 0;" id="catProductsSubtitle">Quản lý và điều phối các sản phẩm thuộc danh mục này.</p>
            </div>
            <button class="av2-drawer-close" id="catProductsCloseBtn" type="button" aria-label="Đóng">&times;</button>
        </div>

        <!-- Action Toolbar -->
        <div style="padding:14px 24px; background:var(--av2-surface-subtle); border-bottom:1px solid var(--av2-hairline); display:flex; align-items:center; justify-content:space-between; gap:12px; flex-wrap:wrap;">
            <div style="display:flex; align-items:center; gap:8px; flex:1; min-width:220px;">
                <input class="av2-input" id="catProductSearch" type="search" placeholder="Tìm sản phẩm theo tên hoặc SKU..." style="font-size:0.8rem; padding:6px 12px; width:100%;">
            </div>
            <div style="display:flex; align-items:center; gap:8px;">
                <button class="av2-btn av2-btn-primary" id="openAssignModalBtn" type="button" style="font-size:0.8rem; padding:6px 12px;">
                    <span>+ Gán sản phẩm</span>
                </button>
                <a class="av2-btn av2-btn-outline" id="openInCatalogLink" href="${env}/admin/product/list" target="_blank" style="font-size:0.8rem; padding:6px 12px;">
                    <span>Mở trong Kho ↗</span>
                </a>
            </div>
        </div>

        <!-- Product Table Area -->
        <div class="av2-drawer-body" style="padding:0; overflow-y:auto; flex:1;">
            <table class="av2-table" style="font-size:0.82rem;">
                <thead>
                <tr>
                    <th style="width:50px;">Ảnh</th>
                    <th>Sản phẩm / SKU</th>
                    <th style="text-align:right;">Giá bán</th>
                    <th style="text-align:center;">Tồn kho</th>
                    <th style="text-align:right; width:120px;">Thao tác</th>
                </tr>
                </thead>
                <tbody id="catProductRows">
                <tr>
                    <td colspan="5" style="text-align:center; padding:32px 0; color:var(--av2-ink-500);">Đang tải sản phẩm...</td>
                </tr>
                </tbody>
            </table>
        </div>

        <div class="av2-drawer-footer" style="padding:12px 24px; border-top:1px solid var(--av2-hairline); display:flex; justify-content:space-between; align-items:center; background:var(--av2-canvas);">
            <span style="font-size:0.75rem; color:var(--av2-ink-500);">Ràng buộc: Sản phẩm luôn phải thuộc 1 danh mục.</span>
            <button class="av2-btn av2-btn-outline" id="catProductsDoneBtn" type="button" style="font-size:0.8rem;">Đóng</button>
        </div>
    </aside>
</div>

<!-- Reassign Product Modal (Centered Modal) -->
<div class="av2-modal-backdrop" id="reassignModalBackdrop" role="dialog" aria-modal="true" aria-labelledby="reassignModalTitle">
    <div class="av2-modal" style="max-width: 440px;">
        <div class="av2-modal-core">
            <div class="av2-modal-header" style="display:flex; align-items:flex-start; justify-content:space-between; padding:20px 24px 14px; border-bottom:1px solid var(--av2-hairline);">
                <div>
                    <h3 class="av2-modal-title" id="reassignModalTitle" style="font-size:1.15rem; font-weight:700;">Chuyển danh mục sản phẩm</h3>
                    <p style="font-size:0.8rem; color:var(--av2-ink-500); margin:4px 0 0;" id="reassignModalSubtitle">Chọn danh mục đích mới cho sản phẩm.</p>
                </div>
                <button class="av2-drawer-close" id="reassignModalCloseBtn" type="button" aria-label="Đóng">&times;</button>
            </div>
            <div class="av2-modal-body" style="padding:20px 24px;">
                <input type="hidden" id="reassignProductId" value="" />
                <div style="display:flex; flex-direction:column; gap:12px;">
                    <div>
                        <div style="font-size:0.75rem; font-weight:700; text-transform:uppercase; color:var(--av2-ink-500); margin-bottom:4px;">Sản phẩm chọn</div>
                        <div id="reassignProductName" style="font-weight:700; font-size:0.95rem; color:var(--av2-ink-950);"></div>
                    </div>
                    <div style="display:flex; flex-direction:column; gap:6px;">
                        <label for="reassignTargetSelect" style="font-size:0.75rem; font-weight:700; text-transform:uppercase; color:var(--av2-ink-700);">Danh mục chuyển đến *</label>
                        <select class="av2-input" id="reassignTargetSelect" style="font-size:0.85rem;">
                            <!-- Populated dynamically -->
                        </select>
                        <span style="font-size:0.75rem; color:var(--av2-ink-400);">Sản phẩm sẽ được chuyển tức thời sang danh mục này.</span>
                    </div>
                </div>
            </div>
            <div class="av2-modal-footer" style="padding:14px 24px 18px; display:flex; justify-content:flex-end; gap:10px; border-top:1px solid var(--av2-hairline); background:var(--av2-canvas);">
                <button class="av2-btn av2-btn-outline" id="reassignCancelBtn" type="button">Hủy</button>
                <button class="av2-btn av2-btn-primary" id="reassignConfirmBtn" type="button">
                    <span>Xác nhận chuyển</span>
                </button>
            </div>
        </div>
    </div>
</div>

<!-- Assign Products Modal (Centered Modal max-w-lg) -->
<div class="av2-modal-backdrop" id="assignModalBackdrop" role="dialog" aria-modal="true" aria-labelledby="assignModalTitle">
    <div class="av2-modal" style="max-width: 560px;">
        <div class="av2-modal-core">
            <div class="av2-modal-header" style="display:flex; align-items:flex-start; justify-content:space-between; padding:20px 24px 14px; border-bottom:1px solid var(--av2-hairline);">
                <div>
                    <h3 class="av2-modal-title" id="assignModalTitle" style="font-size:1.15rem; font-weight:700;">Gán sản phẩm vào danh mục</h3>
                    <p style="font-size:0.8rem; color:var(--av2-ink-500); margin:4px 0 0;" id="assignModalSubtitle">Chọn các sản phẩm từ danh mục khác để gán sang.</p>
                </div>
                <button class="av2-drawer-close" id="assignModalCloseBtn" type="button" aria-label="Đóng">&times;</button>
            </div>
            <div class="av2-modal-body" style="padding:16px 24px;">
                <input class="av2-input" id="assignSearchInput" type="search" placeholder="Tìm sản phẩm cần gán theo tên hoặc SKU..." style="margin-bottom:12px; font-size:0.82rem; width:100%;">
                <div style="max-height:280px; overflow-y:auto; border:1px solid var(--av2-hairline); border-radius:var(--av2-radius-md); padding:4px;" id="assignProductList">
                    <!-- Populated dynamically with selectable items -->
                </div>
                <div style="display:flex; justify-content:space-between; align-items:center; margin-top:12px; font-size:0.75rem; color:var(--av2-ink-500);">
                    <span id="assignSelectedCount">Đã chọn: 0 sản phẩm</span>
                    <button type="button" id="assignSelectAllBtn" style="background:none; border:none; color:var(--av2-ink-950); font-weight:600; cursor:pointer;">Chọn tất cả</button>
                </div>
            </div>
            <div class="av2-modal-footer" style="padding:14px 24px 18px; display:flex; justify-content:flex-end; gap:10px; border-top:1px solid var(--av2-hairline); background:var(--av2-canvas);">
                <button class="av2-btn av2-btn-outline" id="assignCancelBtn" type="button">Hủy</button>
                <button class="av2-btn av2-btn-primary" id="assignConfirmBtn" type="button">
                    <span>Gán vào danh mục</span>
                </button>
            </div>
        </div>
    </div>
</div>

<jsp:include page="/WEB-INF/views/administrator/layout/js.jsp" />
<script src="${env}/js/admin/pages/categories.js"></script>
</body>
</html>
