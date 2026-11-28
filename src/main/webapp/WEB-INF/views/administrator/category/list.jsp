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
                    <div class="av2-eyebrow">
                        <span class="av2-eyebrow-dot"></span>
                        <span>CATALOG / TAXONOMY STRUCTURE</span>
                    </div>
                    <h1 class="av2-page-title">Quản lý Danh mục Sản phẩm</h1>
                    <p class="av2-page-subtitle">Phân bổ hệ thống phân loại giày dép và sản phẩm trong danh mục Nike Direct.</p>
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
                <div class="av2-bezel-core" style="display:flex; flex-direction:column; gap:20px;">
                    <div style="display:flex; align-items:center; justify-content:space-between; flex-wrap:wrap; gap:12px;">
                        <div>
                            <h3 style="margin:0; font-family:var(--av2-font-heading); font-size:1.15rem; font-weight:700;">Danh sách phân loại sản phẩm</h3>
                            <p style="margin:4px 0 0; font-size:0.82rem; color:var(--av2-ink-500);">Quản lý tên danh mục, theo dõi số lượng mẫu giày đang phân bổ và cập nhật tức thì.</p>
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

<!-- Category Edit/Add Modal / Drawer -->
<aside class="av2-drawer-backdrop" id="categoryDrawerBackdrop">
    <div class="av2-drawer" id="categoryDrawer" style="max-width:440px;">
        <div class="av2-drawer-header">
            <div>
                <h3 class="av2-drawer-title" id="catDrawerTitle">Thêm danh mục mới</h3>
                <div class="av2-drawer-sub">Cấu trúc phân loại danh mục sản phẩm</div>
            </div>
            <button class="av2-drawer-close" id="catDrawerCloseBtn" type="button">&times;</button>
        </div>
        <div class="av2-drawer-body">
            <input type="hidden" id="editCategoryId" value="" />
            <div style="display:flex; flex-direction:column; gap:8px;">
                <label style="font-size:0.8rem; font-weight:600; text-transform:uppercase; letter-spacing:0.05em; color:var(--av2-ink-700);">Tên danh mục *</label>
                <input class="av2-input" id="catNameInput" type="text" placeholder="Ví dụ: Giày Chạy Bộ, Giày Bóng Rổ..." />
                <span style="font-size:0.75rem; color:var(--av2-ink-500);">Tên danh mục là duy nhất trong hệ thống catalog.</span>
            </div>
        </div>
        <div class="av2-drawer-footer">
            <button class="av2-btn av2-btn-outline" id="catDrawerCancelBtn" type="button">Hủy</button>
            <button class="av2-btn av2-btn-primary" id="catDrawerSaveBtn" type="button">
                <span>Lưu danh mục</span>
            </button>
        </div>
    </div>
</aside>

<jsp:include page="/WEB-INF/views/administrator/layout/js.jsp" />
<script src="${env}/js/admin/pages/categories.js"></script>
</body>
</html>
