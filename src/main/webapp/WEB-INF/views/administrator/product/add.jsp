<%@ include file="/WEB-INF/views/common/variables.jsp" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Nike Direct — Thêm sản phẩm</title>
    <jsp:include page="/WEB-INF/views/administrator/layout/css.jsp" />
</head>
<body data-admin-v2 data-page="product-add" data-form-type="add">
<div class="av2-shell">
    <jsp:include page="/WEB-INF/views/administrator/layout/sidebar.jsp">
        <jsp:param name="activeNav" value="products" />
    </jsp:include>

    <main class="av2-main">
        <jsp:include page="/WEB-INF/views/administrator/layout/header.jsp" />

        <div class="av2-content-wrap" style="padding:24px 28px;">
            <!-- Topbar Navigation & Actions -->
            <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:16px; margin-bottom:20px;">
                <div style="display:flex; align-items:center; gap:10px;">
                    <a class="av2-btn av2-btn-ghost av2-btn-sm" href="${env}/admin/product/list" style="padding:0 8px; border-radius:6px;" title="Quay lại danh sách sản phẩm">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="m15 18-6-6 6-6"/></svg>
                    </a>
                    <h1 class="av2-page-title" id="formTitle" style="margin:0; font-size:1.35rem; font-weight:700;">Thêm sản phẩm</h1>
                    <span class="av2-badge av2-badge-neutral" id="readinessPill" style="font-size:0.7rem;">0 / 4 sẵn sàng</span>
                </div>
                <div style="display:flex; align-items:center; gap:8px;">
                    <a class="av2-btn av2-btn-outline av2-btn-sm" href="${env}/admin/product/list">Hủy</a>
                    <button class="av2-btn av2-btn-outline av2-btn-sm" data-save-mode="draft" type="button">Lưu bản nháp</button>
                    <button class="av2-btn av2-btn-primary av2-btn-sm" id="saveLabel" data-save-mode="publish" type="button">Lưu sản phẩm</button>
                </div>
            </div>

            <!-- Two-Column Product Form Layout (8 col / 4 col) -->
            <div style="display:grid; grid-template-columns:minmax(0, 8fr) minmax(0, 4fr); gap:20px; align-items:start;">
                <!-- Left Column (Details, Images, Variants) -->
                <div style="display:flex; flex-direction:column; gap:20px;">
                    <!-- 1. Product Details Card -->
                    <div class="av2-card">
                        <div class="av2-card-body" style="padding:20px;">
                            <div style="margin-bottom:16px;">
                                <h3 style="margin:0; font-size:0.95rem; font-weight:600; color:var(--av2-ink-950);">Chi tiết sản phẩm</h3>
                                <p style="margin:2px 0 0; font-size:0.75rem; color:var(--av2-ink-500);">Tên, mã định danh SKU và thông tin mô tả</p>
                            </div>

                            <div style="display:flex; flex-direction:column; gap:14px;">
                                <div class="av2-form-group">
                                    <label class="av2-label" for="productName">Tên sản phẩm <span style="color:var(--av2-status-danger);">*</span></label>
                                    <input class="av2-input" id="productName" type="text" placeholder="Ví dụ: Nike Air Jordan 1 Retro High OG">
                                </div>

                                <div style="display:grid; grid-template-columns:1fr 1fr; gap:14px;">
                                    <div class="av2-form-group">
                                        <label class="av2-label" for="productSku">SKU gốc</label>
                                        <input class="av2-input" id="productSku" type="text" placeholder="NK-AJ1-001">
                                    </div>
                                    <div class="av2-form-group">
                                        <label class="av2-label" for="productType">Phân loại đối tượng</label>
                                        <select class="av2-select" id="productType">
                                            <option value="Running Shoes">Giày chạy bộ (Running Shoes)</option>
                                            <option value="Basketball Shoes">Giày bóng rổ (Basketball Shoes)</option>
                                            <option value="Football Boots">Giày đá bóng (Football Boots)</option>
                                            <option value="Training Shoes">Giày tập luyện (Training Shoes)</option>
                                            <option value="Men's Shoes">Giày nam (Men's Shoes)</option>
                                            <option value="Women's Shoes">Giày nữ (Women's Shoes)</option>
                                            <option value="UNISEX">UNISEX (Nam &amp; Nữ)</option>
                                        </select>
                                    </div>
                                </div>

                                <div class="av2-form-group">
                                    <label class="av2-label" for="productDescription">Mô tả sản phẩm <span style="color:var(--av2-status-danger);">*</span></label>
                                    <textarea class="av2-textarea" id="productDescription" rows="4" placeholder="Mô tả chất liệu, thiết kế đệm khí Air và thông số chi tiết của giày..."></textarea>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- 2. Product Images Card -->
                    <div class="av2-card">
                        <div class="av2-card-body" style="padding:20px;">
                            <div style="display:flex; justify-content:space-between; align-items:flex-start; margin-bottom:14px;">
                                <div>
                                    <h3 style="margin:0; font-size:0.95rem; font-weight:600; color:var(--av2-ink-950);">Hình ảnh sản phẩm</h3>
                                    <p style="margin:2px 0 0; font-size:0.75rem; color:var(--av2-ink-500);">Tải lên ảnh theo từng màu sắc, ảnh đầu tiên là ảnh bìa đại diện</p>
                                </div>
                            </div>

                            <div style="margin-bottom:14px;">
                                <label class="av2-label" for="uploadColor" style="margin-bottom:6px; display:block;">Màu áp dụng tải ảnh</label>
                                <select class="av2-select" id="uploadColor"></select>
                            </div>

                            <!-- Modern Dropzone -->
                            <div class="upload-dropzone" id="uploadDropzone" tabindex="0" role="button" aria-controls="productImageInput">
                                <div style="width:40px; height:40px; border-radius:50%; background:var(--av2-surface-core); border:1px solid var(--av2-hairline); display:flex; align-items:center; justify-content:center; margin-bottom:10px; color:var(--av2-ink-700);">
                                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="17 8 12 3 7 8"/><line x1="12" y1="3" x2="12" y2="15"/></svg>
                                </div>
                                <strong>Kéo thả ảnh vào đây hoặc bấm để chọn</strong>
                                <span id="uploadDropzoneCopy">Hỗ trợ PNG, JPG, WEBP (tối đa 5MB / ảnh)</span>
                                <button class="av2-btn av2-btn-outline av2-btn-sm" type="button" style="margin-top:12px;" onclick="document.getElementById('productImageInput').click();">Chọn ảnh từ máy</button>
                            </div>
                            <input id="productImageInput" type="file" accept="image/*" multiple style="display:none;">

                            <!-- Image Preview & Gallery -->
                            <div class="gallery-grid" id="uploadPreview" style="margin-top:16px;"></div>
                        </div>
                    </div>

                    <!-- 3. Variants Card -->
                    <div class="av2-card">
                        <div class="av2-card-body" style="padding:20px;">
                            <div style="margin-bottom:16px;">
                                <h3 style="margin:0; font-size:0.95rem; font-weight:600; color:var(--av2-ink-950);">Biến thể sản phẩm</h3>
                                <p style="margin:2px 0 0; font-size:0.75rem; color:var(--av2-ink-500);">Thêm màu sắc, kích cỡ và phân bổ số lượng tồn kho</p>
                            </div>

                            <!-- Colorway Creation -->
                            <div style="margin-bottom:16px;">
                                <label class="av2-label" style="margin-bottom:6px; display:block;">1. Màu sắc sản phẩm</label>
                                <div style="display:flex; gap:8px; align-items:center;">
                                    <input type="color" id="colorHexInput" value="#111111" title="Chọn mã màu (Hex)" style="width:38px; height:38px; border:1px solid var(--av2-hairline); border-radius:6px; padding:2px; cursor:pointer; background:#fff; flex-shrink:0;">
                                    <input class="av2-input" id="colorInput" type="text" placeholder="Nhập tên phối màu..." style="flex:1;">
                                    <button class="av2-btn av2-btn-outline av2-btn-sm" id="addColorButton" type="button">+ Thêm màu</button>
                                </div>
                                <div class="swatch-row" id="colorList" style="margin-top:10px;"></div>
                            </div>

                            <!-- Size Mapping -->
                            <div style="margin-bottom:18px; padding-top:14px; border-top:1px solid var(--av2-hairline);">
                                <label class="av2-label" style="margin-bottom:6px; display:block;">2. Kích cỡ (Size) theo màu</label>
                                <div style="display:flex; gap:8px;">
                                    <select class="av2-select" id="sizeColor" style="flex:1 1 180px;"></select>
                                    <input class="av2-input" id="sizeInput" type="text" placeholder="41, 42, 42.5..." style="flex:1 1 120px;">
                                    <button class="av2-btn av2-btn-outline av2-btn-sm" id="addSizeButton" type="button">+ Thêm size</button>
                                </div>
                                <div id="sizeMap" style="margin-top:10px;"></div>
                            </div>

                            <!-- Variant Stock Matrix -->
                            <div style="padding-top:14px; border-top:1px solid var(--av2-hairline);">
                                <label class="av2-label" style="margin-bottom:6px; display:block;">3. Số lượng tồn kho theo từng biến thể</label>
                                <div id="variantStock"></div>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Right Column (Pricing, Status, Categories) -->
                <div style="display:flex; flex-direction:column; gap:20px;">
                    <!-- 1. Pricing Card -->
                    <div class="av2-card">
                        <div class="av2-card-body" style="padding:20px;">
                            <div style="margin-bottom:14px;">
                                <h3 style="margin:0; font-size:0.95rem; font-weight:600; color:var(--av2-ink-950);">Giá bán</h3>
                                <p style="margin:2px 0 0; font-size:0.75rem; color:var(--av2-ink-500);">Đơn vị tính: VNĐ (₫)</p>
                            </div>

                            <div style="display:flex; flex-direction:column; gap:12px;">
                                <div class="av2-form-group">
                                    <label class="av2-label" for="regularPrice">Giá gốc (Niêm yết) <span style="color:var(--av2-status-danger);">*</span></label>
                                    <input class="av2-input" id="regularPrice" type="text" placeholder="2500000" style="font-family:var(--av2-font-mono);">
                                </div>

                                <div class="av2-form-group">
                                    <label class="av2-label" for="salePrice">Giá bán thực tế (Khuyến mãi)</label>
                                    <input class="av2-input" id="salePrice" type="text" placeholder="1990000" style="font-family:var(--av2-font-mono);">
                                </div>

                                <div style="display:flex; align-items:center; gap:8px; padding-top:4px;">
                                    <input type="checkbox" id="taxCheckbox" checked style="width:16px; height:16px; accent-color:var(--av2-ink-950); cursor:pointer;">
                                    <label for="taxCheckbox" style="font-size:0.8rem; color:var(--av2-ink-700); cursor:pointer;">Đã bao gồm thuế GTGT (VAT 8%)</label>
                                </div>

                                <div class="av2-switch-wrap" style="padding-top:8px; border-top:1px solid var(--av2-hairline);">
                                    <span style="font-size:0.8rem; font-weight:500; color:var(--av2-ink-950);">Mở bán ngay (In stock)</span>
                                    <label class="av2-switch">
                                        <input type="checkbox" checked id="inStockToggle">
                                        <span class="av2-switch-slider"></span>
                                    </label>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- 2. Status Card -->
                    <div class="av2-card">
                        <div class="av2-card-body" style="padding:20px;">
                            <div style="margin-bottom:14px;">
                                <h3 style="margin:0; font-size:0.95rem; font-weight:600; color:var(--av2-ink-950);">Trạng thái</h3>
                                <p style="margin:2px 0 0; font-size:0.75rem; color:var(--av2-ink-500);">Khả năng hiển thị trên gian hàng</p>
                            </div>

                            <div class="av2-form-group">
                                <select class="av2-select" id="productStatus">
                                    <option value="ACTIVE" selected>● Đang bán (Active)</option>
                                    <option value="DRAFT">○ Bản nháp (Draft)</option>
                                    <option value="FEW_LEFT">● Sắp hết hàng (Few Left)</option>
                                    <option value="OUT_OF_STOCK">○ Hết hàng (Out of stock)</option>
                                    <option value="DISCONTINUED">✕ Ngừng kinh doanh</option>
                                </select>
                            </div>
                        </div>
                    </div>

                    <!-- 3. Categories Card -->
                    <div class="av2-card">
                        <div class="av2-card-body" style="padding:20px;">
                            <div style="display:flex; justify-content:space-between; align-items:flex-start; margin-bottom:14px;">
                                <div>
                                    <h3 style="margin:0; font-size:0.95rem; font-weight:600; color:var(--av2-ink-950);">Danh mục</h3>
                                    <p style="margin:2px 0 0; font-size:0.75rem; color:var(--av2-ink-500);">Phục vụ bộ lọc và điều hướng</p>
                                </div>
                                <a href="${env}/admin/category/list" class="av2-btn av2-btn-outline av2-btn-sm" style="padding:0 8px; font-size:0.72rem;" title="Quản lý danh mục">+ Mới</a>
                            </div>

                            <div class="av2-form-group">
                                <label class="av2-label" for="productCategory">Chọn danh mục <span style="color:var(--av2-status-danger);">*</span></label>
                                <select class="av2-select" id="productCategory"></select>
                            </div>

                            <div style="margin-top:12px; padding:10px 12px; background:var(--av2-surface-subtle); border-radius:6px; font-size:0.72rem; color:var(--av2-ink-500); line-height:1.4;">
                                Danh mục được đồng bộ theo thời gian thực từ cơ sở dữ liệu Nike Direct.
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </main>
</div>

<jsp:include page="/WEB-INF/views/administrator/layout/js.jsp" />
<script src="${env}/js/admin/pages/product-form.js"></script>
</body>
</html>
