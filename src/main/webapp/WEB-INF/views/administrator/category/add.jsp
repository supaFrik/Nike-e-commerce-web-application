<%@ include file="/WEB-INF/views/common/variables.jsp" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Nike Direct — Thêm danh mục</title>
    <jsp:include page="/WEB-INF/views/administrator/layout/css.jsp" />
</head>
<body data-admin-v2 data-page="category-add" data-category-mode="add">
<div class="av2-shell">
    <jsp:include page="/WEB-INF/views/administrator/layout/sidebar.jsp">
        <jsp:param name="activeNav" value="categories" />
    </jsp:include>

    <main class="av2-main">
        <jsp:include page="/WEB-INF/views/administrator/layout/header.jsp">
            <jsp:param name="pageTitle" value="Thêm danh mục" />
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
                        <h1 class="av2-page-title">Thêm danh mục mới</h1>
                        <p class="av2-page-subtitle">Định nghĩa phân loại sản phẩm rõ ràng với tên duy nhất, đường dẫn tĩnh và ngữ cảnh hiển thị.</p>
                    </div>
                </div>

                <div class="av2-page-header-actions">
                    <a class="av2-btn av2-btn-outline" href="${env}/admin/category/list">Hủy</a>
                    <button class="av2-btn av2-btn-primary" id="saveCategoryButton" type="button">Lưu danh mục</button>
                </div>
            </div>

            <!-- Shadcn 2:1 Responsive Split Grid -->
            <section class="av2-split-2-1">
                <article class="av2-card">
                    <div class="av2-card-body">
                        <div class="av2-card-header">
                            <div>
                                <h2 class="av2-card-title">Thông tin chi tiết danh mục</h2>
                                <p class="av2-card-desc">Cấu trúc tinh gọn giúp vận hành viên phân loại dễ dàng. Tên danh mục sẽ được lưu trực tiếp vào cơ sở dữ liệu.</p>
                            </div>
                        </div>

                        <div id="categoryFormMessage" role="alert" aria-live="assertive" style="display:none; margin-bottom:14px; padding:10px 12px; border-radius:var(--av2-radius-control); background:var(--av2-status-danger-bg); border:1px solid var(--av2-status-danger-border); color:var(--av2-status-danger); font-size:0.8125rem; font-weight:500;"></div>

                        <div style="display:flex; flex-direction:column; gap:14px;">
                            <div style="display:grid; grid-template-columns:repeat(auto-fit, minmax(200px, 1fr)); gap:14px;">
                                <div class="av2-form-group">
                                    <label class="av2-label" for="catName">Tên danh mục <span style="color:var(--av2-status-danger);">*</span></label>
                                    <input class="av2-input" id="catName" type="text" placeholder="Ví dụ: Giày Chạy Bộ (Running)">
                                </div>
                                <div class="av2-form-group">
                                    <label class="av2-label" for="catSlug">Đường dẫn tĩnh (Slug)</label>
                                    <input class="av2-input" id="catSlug" type="text" placeholder="giay-chay-bo" style="font-family:var(--av2-font-mono);">
                                </div>
                            </div>

                            <div class="av2-form-group">
                                <label class="av2-label" for="catDesc">Mô tả danh mục</label>
                                <textarea class="av2-textarea" id="catDesc" rows="3" placeholder="Mô tả ngắn gọn mục đích sử dụng và dòng sản phẩm chủ đạo..."></textarea>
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
                                    <label class="av2-label" for="catBadge"> Sắc thái nhãn (Badge)</label>
                                    <input class="av2-input" id="catBadge" type="text" placeholder="Đen / Trung tính / Đỏ nhấn">
                                </div>
                            </div>
                        </div>
                    </div>
                </article>

                <aside class="av2-card">
                    <div class="av2-card-body">
                        <div class="av2-card-header">
                            <div>
                                <h2 class="av2-card-title">Nguyên tắc phân loại</h2>
                                <p class="av2-card-desc">Giữ cấu trúc catalog Nike Direct luôn sắc nét và dễ tìm kiếm.</p>
                            </div>
                        </div>

                        <div style="display:flex; flex-direction:column; gap:10px;">
                            <div style="padding:10px 12px; border-radius:var(--av2-radius-control); background:var(--av2-surface-bezel); border:1px solid var(--av2-hairline);">
                                <div style="font-size:0.8125rem; font-weight:600; color:var(--av2-ink-950);">Nhãn tên chính xác</div>
                                <p style="margin:3px 0 0; font-size:0.75rem; color:var(--av2-ink-500); line-height:1.45;">Tên danh mục cần phản ánh đúng nhu cầu tìm kiếm thực tế của khách hàng (Chạy bộ, Bóng rổ, Tập luyện).</p>
                            </div>
                            <div style="padding:10px 12px; border-radius:var(--av2-radius-control); background:var(--av2-surface-bezel); border:1px solid var(--av2-hairline);">
                                <div style="font-size:0.8125rem; font-weight:600; color:var(--av2-ink-950);">Tránh chồng chéo</div>
                                <p style="margin:3px 0 0; font-size:0.75rem; color:var(--av2-ink-500); line-height:1.45;">Mỗi sản phẩm thuộc một danh mục chính duy nhất để bộ lọc storefront luôn nhất quán.</p>
                            </div>
                            <div style="padding:10px 12px; border-radius:var(--av2-radius-control); background:var(--av2-surface-bezel); border:1px solid var(--av2-hairline);">
                                <div style="font-size:0.8125rem; font-weight:600; color:var(--av2-ink-950);">Lưu ý mô hình dữ liệu</div>
                                <p style="margin:3px 0 0; font-size:0.75rem; color:var(--av2-ink-500); line-height:1.45;">Hệ thống hiện lưu trữ trường Tên danh mục làm khóa phân loại chính; Slug, Mô tả và Trạng thái là trường xem trước vận hành.</p>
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
