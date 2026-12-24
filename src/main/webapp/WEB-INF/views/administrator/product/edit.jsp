<%@ include file="/WEB-INF/views/common/variables.jsp" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Nike Direct — Chỉnh sửa sản phẩm #${productId}</title>
    <jsp:include page="/WEB-INF/views/administrator/layout/css.jsp" />
</head>
<body data-admin-v2 data-page="product-edit" data-form-type="edit" data-product-id="${productId}">
<div class="av2-shell">
    <jsp:include page="/WEB-INF/views/administrator/layout/sidebar.jsp">
        <jsp:param name="activeNav" value="products" />
    </jsp:include>

    <main class="av2-main">
        <jsp:include page="/WEB-INF/views/administrator/layout/header.jsp">
            <jsp:param name="pageTitle" value="Chỉnh sửa sản phẩm #${productId}" />
        </jsp:include>

        <div class="av2-content-wrap">
            <!-- Standardized Shadcn Page Header -->
            <div class="av2-page-header">
                <div class="av2-page-header-left" style="align-items:flex-start;">
                    <a class="av2-btn av2-btn-outline av2-btn-sm" href="${env}/admin/product/list" title="Quay lại danh sách sản phẩm" aria-label="Quay lại danh sách sản phẩm">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <path d="m15 18-6-6 6-6"/>
                        </svg>
                        <span>Kho hàng</span>
                    </a>
                    <div style="min-width:0;">
                        <div style="display:flex; align-items:center; flex-wrap:wrap; gap:8px;">
                            <h1 class="av2-page-title" id="formTitle">Chỉnh sửa sản phẩm #${productId}</h1>
                            <span class="av2-badge av2-badge-info" id="editStatusBadge">Đang tải...</span>
                            <span class="av2-badge av2-badge-neutral" id="readinessPill">0 / 4 sẵn sàng</span>
                        </div>
                        <p class="av2-page-subtitle" id="formCopy">Xem dữ liệu hiện có, điều chỉnh tồn kho biến thể và lưu lại toàn bộ thay đổi.</p>
                    </div>
                </div>

                <div class="av2-page-header-actions">
                    <a class="av2-btn av2-btn-outline" href="${env}/admin/product/list">Hủy</a>
                    <button class="av2-btn av2-btn-secondary" data-save-mode="draft" type="button">Lưu bản nháp</button>
                    <button class="av2-btn av2-btn-primary" id="saveLabel" data-save-mode="publish" type="button">Cập nhật sản phẩm</button>
                </div>
            </div>

            <!-- Shadcn 2:1 Responsive Form Layout (stacks cleanly to 1 column on <1024px) -->
            <div class="av2-split-2-1">
                <!-- Left Column: Product Details, Media & Variants -->
                <div style="display:flex; flex-direction:column; gap:16px; min-width:0;">
                    <!-- 1. Product Details Card -->
                    <section class="av2-card">
                        <div class="av2-card-body">
                            <div class="av2-card-header">
                                <div>
                                    <h2 class="av2-card-title">Chi tiết sản phẩm</h2>
                                    <p class="av2-card-desc">Tên, mã định danh SKU và thông tin mô tả sản phẩm</p>
                                </div>
                            </div>

                            <div style="display:flex; flex-direction:column; gap:14px;">
                                <div class="av2-form-group">
                                    <label class="av2-label" for="productName">Tên sản phẩm <span style="color:var(--av2-status-danger);">*</span></label>
                                    <input class="av2-input" id="productName" type="text" placeholder="Tên sản phẩm">
                                </div>

                                <div style="display:grid; grid-template-columns:repeat(auto-fit, minmax(200px, 1fr)); gap:14px;">
                                    <div class="av2-form-group">
                                        <label class="av2-label" for="productSku">SKU gốc</label>
                                        <input class="av2-input" id="productSku" type="text" placeholder="SKU gốc" style="font-family:var(--av2-font-mono);">
                                    </div>
                                    <div class="av2-form-group">
                                        <label class="av2-label" for="productType">Phân loại đối tượng</label>
                                        <select class="av2-select" id="productType">
                                            <option value="Running Shoes">Giày chạy bộ (Running Shoes)</option>
                                            <option value="Running">Chạy bộ (Running)</option>
                                            <option value="Football">Bóng đá (Football)</option>
                                            <option value="Football Boots">Giày đá bóng (Football Boots)</option>
                                            <option value="Basketball">Bóng rổ (Basketball)</option>
                                            <option value="Basketball Shoes">Giày bóng rổ (Basketball Shoes)</option>
                                            <option value="Lifestyle">Phong cách sống (Lifestyle)</option>
                                            <option value="Workouts">Tập luyện (Workouts)</option>
                                            <option value="Training Shoes">Giày tập luyện (Training Shoes)</option>
                                            <option value="Tennis">Quần vợt (Tennis)</option>
                                            <option value="Golf">Golf</option>
                                            <option value="Skateboarding Shoes">Giày trượt ván (Skateboarding Shoes)</option>
                                            <option value="Travel Essentials">Du lịch (Travel Essentials)</option>
                                            <option value="Yoga">Yoga</option>
                                            <option value="Men's Shoes">Giày nam (Men's Shoes)</option>
                                            <option value="Women's Shoes">Giày nữ (Women's Shoes)</option>
                                            <option value="UNISEX">UNISEX (Nam &amp; Nữ)</option>
                                        </select>
                                    </div>
                                </div>

                                <div class="av2-form-group">
                                    <label class="av2-label" for="productDescription">Mô tả sản phẩm <span style="color:var(--av2-status-danger);">*</span></label>
                                    <textarea class="av2-textarea" id="productDescription" rows="4" placeholder="Mô tả sản phẩm..."></textarea>
                                </div>
                            </div>
                        </div>
                    </section>

                    <!-- 2. Product Images Card -->
                    <section class="av2-card">
                        <div class="av2-card-body">
                            <div class="av2-card-header">
                                <div>
                                    <h2 class="av2-card-title">Hình ảnh sản phẩm</h2>
                                    <p class="av2-card-desc">Quản lý ảnh theo từng phối màu của sản phẩm</p>
                                </div>
                            </div>

                            <div class="av2-form-group" style="margin-bottom:14px;">
                                <label class="av2-label" for="uploadColor">Màu áp dụng tải ảnh</label>
                                <select class="av2-select" id="uploadColor"></select>
                            </div>

                            <!-- Dropzone -->
                            <div class="upload-dropzone" id="uploadDropzone" tabindex="0" role="button" aria-controls="productImageInput">
                                <div style="width:38px; height:38px; border-radius:50%; background:var(--av2-surface-core); border:1px solid var(--av2-hairline-strong); display:flex; align-items:center; justify-content:center; margin-bottom:10px; color:var(--av2-ink-700);">
                                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                        <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="17 8 12 3 7 8"/><line x1="12" y1="3" x2="12" y2="15"/>
                                    </svg>
                                </div>
                                <strong>Kéo thả ảnh vào đây hoặc bấm để chọn thêm</strong>
                                <span id="uploadDropzoneCopy">Hỗ trợ PNG, JPG, WEBP (tối đa 5MB / ảnh)</span>
                                <button class="av2-btn av2-btn-outline av2-btn-sm" type="button" style="margin-top:12px;" onclick="event.stopPropagation(); document.getElementById('productImageInput').click();">Chọn ảnh từ máy</button>
                            </div>
                            <input id="productImageInput" type="file" accept="image/*" multiple style="display:none;">

                            <!-- Image Preview & Gallery -->
                            <div id="uploadPreview" style="margin-top:14px;"></div>
                        </div>
                    </section>

                    <!-- 2b. Optional 3D Model URL Card -->
                    <section class="av2-card" aria-labelledby="model3dCardTitle">
                        <div class="av2-card-body">
                            <div class="av2-card-header">
                                <div>
                                    <h2 class="av2-card-title" id="model3dCardTitle">Mô hình 3D (Tùy chọn)</h2>
                                    <p class="av2-card-desc">Dán liên kết công khai định dạng .glb hoặc .gltf để hiển thị trình xem 3D trên gian hàng</p>
                                </div>
                            </div>

                            <div class="av2-form-group">
                                <label class="av2-label" for="productModel3dUrl">URL mô hình 3D</label>
                                <div style="display:flex; flex-wrap:wrap; gap:8px; align-items:center;">
                                    <input class="av2-input" id="productModel3dUrl" type="url" maxlength="1024" placeholder="https://cdn.example.com/models/product.glb" aria-describedby="productModel3dHint" style="flex:1 1 240px; min-width:0; font-family:var(--av2-font-mono);">
                                    <a class="av2-btn av2-btn-outline av2-btn-sm" id="previewModel3dUrlLink" href="#" target="_blank" rel="noopener noreferrer" hidden>Mở link</a>
                                    <button class="av2-btn av2-btn-outline av2-btn-sm" id="clearModel3dUrlButton" type="button" hidden>Xóa</button>
                                </div>
                                <p id="productModel3dHint" style="margin:6px 0 0; font-size:0.75rem; color:var(--av2-ink-500);">Chấp nhận URL http/https công khai kết thúc bằng .glb hoặc .gltf (hỗ trợ query string). Bỏ trống nếu sản phẩm không có mô hình 3D.</p>
                            </div>
                        </div>
                    </section>

                    <!-- 3. Variants Card -->
                    <section class="av2-card">
                        <div class="av2-card-body">
                            <div class="av2-card-header">
                                <div>
                                    <h2 class="av2-card-title">Biến thể sản phẩm</h2>
                                    <p class="av2-card-desc">Thêm màu sắc, kích cỡ và phân bổ số lượng tồn kho</p>
                                </div>
                            </div>

                            <!-- Colorway Creation -->
                            <div style="margin-bottom:16px;">
                                <label class="av2-label" for="colorInput" style="margin-bottom:6px; display:block;">1. Màu sắc sản phẩm</label>
                                <div style="display:flex; flex-wrap:wrap; gap:8px; align-items:center;">
                                    <input type="color" id="colorHexInput" value="#111111" title="Chọn mã màu (Hex)" style="width:36px; height:32px; border:1px solid var(--av2-hairline-strong); border-radius:var(--av2-radius-control); padding:2px; cursor:pointer; background:var(--av2-surface-core); flex-shrink:0;">
                                    <input class="av2-input" id="colorInput" type="text" placeholder="Nhập tên phối màu..." style="flex:1 1 160px; min-width:0;">
                                    <button class="av2-btn av2-btn-outline" id="addColorButton" type="button">+ Thêm màu</button>
                                </div>
                                <div class="swatch-row" id="colorList" style="margin-top:10px;"></div>
                            </div>

                            <!-- Size Mapping -->
                            <div style="margin-bottom:16px; padding-top:14px; border-top:1px solid var(--av2-hairline);">
                                <label class="av2-label" for="sizeInput" style="margin-bottom:6px; display:block;">2. Kích cỡ (Size) theo màu</label>
                                <div style="display:flex; flex-wrap:wrap; gap:8px; align-items:center;">
                                    <select class="av2-select" id="sizeColor" style="flex:1 1 160px; min-width:0;"></select>
                                    <input class="av2-input" id="sizeInput" type="text" placeholder="Size..." style="flex:1 1 120px; min-width:0;">
                                    <button class="av2-btn av2-btn-outline" id="addSizeButton" type="button">+ Thêm size</button>
                                </div>
                                <div id="sizeMap" style="margin-top:10px;"></div>
                            </div>

                            <!-- Variant Stock Matrix -->
                            <div style="padding-top:14px; border-top:1px solid var(--av2-hairline);">
                                <label class="av2-label" style="margin-bottom:6px; display:block;">3. Số lượng tồn kho theo từng biến thể</label>
                                <div id="variantStock"></div>
                            </div>
                        </div>
                    </section>
                </div>

                <!-- Right Column: Pricing, Status & Categories -->
                <div style="display:flex; flex-direction:column; gap:16px; min-width:0;">
                    <!-- 1. Pricing Card -->
                    <section class="av2-card">
                        <div class="av2-card-body">
                            <div class="av2-card-header">
                                <div>
                                    <h2 class="av2-card-title">Giá bán</h2>
                                    <p class="av2-card-desc">Đơn vị tính: VNĐ (₫)</p>
                                </div>
                            </div>

                            <div style="display:flex; flex-direction:column; gap:12px;">
                                <div class="av2-form-group">
                                    <label class="av2-label" for="regularPrice">Giá gốc (Niêm yết) <span style="color:var(--av2-status-danger);">*</span></label>
                                    <input class="av2-input" id="regularPrice" type="text" placeholder="Giá gốc" style="font-family:var(--av2-font-mono);">
                                </div>

                                <div class="av2-form-group">
                                    <label class="av2-label" for="salePrice">Giá bán thực tế (Khuyến mãi)</label>
                                    <input class="av2-input" id="salePrice" type="text" placeholder="Giá bán" style="font-family:var(--av2-font-mono);">
                                </div>

                                <div style="display:flex; align-items:center; gap:8px; padding-top:4px;">
                                    <input class="av2-checkbox" type="checkbox" id="taxCheckbox" checked>
                                    <label for="taxCheckbox" style="font-size:0.8rem; color:var(--av2-ink-700); cursor:pointer;">Đã bao gồm thuế GTGT (VAT 8%)</label>
                                </div>

                                <div class="av2-switch-wrap" style="padding-top:10px; border-top:1px solid var(--av2-hairline);">
                                    <span style="font-size:0.8125rem; font-weight:500; color:var(--av2-ink-950);">Mở bán ngay (In stock)</span>
                                    <label class="av2-switch">
                                        <input type="checkbox" checked id="inStockToggle">
                                        <span class="av2-switch-slider"></span>
                                    </label>
                                </div>
                            </div>
                        </div>
                    </section>

                    <!-- 2. Status Card -->
                    <section class="av2-card">
                        <div class="av2-card-body">
                            <div class="av2-card-header">
                                <div>
                                    <h2 class="av2-card-title">Trạng thái</h2>
                                    <p class="av2-card-desc">Khả năng hiển thị trên gian hàng</p>
                                </div>
                            </div>

                            <div class="av2-form-group">
                                <label class="av2-label" for="productStatus">Trạng thái hiển thị</label>
                                <select class="av2-select" id="productStatus">
                                    <option value="ACTIVE">Đang bán (Active)</option>
                                    <option value="DRAFT">Bản nháp (Draft)</option>
                                    <option value="FEW_LEFT">Sắp hết hàng (Few Left)</option>
                                    <option value="OUT_OF_STOCK">Hết hàng (Out of stock)</option>
                                    <option value="DISCONTINUED">Ngừng kinh doanh</option>
                                </select>
                            </div>
                        </div>
                    </section>

                    <!-- 3. Categories Card -->
                    <section class="av2-card">
                        <div class="av2-card-body">
                            <div class="av2-card-header" style="align-items:center;">
                                <div>
                                    <h2 class="av2-card-title">Danh mục</h2>
                                    <p class="av2-card-desc">Phục vụ bộ lọc và điều hướng</p>
                                </div>
                                <a href="${env}/admin/category/list" class="av2-btn av2-btn-outline av2-btn-sm" title="Quản lý danh mục">+ Mới</a>
                            </div>

                            <div class="av2-form-group">
                                <label class="av2-label" for="productCategory">Chọn danh mục <span style="color:var(--av2-status-danger);">*</span></label>
                                <select class="av2-select" id="productCategory"></select>
                            </div>

                            <div style="margin-top:12px; padding:10px 12px; background:var(--av2-surface-subtle); border-radius:var(--av2-radius-control); border:1px solid var(--av2-hairline); font-size:0.75rem; color:var(--av2-ink-500); line-height:1.45;">
                                Danh mục được đồng bộ theo thời gian thực từ cơ sở dữ liệu Nike Direct.
                            </div>
                        </div>
                    </section>
                </div>
            </div>
        </div>
    </main>
</div>

<jsp:include page="/WEB-INF/views/administrator/layout/js.jsp" />
<script src="${env}/js/admin/pages/product-form.js"></script>
</body>
</html>
