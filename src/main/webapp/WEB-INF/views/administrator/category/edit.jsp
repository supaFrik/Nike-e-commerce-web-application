<%@ include file="/WEB-INF/views/common/variables.jsp" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Nike Direct — Chỉnh sửa danh mục</title>
    <jsp:include page="/WEB-INF/views/administrator/layout/css.jsp" />
</head>
<body data-admin-v2 data-page="category-edit" data-category-mode="edit" data-category-id="${not empty categoryId ? categoryId : param.id}">
<div class="av2-shell">
    <jsp:include page="/WEB-INF/views/administrator/layout/sidebar.jsp">
        <jsp:param name="activeNav" value="categories" />
    </jsp:include>

    <main class="av2-main">
        <jsp:include page="/WEB-INF/views/administrator/layout/header.jsp">
            <jsp:param name="pageTitle" value="Chỉnh sửa danh mục" />
        </jsp:include>

        <div class="av2-content-wrap">
            <!-- Standardized Shadcn Page Header -->
            <div class="av2-page-header">
                <div class="av2-page-header-left" style="align-items:flex-start;">
                    <a class="av2-btn av2-btn-outline av2-btn-sm" href="${env}/admin/category/list" title="Quay lại danh sách danh mục" aria-label="Quay lại danh sách danh mục">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <path d="m15 18-6-6 6-6"/>
                        </svg>
                        <span>Danh mục</span>
                    </a>
                    <div style="min-width:0;">
                        <div style="display:flex; align-items:center; flex-wrap:wrap; gap:8px;">
                            <h1 class="av2-page-title">Chỉnh sửa danh mục</h1>
                            <span class="av2-badge av2-badge-success">Đang hoạt động</span>
                        </div>
                        <p class="av2-page-subtitle">Tinh chỉnh thông tin danh mục đang vận hành mà không làm gián đoạn bộ lọc gian hàng.</p>
                    </div>
                </div>

                <div class="av2-page-header-actions">
                    <a class="av2-btn av2-btn-outline" href="${env}/admin/category/list">Quay lại</a>
                    <button class="av2-btn av2-btn-primary" id="saveCategoryButton" type="button">Cập nhật danh mục</button>
                </div>
            </div>

            <!-- Shadcn 2:1 Responsive Split Grid -->
            <section class="av2-split-2-1">
                <article class="av2-card">
                    <div class="av2-card-body">
                        <div class="av2-card-header" style="align-items:center;">
                            <div>
                                <h2 class="av2-card-title">Trạng thái danh mục hiện tại</h2>
                                <p class="av2-card-desc">Bề mặt chỉnh sửa dành cho nút phân loại sản phẩm trực tuyến.</p>
                            </div>
                            <span class="av2-badge av2-badge-success">Active</span>
                        </div>

                        <div id="categoryFormMessage" role="alert" aria-live="assertive" style="display:none; margin-bottom:14px; padding:10px 12px; border-radius:var(--av2-radius-control); background:var(--av2-status-danger-bg); border:1px solid var(--av2-status-danger-border); color:var(--av2-status-danger); font-size:0.8125rem; font-weight:500;"></div>

                        <div style="display:flex; flex-direction:column; gap:14px;">
                            <div style="display:grid; grid-template-columns:repeat(auto-fit, minmax(200px, 1fr)); gap:14px;">
                                <div class="av2-form-group">
                                    <label class="av2-label" for="catName">Tên danh mục <span style="color:var(--av2-status-danger);">*</span></label>
                                    <input class="av2-input" id="catName" type="text" value="Running">
                                </div>
                                <div class="av2-form-group">
                                    <label class="av2-label" for="catSlug">Đường dẫn tĩnh (Slug)</label>
                                    <input class="av2-input" id="catSlug" type="text" value="running" style="font-family:var(--av2-font-mono);">
                                </div>
                            </div>

                            <div class="av2-form-group">
                                <label class="av2-label" for="catDesc">Mô tả danh mục</label>
                                <textarea class="av2-textarea" id="catDesc" rows="3">Dòng giày tuyển chọn cho huấn luyện đường dài và hiệu năng vận động hằng ngày.</textarea>
                            </div>

                            <div style="display:grid; grid-template-columns:repeat(auto-fit, minmax(200px, 1fr)); gap:14px;">
                                <div class="av2-form-group">
                                    <label class="av2-label" for="catStatus">Trạng thái hiển thị</label>
                                    <select class="av2-select" id="catStatus">
                                        <option value="ACTIVE" selected>Đang hoạt động (ACTIVE)</option>
                                        <option value="INACTIVE">Tạm ẩn (INACTIVE)</option>
                                        <option value="DRAFT">Bản nháp (DRAFT)</option>
                                    </select>
                                </div>
                                <div class="av2-form-group">
                                    <label class="av2-label" for="catBadge">Sắc thái nhãn (Badge)</label>
                                    <input class="av2-input" id="catBadge" type="text" value="Đen / Trung tính">
                                </div>
                            </div>
                        </div>
                    </div>
                </article>

                <aside class="av2-card">
                    <div class="av2-card-body">
                        <div class="av2-card-header">
                            <div>
                                <h2 class="av2-card-title">Phạm vi ảnh hưởng</h2>
                                <p class="av2-card-desc">Các khu vực storefront và vận hành chịu tác động khi cập nhật danh mục này.</p>
                            </div>
                        </div>

                        <div id="categoryImpact" style="display:flex; flex-direction:column; gap:10px;">
                            <div style="padding:10px 12px; border-radius:var(--av2-radius-control); background:var(--av2-surface-bezel); border:1px solid var(--av2-hairline);">
                                <div style="font-size:0.8125rem; font-weight:600; color:var(--av2-ink-950);">Bộ lọc danh mục Storefront</div>
                                <p style="margin:3px 0 0; font-size:0.75rem; color:var(--av2-ink-500); line-height:1.45;">Tên mới được đồng bộ tức thì lên thanh điều hướng và bộ lọc tìm kiếm của khách hàng.</p>
                            </div>
                            <div style="padding:10px 12px; border-radius:var(--av2-radius-control); background:var(--av2-surface-bezel); border:1px solid var(--av2-hairline);">
                                <div style="font-size:0.8125rem; font-weight:600; color:var(--av2-ink-950);">Liên kết sản phẩm hiện hữu</div>
                                <p style="margin:3px 0 0; font-size:0.75rem; color:var(--av2-ink-500); line-height:1.45;">Toàn bộ mẫu giày đang gắn với danh mục này vẫn giữ nguyên ID liên kết mà không cần gán lại.</p>
                            </div>
                        </div>
                    </div>
                </aside>
            </section>
        </div>
    </main>
</div>

<jsp:include page="/WEB-INF/views/administrator/layout/js.jsp" />
<script src="${env}/js/admin/pages/categories.js"></script>
</body>
</html>
