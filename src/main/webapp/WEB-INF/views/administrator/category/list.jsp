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

<jsp:include page="/WEB-INF/views/administrator/layout/js.jsp" />
<script src="${env}/js/admin/pages/categories.js"></script>
</body>
</html>
