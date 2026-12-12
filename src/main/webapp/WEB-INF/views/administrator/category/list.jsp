<%@ include file="/WEB-INF/views/common/variables.jsp" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Nike Direct — Quản lý Danh mục</title>
    <jsp:include page="/WEB-INF/views/administrator/layout/css.jsp" />
</head>
<body data-admin-v2 data-page="category-list">
<div class="av2-shell">
    <jsp:include page="/WEB-INF/views/administrator/layout/sidebar.jsp">
        <jsp:param name="activeNav" value="categories" />
    </jsp:include>

    <main class="av2-main">
        <jsp:include page="/WEB-INF/views/administrator/layout/header.jsp">
            <jsp:param name="pageTitle" value="Danh mục" />
        </jsp:include>

        <div class="av2-content-wrap">
            <div class="av2-page-header">
                <div>
                    <h1 class="av2-page-title">Danh mục</h1>
                </div>
                <div class="av2-page-header-actions">
                    <a class="av2-btn av2-btn-outline" href="${env}/admin/product/list">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <path d="m7.5 4.27 9 5.15"/><path d="M21 8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16Z"/><path d="m3.3 7 8.7 5 8.7-5"/><path d="M12 22V12"/>
                        </svg>
                        <span>Kho sản phẩm</span>
                    </a>
                    <button class="av2-btn av2-btn-primary" id="openAddCategoryBtn" type="button">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <path d="M5 12h14"/><path d="M12 5v14"/>
                        </svg>
                        <span>Thêm danh mục</span>
                    </button>
                </div>
            </div>

            <!-- Categories Table Card -->
            <section class="av2-card">
                <div class="av2-card-body" style="display:flex; flex-direction:column; gap:16px;">
                    <div class="av2-card-header" style="margin-bottom:0;">
                        <h2 class="av2-card-title">Danh sách danh mục</h2>
                        <span style="font-family:var(--av2-font-mono); font-size:0.75rem; color:var(--av2-ink-500);" id="categoryCountBadge"><span class="av2-skeleton av2-sk-sub" style="width:84px;" aria-hidden="true"></span></span>
                    </div>

                    <div class="av2-toolbar">
                        <input class="av2-input" id="categorySearch" type="search" placeholder="Tìm theo tên danh mục" style="width:100%; max-width:280px;">
                    </div>

                    <div class="av2-table-wrap">
                        <table class="av2-table">
                            <thead>
                            <tr>
                                <th style="width:64px;">Mã</th>
                                <th>Tên danh mục</th>
                                <th style="text-align:right;">Sản phẩm</th>
                                <th style="text-align:right;">Thao tác</th>
                            </tr>
                            </thead>
                            <tbody id="categoryRows">
                            <tr aria-hidden="true"><td><span class="av2-skeleton av2-sk-line-sm" style="width:32px;"></span></td><td><span class="av2-skeleton av2-sk-line" style="width:128px;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-line-sm" style="width:84px; margin-left:auto;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-btn" style="width:88px; margin-left:auto;"></span></td></tr>
                            <tr aria-hidden="true"><td><span class="av2-skeleton av2-sk-line-sm" style="width:32px;"></span></td><td><span class="av2-skeleton av2-sk-line" style="width:96px;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-line-sm" style="width:84px; margin-left:auto;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-btn" style="width:88px; margin-left:auto;"></span></td></tr>
                            <tr aria-hidden="true"><td><span class="av2-skeleton av2-sk-line-sm" style="width:32px;"></span></td><td><span class="av2-skeleton av2-sk-line" style="width:112px;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-line-sm" style="width:84px; margin-left:auto;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-btn" style="width:88px; margin-left:auto;"></span></td></tr>
                            <tr aria-hidden="true"><td><span class="av2-skeleton av2-sk-line-sm" style="width:32px;"></span></td><td><span class="av2-skeleton av2-sk-line" style="width:104px;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-line-sm" style="width:84px; margin-left:auto;"></span></td><td style="text-align:right;"><span class="av2-skeleton av2-sk-btn" style="width:88px; margin-left:auto;"></span></td></tr>
                            </tbody>
                        </table>
                    </div>
                </div>
            </section>
        </div>
    </main>
</div>

<!-- Category Edit/Add Dialog (Shadcn Centered Modal — Dark-mode safe) -->
<div class="av2-modal-backdrop" id="categoryDrawerBackdrop" role="dialog" aria-modal="true" aria-labelledby="catDrawerTitle">
    <div class="av2-modal" id="categoryDrawer" style="max-width: 440px;">
        <div class="av2-modal-core">
            <div class="av2-modal-header" style="display:flex; flex-direction:row; align-items:flex-start; justify-content:space-between; gap:12px; padding:18px 20px 14px; border-bottom:1px solid var(--av2-hairline);">
                <div>
                    <h3 class="av2-modal-title" id="catDrawerTitle">Thêm danh mục mới</h3>
                    <p style="font-size:0.78rem; color:var(--av2-ink-500); margin:3px 0 0;">Nhập tên danh mục để phân loại sản phẩm.</p>
                </div>
                <button class="av2-drawer-close" id="catDrawerCloseBtn" type="button" aria-label="Đóng">&times;</button>
            </div>
            <div class="av2-modal-body" style="padding:18px 20px;">
                <input type="hidden" id="editCategoryId" value="" />
                <div class="av2-form-group">
                    <label class="av2-label" for="catNameInput">Tên danh mục <span style="color:var(--av2-status-danger);">*</span></label>
                    <input class="av2-input" id="catNameInput" type="text" placeholder="Ví dụ: Giày Chạy Bộ, Giày Bóng Rổ..." />
                    <span style="font-size:0.75rem; color:var(--av2-ink-500);">Tên danh mục là duy nhất trong catalog.</span>
                </div>
            </div>
            <div class="av2-modal-footer" style="padding:12px 20px; display:flex; justify-content:flex-end; gap:8px; border-top:1px solid var(--av2-hairline); background:var(--av2-surface-bezel);">
                <button class="av2-btn av2-btn-outline" id="catDrawerCancelBtn" type="button">Hủy</button>
                <button class="av2-btn av2-btn-primary" id="catDrawerSaveBtn" type="button">
                    <span>Lưu danh mục</span>
                </button>
            </div>
        </div>
    </div>
</div>

<!-- Category Product Inspector Sheet (Shadcn Right Sheet — Dark-mode safe) -->
<div class="av2-drawer-backdrop" id="categoryProductsBackdrop" role="dialog" aria-modal="true" aria-labelledby="catProductsTitle">
    <aside class="av2-drawer" id="categoryProductsDrawer" style="max-width: 680px; width: 100%;">
        <div class="av2-drawer-header">
            <div style="min-width:0;">
                <div style="display:flex; align-items:center; flex-wrap:wrap; gap:8px;">
                    <h3 class="av2-drawer-title" id="catProductsTitle">Sản phẩm trong danh mục</h3>
                    <span class="av2-badge av2-badge-info" id="catProductsCountBadge">0 sản phẩm</span>
                </div>
                <p class="av2-drawer-sub" id="catProductsSubtitle">Quản lý và điều phối các sản phẩm thuộc danh mục này.</p>
            </div>
            <button class="av2-drawer-close" id="catProductsCloseBtn" type="button" aria-label="Đóng">&times;</button>
        </div>

        <!-- Action Toolbar -->
        <div style="padding:12px 20px; background:var(--av2-surface-subtle); border-bottom:1px solid var(--av2-hairline); display:flex; align-items:center; justify-content:space-between; gap:10px; flex-wrap:wrap;">
            <div style="display:flex; align-items:center; gap:8px; flex:1 1 200px; min-width:0;">
                <input class="av2-input" id="catProductSearch" type="search" placeholder="Tìm sản phẩm theo tên hoặc SKU..." style="width:100%;">
            </div>
            <div style="display:flex; align-items:center; flex-wrap:wrap; gap:8px;">
                <button class="av2-btn av2-btn-primary" id="openAssignModalBtn" type="button">
                    <span>+ Gán sản phẩm</span>
                </button>
                <a class="av2-btn av2-btn-outline" id="openInCatalogLink" href="${env}/admin/product/list" target="_blank" rel="noopener">
                    <span>Mở trong Kho</span>
                    <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M7 17 17 7"/><path d="M7 7h10v10"/></svg>
                </a>
            </div>
        </div>

        <!-- Product Table Area -->
        <div class="av2-drawer-body" style="padding:0; overflow-y:auto; flex:1;">
            <table class="av2-table">
                <thead>
                <tr>
                    <th style="width:52px;">Ảnh</th>
                    <th>Sản phẩm / SKU</th>
                    <th style="text-align:right;">Giá bán</th>
                    <th style="text-align:center;">Tồn kho</th>
                    <th style="text-align:right; width:130px;">Thao tác</th>
                </tr>
                </thead>
                <tbody id="catProductRows">
                <tr>
                    <td colspan="5" style="text-align:center; padding:32px 0; color:var(--av2-ink-500);">Đang tải sản phẩm...</td>
                </tr>
                </tbody>
            </table>
        </div>

        <div class="av2-drawer-footer" style="justify-content:space-between; flex-wrap:wrap;">
            <span style="font-size:0.75rem; color:var(--av2-ink-500);">Ràng buộc: Sản phẩm luôn phải thuộc 1 danh mục.</span>
            <button class="av2-btn av2-btn-outline" id="catProductsDoneBtn" type="button">Đóng</button>
        </div>
    </aside>
</div>

<!-- Reassign Product Modal (Centered Modal — Dark-mode safe) -->
<div class="av2-modal-backdrop" id="reassignModalBackdrop" role="dialog" aria-modal="true" aria-labelledby="reassignModalTitle">
    <div class="av2-modal" style="max-width: 440px;">
        <div class="av2-modal-core">
            <div class="av2-modal-header" style="display:flex; flex-direction:row; align-items:flex-start; justify-content:space-between; gap:12px; padding:18px 20px 14px; border-bottom:1px solid var(--av2-hairline);">
                <div>
                    <h3 class="av2-modal-title" id="reassignModalTitle">Chuyển danh mục sản phẩm</h3>
                    <p style="font-size:0.78rem; color:var(--av2-ink-500); margin:3px 0 0;" id="reassignModalSubtitle">Chọn danh mục đích mới cho sản phẩm.</p>
                </div>
                <button class="av2-drawer-close" id="reassignModalCloseBtn" type="button" aria-label="Đóng">&times;</button>
            </div>
            <div class="av2-modal-body" style="padding:18px 20px;">
                <input type="hidden" id="reassignProductId" value="" />
                <div style="display:flex; flex-direction:column; gap:12px;">
                    <div>
                        <div style="font-size:0.72rem; font-weight:600; color:var(--av2-ink-500); margin-bottom:3px;">Sản phẩm đã chọn</div>
                        <div id="reassignProductName" style="font-weight:600; font-size:0.9rem; color:var(--av2-ink-950);"></div>
                    </div>
                    <div class="av2-form-group">
                        <label class="av2-label" for="reassignTargetSelect">Danh mục chuyển đến <span style="color:var(--av2-status-danger);">*</span></label>
                        <select class="av2-select" id="reassignTargetSelect">
                            <!-- Populated dynamically -->
                        </select>
                        <span style="font-size:0.75rem; color:var(--av2-ink-500);">Sản phẩm sẽ được chuyển tức thời sang danh mục này.</span>
                    </div>
                </div>
            </div>
            <div class="av2-modal-footer" style="padding:12px 20px; display:flex; justify-content:flex-end; gap:8px; border-top:1px solid var(--av2-hairline); background:var(--av2-surface-bezel);">
                <button class="av2-btn av2-btn-outline" id="reassignCancelBtn" type="button">Hủy</button>
                <button class="av2-btn av2-btn-primary" id="reassignConfirmBtn" type="button">
                    <span>Xác nhận chuyển</span>
                </button>
            </div>
        </div>
    </div>
</div>

<!-- Assign Products Modal (Centered Modal — Dark-mode safe) -->
<div class="av2-modal-backdrop" id="assignModalBackdrop" role="dialog" aria-modal="true" aria-labelledby="assignModalTitle">
    <div class="av2-modal" style="max-width: 560px;">
        <div class="av2-modal-core">
            <div class="av2-modal-header" style="display:flex; flex-direction:row; align-items:flex-start; justify-content:space-between; gap:12px; padding:18px 20px 14px; border-bottom:1px solid var(--av2-hairline);">
                <div>
                    <h3 class="av2-modal-title" id="assignModalTitle">Gán sản phẩm vào danh mục</h3>
                    <p style="font-size:0.78rem; color:var(--av2-ink-500); margin:3px 0 0;" id="assignModalSubtitle">Chọn các sản phẩm từ danh mục khác để gán sang.</p>
                </div>
                <button class="av2-drawer-close" id="assignModalCloseBtn" type="button" aria-label="Đóng">&times;</button>
            </div>
            <div class="av2-modal-body" style="padding:16px 20px;">
                <input class="av2-input" id="assignSearchInput" type="search" placeholder="Tìm sản phẩm cần gán theo tên hoặc SKU..." style="margin-bottom:12px; width:100%;">
                <div style="max-height:280px; overflow-y:auto; border:1px solid var(--av2-hairline); border-radius:var(--av2-radius-control); padding:4px; background:var(--av2-surface-bezel);" id="assignProductList">
                    <!-- Populated dynamically with selectable items -->
                </div>
                <div style="display:flex; justify-content:space-between; align-items:center; margin-top:10px; font-size:0.75rem; color:var(--av2-ink-500);">
                    <span id="assignSelectedCount">Đã chọn: 0 sản phẩm</span>
                    <button type="button" id="assignSelectAllBtn" style="background:none; border:none; color:var(--av2-ink-950); font-weight:600; cursor:pointer; padding:2px 4px;">Chọn tất cả</button>
                </div>
            </div>
            <div class="av2-modal-footer" style="padding:12px 20px; display:flex; justify-content:flex-end; gap:8px; border-top:1px solid var(--av2-hairline); background:var(--av2-surface-bezel);">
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
