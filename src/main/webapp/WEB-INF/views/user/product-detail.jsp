<%@ include file="/WEB-INF/views/common/variables.jsp" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="cfmt" uri="/WEB-INF/tlds/currency.tld" %>
<meta name="_csrf" content="${_csrf.token}">
<meta name="_csrf_header" content="${_csrf.headerName}">

<c:set var="hasColors" value="${not empty product.colors}" />
<c:set var="hasCustomModel3d" value="${not empty product.model3dUrl}" />
<c:set var="isProductUnavailable" value="${product.productStatus == 'OUT_OF_STOCK' or product.productStatus == 'DISCONTINUED' or product.productStatus == 'DRAFT'}" />
<c:set var="hasSale" value="${not empty product.salePrice and product.salePrice lt product.price}" />
<c:set var="lowerName" value="${fn:toLowerCase(product.name)}" />
<c:set var="isFootwear" value="${fn:contains(lowerName, 'shoe') or fn:contains(lowerName, 'air ') or fn:contains(lowerName, 'jordan') or fn:contains(lowerName, 'dunk') or fn:contains(lowerName, 'pegasus') or fn:contains(lowerName, 'vomero') or fn:contains(lowerName, 'mercurial') or fn:contains(lowerName, 'cortez') or fn:contains(lowerName, 'blazer') or fn:contains(lowerName, 'metcon') or fn:contains(lowerName, 'shox') or fn:contains(lowerName, 'waffle') or fn:contains(lowerName, 'mule') or fn:contains(lowerName, 'kobe') or fn:contains(lowerName, 'lebron') or fn:contains(lowerName, 'sabrina') or fn:contains(lowerName, 'tatum') or fn:contains(lowerName, 'giannis') or fn:contains(lowerName, 'caitlin')}" />
<c:if test="${hasSale}">
    <c:set var="discountAmount" value="${product.price - product.salePrice}" />
    <c:set var="discountPercent" value="${((product.price - product.salePrice) * 100) / product.price}" />
</c:if>

<c:if test="${hasColors}">
    <c:forEach var="color" items="${product.colors}">
        <c:forEach var="variant" items="${color.variants}">
            <c:if test="${fn:startsWith(variant.sku, 'IR2325-900-')}">
                <c:set var="phantomColorId" value="${color.id}" />
            </c:if>
        </c:forEach>
    </c:forEach>
    <c:set var="selectedColor" value="${product.colors[0]}" />
    <c:set var="selectedImages" value="${selectedColor.images}" />
    <c:set var="selectedVariants" value="${selectedColor.variants}" />
    <!-- Images are now pre-sorted: main image first, then by order -->
    <c:if test="${not empty selectedImages}">
        <c:set var="selectedMainImage" value="${selectedImages[0]}" />
    </c:if>
</c:if>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${product.name} - Nike</title>

    <jsp:include page="/WEB-INF/views/user/layout/css.jsp" />
        <link rel="stylesheet" href="${env}/css/customer/product-detail/index.css?v=nike20261224b">
    <script src="${env}/js/customer/components/add-to-cart.js?v=nike20261201g"></script>
</head>
<body class="product-detail-page is-loading">
<jsp:include page="/WEB-INF/views/user/layout/header.jsp" />

<section class="pdp-skeleton" aria-hidden="true">
    <div class="container">
        <div class="pdp-skeleton-layout">
            <div class="pdp-skeleton-gallery">
                <div class="pdp-skeleton-thumbs">
                    <span></span>
                    <span></span>
                    <span></span>
                    <span></span>
                </div>
                <div class="pdp-skeleton-main"></div>
            </div>
            <div class="pdp-skeleton-info">
                <span class="pdp-skeleton-line short"></span>
                <span class="pdp-skeleton-line title"></span>
                <span class="pdp-skeleton-line medium"></span>
                <span class="pdp-skeleton-line price"></span>
                <div class="pdp-skeleton-swatches">
                    <span></span>
                    <span></span>
                    <span></span>
                    <span></span>
                </div>
                <div class="pdp-skeleton-sizes">
                    <span></span>
                    <span></span>
                    <span></span>
                    <span></span>
                    <span></span>
                    <span></span>
                </div>
                <span class="pdp-skeleton-button"></span>
                <span class="pdp-skeleton-button light"></span>
            </div>
        </div>
    </div>
</section>

<main class="product-detail" role="main" aria-labelledby="product-title">
    <div class="container">
        <div class="pdp-mobile-header">
            <h1 class="product-title">${product.name}</h1>
            <p class="product-subtitle">${product.categoryName}<c:if test="${not empty product.type}"> · ${product.type}</c:if></p>
            <div class="product-price-block">
                <div class="product-price">
                    <c:choose>
                        <c:when test="${hasSale}">
                            <span class="sale-price">${cfmt:format(product.salePrice)}</span>
                            <span class="original-price">${cfmt:format(product.price)}</span>
                        </c:when>
                        <c:otherwise>
                            <span class="regular-price">${cfmt:format(product.price)}</span>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </div>
        <div class="product-layout">
            <section class="product-images" role="region" aria-labelledby="product-images-title">
                <h2 id="product-images-title" class="sr-only">Hình ảnh sản phẩm</h2>

                <div class="image-preview">
                    <div class="thumbnail-nav" id="thumbnail-nav" role="list" aria-label="Product thumbnails">
                        <c:choose>
                            <c:when test="${not empty selectedImages}">
                                <c:forEach var="image" items="${selectedImages}" varStatus="status">
                                    <button type="button"
                                            class="thumbnail-item<c:if test='${selectedMainImage != null and image.id == selectedMainImage.id}'> active</c:if>"
                                            data-thumbnail-index="${status.index}"
                                            data-image-path="${image.path}"
                                            data-alt-text="${fn:escapeXml(image.altText)}"
                                            role="listitem"
                                            aria-label="View image ${status.count}">
                                        <img src="${image.path}" alt="${fn:escapeXml(image.altText)}">
                                    </button>
                                </c:forEach>
                            </c:when>
                            <c:otherwise>
                                <div class="thumbnail-item active" role="listitem">
                                    <img src="${env}/images/products/default-product.avif" alt="Default product image">
                                </div>
                            </c:otherwise>
                        </c:choose>
                    </div>

                    <div class="main-image-container" role="region" aria-labelledby="main-image-title" aria-live="polite">
                        <h3 id="main-image-title" class="sr-only">Ảnh chính</h3>
                        <div class="main-image">
                            <c:if test="${hasCustomModel3d or not empty phantomColorId}">
                                <div class="gallery-switch"
                                     data-color-id="${phantomColorId}"
                                     data-model-url="${fn:escapeXml(product.model3dUrl)}"
                                     role="group"
                                     aria-label="Product view">
                                    <button type="button" aria-pressed="true">Images</button>
                                    <button type="button" aria-pressed="false">3D</button>
                                </div>
                                <canvas class="gallery-model" hidden tabindex="0"
                                        aria-label="3D view of ${fn:escapeXml(product.name)}. Drag or use arrow keys to rotate. Pinch, scroll or use plus and minus to zoom."></canvas>
                                <span class="gallery-status" role="status"></span>
                            </c:if>
                            <div class="image-badge">
                                <i class="fas fa-star" aria-hidden="true"></i>
                                Được đánh giá cao
                            </div>
                            <c:choose>
                                <c:when test="${selectedMainImage != null}">
                                    <img id="currentImage"
                                         src="${selectedMainImage.path}"
                                         alt="${fn:escapeXml(selectedMainImage.altText)}">
                                </c:when>
                                <c:otherwise>
                                    <img id="currentImage"
                                         src="${env}/images/products/default-product.avif"
                                         alt="${fn:escapeXml(product.name)}">
                                </c:otherwise>
                            </c:choose>

                            <button type="button" class="image-zoom-btn" id="open-zoom-button" aria-label="Phóng to ảnh sản phẩm">
                                <i class="fas fa-search-plus" aria-hidden="true"></i>
                            </button>
                            <div class="image-nav-controls" aria-label="Gallery navigation">
                                <button type="button" class="image-nav-btn" id="prev-image-button" aria-label="Previous image">
                                    <i class="fas fa-chevron-left" aria-hidden="true"></i>
                                </button>
                                <button type="button" class="image-nav-btn" id="next-image-button" aria-label="Next image">
                                    <i class="fas fa-chevron-right" aria-hidden="true"></i>
                                </button>
                            </div>
                        </div>

                        <div class="image-meta-strip sr-only">
                            <span class="image-meta-pill">
                                <i class="fas fa-images" aria-hidden="true"></i>
                                <span id="image-count-label">
                                    <c:choose>
                                        <c:when test="${not empty selectedImages}">${fn:length(selectedImages)} ảnh</c:when>
                                        <c:otherwise>1 ảnh</c:otherwise>
                                    </c:choose>
                                </span>
                            </span>
                            <span class="image-meta-copy">Vuốt hoặc chọn hình thu nhỏ để xem chi tiết.</span>
                        </div>
                    </div>
                </div>
            </section>

            <section class="product-info" role="region" aria-labelledby="product-title">
                <div class="product-info-card">
                    <div class="product-header">
                        <div class="product-kicker-row">
                            <span class="product-kicker">
                                <c:choose>
                                    <c:when test="${product.productStatus == 'OUT_OF_STOCK'}">Hết hàng</c:when>
                                    <c:when test="${product.productStatus == 'DISCONTINUED'}">Ngừng mở bán</c:when>
                                    <c:when test="${product.productStatus == 'DRAFT'}">Sắp ra mắt</c:when>
                                    <c:otherwise><c:out value="${hasSale ? 'Độc quyền thành viên' : 'Chất liệu tái chế'}" /></c:otherwise>
                                </c:choose>
                            </span>
                        </div>

                        <h1 class="product-title" id="product-title">${product.name}</h1>
                        <p class="product-subtitle">${product.categoryName}<c:if test="${not empty product.type}"> · ${product.type}</c:if></p>

                        <div class="product-price-block" aria-label="Product price">
                            <div class="product-price">
                                <c:choose>
                                    <c:when test="${hasSale}">
                                        <span class="sale-price">
                                            ${cfmt:format(product.salePrice)}
                                        </span>
                                        <span class="original-price">
                                            ${cfmt:format(product.price)}
                                        </span>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="regular-price">
                                            ${cfmt:format(product.price)}
                                        </span>
                                    </c:otherwise>
                                </c:choose>
                            </div>

                            <c:if test="${hasSale}">
                                <div class="price-summary">
                                    <span class="price-saving">
                                        Tiết kiệm ${cfmt:format(discountAmount)}
                                    </span>
                                    <span class="price-discount">
                                        <fmt:formatNumber value="${discountPercent}" type="number" maxFractionDigits="0"/>% giảm giá
                                    </span>
                                </div>
                            </c:if>
                        </div>

                    </div>

                    <div class="selection-stack">
                        <div class="color-selection" role="group" aria-labelledby="color-selection-title">
                            <div class="selection-head color-header">
                                <div>
                                     <h4 id="color-selection-title">Chọn màu</h4>
                                </div>
                                <span class="selection-value" id="selected-color-label">
                                    <c:if test="${not empty selectedColor}">${selectedColor.colorName}</c:if>
                                </span>
                            </div>

                            <div id="color-options" class="color-options-grid">
                                <c:set var="selectedColorSoldOut" value="${isProductUnavailable}" />
                                <c:forEach var="color" items="${product.colors}" varStatus="status">
                                    <c:set var="colorSoldOut" value="true" />
                                    <c:if test="${not isProductUnavailable}">
                                        <c:forEach var="variant" items="${color.variants}">
                                            <c:if test="${variant.active and variant.stock > 0}">
                                                <c:set var="colorSoldOut" value="false" />
                                            </c:if>
                                        </c:forEach>
                                    </c:if>
                                    <c:if test="${status.first}">
                                        <c:set var="selectedColorSoldOut" value="${colorSoldOut}" />
                                    </c:if>
                                    <c:set var="colorPreviewImage" value="${null}" />
                                    <c:if test="${not empty color.images}">
                                        <c:forEach var="colorImage" items="${color.images}">
                                            <c:if test="${colorPreviewImage == null and colorImage.isMainForColor}">
                                                <c:set var="colorPreviewImage" value="${colorImage}" />
                                            </c:if>
                                        </c:forEach>
                                        <c:if test="${colorPreviewImage == null}">
                                            <c:set var="colorPreviewImage" value="${color.images[0]}" />
                                        </c:if>
                                    </c:if>
                                    <button type="button"
                                            class="color-btn color-option${status.first ? ' active selected' : ''}${colorSoldOut ? ' sold-out' : ''}"
                                            data-color-id="${color.id}"
                                            data-color-index="${status.index}"
                                            data-color-name="${fn:escapeXml(color.colorName)}"
                                            data-sold-out="${colorSoldOut}"
                                            aria-pressed="${status.first ? 'true' : 'false'}"
                                            aria-label="Chọn màu ${fn:escapeXml(color.colorName)}${colorSoldOut ? ' sold out' : ''}">
                                        <c:choose>
                                            <c:when test="${colorPreviewImage != null}">
                                                <img class="color-option-image"
                                                     src="${colorPreviewImage.path}"
                                                     alt="${fn:escapeXml(color.colorName)} preview">
                                            </c:when>
                                            <c:otherwise>
                                                <span class="color-swatch-wrap">
                                                    <span class="color-swatch"
                                                          style="background-color:${fn:escapeXml(color.hexCode)};"
                                                          aria-hidden="true"></span>
                                                </span>
                                            </c:otherwise>
                                        </c:choose>
                                    </button>
                                </c:forEach>
                                    
                            </div>
                                <div class="sold-out-colour-alert" id="sold-out-colour-alert" role="status" <c:if test="${not selectedColorSoldOut}">hidden</c:if>>
                                <strong>Hết hàng:</strong> Màu này hiện không có sẵn.
                            </div>
                        </div>

                        <div class="size-selection" role="group" aria-labelledby="size-selection-title">
                            <div class="selection-head size-header">
                                <div>
                                     <h4 id="size-selection-title">Chọn kích cỡ</h4>
                                </div>
                                 <button type="button" class="size-guide-btn" aria-label="Mở hướng dẫn chọn size">
                                     <i class="fas fa-ruler-combined" aria-hidden="true"></i>
                                     Hướng dẫn chọn kích cỡ
                                 </button>
                            </div>

                            <div class="size-options" id="size-options" role="radiogroup" aria-labelledby="size-selection-title">
                                <c:choose>
                                    <c:when test="${not empty selectedVariants}">
                                        <c:forEach var="variant" items="${selectedVariants}">
                                            <c:set var="variantDisabled" value="${isProductUnavailable or variant.stock <= 0 or not variant.active}" />
                                            <button type="button"
                                                    class="size-btn size-option<c:if test='${variantDisabled}'> disabled out-of-stock</c:if>"
                                                    data-variant-id="${variant.id}"
                                                    data-size="${fn:escapeXml(variant.size)}"
                                                    data-stock="${variant.stock}"
                                                    role="radio"
                                                    aria-checked="false"
                                                    <c:if test="${variantDisabled}">disabled="disabled"</c:if>>
                                                <span class="size-label">${variant.size}</span>
                                                <span class="size-stock">
                                                    <c:choose>
                                                         <c:when test="${product.productStatus == 'DISCONTINUED'}">Ngừng mở bán</c:when>
                                                         <c:when test="${product.productStatus == 'DRAFT'}">Sắp ra mắt</c:when>
                                                         <c:when test="${variantDisabled}">Hết hàng</c:when>
                                                         <c:when test="${variant.stock <= 3}">Còn ít</c:when>
                                                         <c:otherwise>Còn hàng</c:otherwise>
                                                    </c:choose>
                                                </span>
                                            </button>
                                        </c:forEach>
                                    </c:when>
                                    <c:otherwise>
                                           <div class="no-sizes-message" role="status">Không có size.</div>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                            <div class="size-selection-error" id="sizeSelectionError" style="display:none; color:#d43f3a; font-size:13px; margin-top:8px; font-weight:500;">
                                <i class="fas fa-exclamation-circle" style="margin-right:4px;"></i> Vui lòng chọn kích cỡ phù hợp.
                            </div>
                        </div>
                    </div>

                    <div class="product-actions" role="group" aria-label="Product actions">
                        <c:set var="ssrActionDisabled" value="${isProductUnavailable or selectedColorSoldOut}" />
                        <button id="add-to-cart-button"
                                class="btn btn-primary btn-full add-to-cart"
                                type="button"
                                <c:if test="${ssrActionDisabled}">disabled="disabled"</c:if>>
                            <c:choose>
                                <c:when test="${product.productStatus == 'DISCONTINUED'}">Ngừng mở bán</c:when>
                                <c:when test="${product.productStatus == 'DRAFT'}">Sắp ra mắt</c:when>
                                <c:when test="${product.productStatus == 'OUT_OF_STOCK' or selectedColorSoldOut}">Hết hàng</c:when>
                                <c:otherwise>Thêm vào giỏ hàng</c:otherwise>
                            </c:choose>
                        </button>
                        <button id="wishlist-button"
                                class="btn btn-outline btn-full wishlist-btn"
                                type="button"
                                data-product-id="${product.id}"
                                data-product-name="${fn:escapeXml(product.name)}"
                                data-product-subtitle="${fn:escapeXml(product.categoryName)}"
                                data-product-price="${hasSale ? cfmt:format(product.salePrice) : cfmt:format(product.price)}"
                                data-product-img="${selectedMainImage != null ? selectedMainImage.path : env.concat('/images/products/default-product.avif')}">
                            <span class="wishlist-btn-content">
                                <span class="wishlist-text">Yêu thích</span>
                                <svg class="wishlist-heart-icon" viewBox="0 0 24 24" width="20" height="20" aria-hidden="true">
                                    <path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"></path>
                                </svg>
                            </span>
                            <span class="wishlist-btn-spinner" aria-hidden="true">
                                <svg class="spinner-svg" viewBox="0 0 24 24" width="22" height="22">
                                    <circle class="spinner-track" cx="12" cy="12" r="9" fill="none" stroke-width="2.5"></circle>
                                    <circle class="spinner-head" cx="12" cy="12" r="9" fill="none" stroke-width="2.5" stroke-dasharray="28 28"></circle>
                                </svg>
                            </span>
                        </button>
                    </div>

                    <div class="product-info-note">
                        <c:choose>
                            <c:when test="${hasSale}">Sản phẩm đang áp dụng ưu đãi giảm giá trực tiếp.</c:when>
                            <c:otherwise>Sản phẩm này không áp dụng cho chương trình khuyến mãi và giảm giá.</c:otherwise>
                        </c:choose>
                    </div>

                    <c:if test="${not empty product.description}">
                        <div class="product-description-block">
                            <p class="product-description">${product.description}</p>
                        </div>
                    </c:if>

                    <div class="product-summary">
                        <ul class="product-bullets">
                            <li>
                                Màu sắc hiển thị:
                                <span id="selected-color-detail">
                                    <c:if test="${not empty selectedColor}">${selectedColor.colorName}</c:if>
                                </span>
                            </li>
                            <li>Mã kiểu dáng: <c:out value="${not empty selectedVariants and not empty selectedVariants[0].sku ? selectedVariants[0].sku : product.id}" /></li>
                            <li>Quốc gia/Khu vực xuất xứ: Indonesia</li>
                        </ul>

                        
                    </div>

                    <div class="product-accordion-list">
                        <button type="button"
                                class="product-accordion-row"
                                id="delivery-returns-toggle"
                                aria-expanded="false"
                                aria-controls="delivery-returns-panel">
                            <span>Miễn phí giao hàng và trả hàng</span>
                            <i class="fas fa-chevron-down" aria-hidden="true"></i>
                        </button>
                        <div class="product-accordion-panel"
                             id="delivery-returns-panel"
                             role="region"
                             aria-labelledby="delivery-returns-toggle"
                             hidden>
                            <p>Đơn hàng từ 1,500,000₫ trở lên được miễn phí vận chuyển tiêu chuẩn.</p>
                            <p>Giao tiêu chuẩn trong 4-5 ngày làm việc</p>
                            <p>Giao nhanh trong 2-4 ngày làm việc</p>
                            <p>Đơn hàng được xử lý và giao từ Thứ Hai đến Thứ Sáu (không bao gồm ngày lễ)</p>
                            <p>Thành viên Nike được miễn phí trả hàng.</p>
                        </div>
                        <button type="button"
                                class="product-accordion-row"
                                id="reviews-toggle"
                                aria-expanded="false"
                                aria-controls="reviews-panel">
                            <span>Đánh giá (24)</span>
                            <span class="accordion-review-meta">
                                <span class="review-stars" aria-hidden="true">★★★★★</span>
                                <i class="fas fa-chevron-down" aria-hidden="true"></i>
                            </span>
                        </button>
                        <div class="product-accordion-panel" id="reviews-panel" role="region" aria-labelledby="reviews-toggle" hidden>
                            <div class="pdp-reviews-summary">
                                <div><strong>4.8 / 5.0</strong> · 24 đánh giá đã xác minh</div>
                                <div class="pdp-review-item">
                                    <div class="pdp-review-meta">Minh K. · ★★★★★ · Đã xác minh</div>
                                    <p>Form chuẩn, chất liệu hoàn thiện sắc nét và giao hàng đúng hẹn.</p>
                                </div>
                                <div class="pdp-review-item">
                                    <div class="pdp-review-meta">Thảo N. · ★★★★★ · Đã xác minh</div>
                                    <p>Đúng size, mang rất thoải mái cho hoạt động hàng ngày.</p>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </section>
        </div>
    </div>
</main>



<section class="social-section pdp-wearing-section" aria-labelledby="wearing-title">
    <div class="container">
        <div class="pdp-section-head pdp-section-head--stacked">
            <div>
                <h2 id="wearing-title">Xem Người khác diện sản phẩm này</h2>
                <p>Tải ảnh của bạn hoặc tag @Nike trên Instagram để có cơ hội được giới thiệu.</p>
            </div>
            <div class="wearing-head-actions">
                                <div class="wearing-carousel-controls">
                    <button type="button" class="carousel-arrow-btn" id="wearingPrevBtn" aria-label="Ảnh trước">
                        <i class="fas fa-chevron-left" aria-hidden="true"></i>
                    </button>
                    <button type="button" class="carousel-arrow-btn" id="wearingNextBtn" aria-label="Ảnh tiếp theo">
                        <i class="fas fa-chevron-right" aria-hidden="true"></i>
                    </button>
                </div>
            </div>
        </div>
        <div class="wearing-carousel-wrapper" id="wearingCarouselWrapper">
            <div class="wearing-track" id="wearingTrack">
                <article class="wearing-card">
                    <img src="${env}/images/social/Andre F.png" alt="Khách hàng phối sản phẩm Nike" loading="lazy">
                    <span>@andre_f</span>
                </article>
                <article class="wearing-card">
                    <img src="${env}/images/social/Browskin.png" alt="Khách hàng mang giày Nike" loading="lazy">
                    <span>@browskin</span>
                </article>
                <article class="wearing-card">
                    <img src="${env}/images/social/Bukulocal.png" alt="Phong cách thể thao Nike" loading="lazy">
                    <span>@bukulocal</span>
                </article>
                <article class="wearing-card">
                    <img src="${env}/images/social/Ceedee Lamp.png" alt="Thời trang đường phố cùng Nike" loading="lazy">
                    <span>@ceedeelamp</span>
                </article>
                <article class="wearing-card">
                    <img src="${env}/images/social/Chester Ayala.png" alt="Outfit năng động cùng giày Nike" loading="lazy">
                    <span>@chesterayala</span>
                </article>
                <article class="wearing-card">
                    <img src="${env}/images/social/DaFrontPorch.png" alt="Phối đồ cá tính với Nike" loading="lazy">
                    <span>@dafrontporch</span>
                </article>
                <article class="wearing-card">
                    <img src="${env}/images/social/ICL.png" alt="Trải nghiệm sneaker Nike" loading="lazy">
                    <span>@icl</span>
                </article>
                <article class="wearing-card">
                    <img src="${env}/images/social/Leeho.png" alt="Street style with Nike sneakers" loading="lazy">
                    <span>@leeho</span>
                </article>
                
            </div>
        </div>
    </div>
</section>

<c:if test="${not empty relatedProducts}">
<section class="pdp-related-section" aria-labelledby="pdp-related-title">
    <div class="container">
        <div class="pdp-related-head">
            <h2 id="pdp-related-title">Có thể bạn cũng thích</h2>
            <div class="wearing-carousel-controls">
                <button type="button" class="carousel-arrow-btn" id="relatedPrevBtn" aria-label="Sản phẩm trước">
                    <i class="fas fa-chevron-left" aria-hidden="true"></i>
                </button>
                <button type="button" class="carousel-arrow-btn" id="relatedNextBtn" aria-label="Sản phẩm tiếp theo">
                    <i class="fas fa-chevron-right" aria-hidden="true"></i>
                </button>
            </div>
        </div>
        <div class="pdp-related-carousel-wrapper" id="relatedCarouselWrapper">
            <div class="pdp-related-track">
                <c:forEach var="rel" items="${relatedProducts}">
                    <a class="pdp-related-card" href="${env}/product-detail?id=${rel.id}">
                        <div class="pdp-related-card__img">
                            <img src="${not empty rel.heroImg ? rel.heroImg : env.concat('/images/products/product-1.jpg')}" alt="${fn:escapeXml(rel.name)}" loading="lazy">
                        </div>
                        <div class="pdp-related-card__title"><c:out value="${rel.name}" /></div>
                        <div class="pdp-related-card__sub"><c:out value="${rel.categoryName}" /></div>
                        <div class="pdp-related-card__price">${cfmt:format(rel.hasSale ? rel.salePrice : rel.price)}</div>
                    </a>
                </c:forEach>
            </div>
        </div>
    </div>
</section>
</c:if>

<div class="pdp-mobile-sticky-cta">
    <button id="mobile-sticky-add-to-cart" class="btn btn-primary btn-full add-to-cart" type="button" <c:if test="${ssrActionDisabled}">disabled="disabled"</c:if>>
        <c:choose>
            <c:when test="${product.productStatus == 'DISCONTINUED'}">Ngừng mở bán</c:when>
            <c:when test="${product.productStatus == 'DRAFT'}">Sắp ra mắt</c:when>
            <c:when test="${product.productStatus == 'OUT_OF_STOCK' or selectedColorSoldOut}">Hết hàng</c:when>
            <c:otherwise>Thêm vào giỏ hàng</c:otherwise>
        </c:choose>
    </button>
</div>

<div class="pdp-modal-backdrop" id="pdp-zoom-modal" role="dialog" aria-modal="true" aria-label="Phóng to ảnh sản phẩm" hidden>
    <div class="pdp-modal-dialog pdp-zoom-dialog">
        <button type="button" class="pdp-modal-close" id="close-zoom-button" aria-label="Đóng ảnh phóng to">
            <i class="fas fa-times" aria-hidden="true"></i>
        </button>
        <img id="pdp-zoom-image" src="" alt="">
    </div>
</div>

<div class="pdp-modal-backdrop" id="pdp-size-guide-modal" role="dialog" aria-modal="true" aria-labelledby="size-guide-modal-title" hidden>
    <div class="pdp-modal-dialog">
        <button type="button" class="pdp-modal-close" id="close-size-guide-button" aria-label="Đóng bảng size">
            <i class="fas fa-times" aria-hidden="true"></i>
        </button>
        <h3 id="size-guide-modal-title" style="margin:0 0 8px;">Hướng dẫn chọn kích cỡ Nike</h3>
        <p style="margin:0;color:#707072;font-size:14px;">Đo chiều dài bàn chân hoặc vòng ngực/eo để chọn kích cỡ phù hợp.</p>
        <table class="pdp-size-table">
            <thead>
                <tr><th>EU (Giày)</th><th>US Nam</th><th>US Nữ</th><th>Chiều dài chân (cm)</th></tr>
            </thead>
            <tbody>
                <tr><td>EU 38.5</td><td>6</td><td>7.5</td><td>24.0</td></tr>
                <tr><td>EU 40</td><td>7</td><td>8.5</td><td>25.0</td></tr>
                <tr><td>EU 41</td><td>8</td><td>9.5</td><td>26.0</td></tr>
                <tr><td>EU 42.5</td><td>9</td><td>10.5</td><td>27.0</td></tr>
                <tr><td>EU 44</td><td>10</td><td>11.5</td><td>28.0</td></tr>
                <tr><td>EU 45</td><td>11</td><td>12.5</td><td>29.0</td></tr>
            </tbody>
        </table>
    </div>
</div>

<jsp:include page="/WEB-INF/views/user/layout/footer.jsp" />

<template id="productDetailPayload">
{
  "defaultProductImage": "${env}/images/products/default-product.avif",
  "defaultProductName": "${fn:escapeXml(product.name)}",
  "productStatus": "${fn:escapeXml(product.productStatus)}",
  "model3dUrl": "${fn:escapeXml(product.model3dUrl)}",
  "colors": [
    <c:forEach var="color" items="${product.colors}" varStatus="colorStatus">
    <c:set var="payloadColorSoldOut" value="true" />
    <c:if test="${not isProductUnavailable}">
      <c:forEach var="variant" items="${color.variants}">
        <c:if test="${variant.active and variant.stock > 0}">
          <c:set var="payloadColorSoldOut" value="false" />
        </c:if>
      </c:forEach>
    </c:if>
    {
      "id": ${color.id},
      "colorName": "${fn:escapeXml(color.colorName)}",
      "hexCode": "${fn:escapeXml(color.hexCode)}",
      "soldOut": ${payloadColorSoldOut},
      "images": [
        <c:forEach var="image" items="${color.images}" varStatus="imageStatus">
        {
          "id": ${image.id},
          "path": "${fn:escapeXml(image.path)}",
          "title": "${fn:escapeXml(image.title)}",
          "altText": "${fn:escapeXml(image.altText)}",
          "isMainForColor": ${image.isMainForColor},
          "orderIndex": ${image.orderIndex}
        }<c:if test="${!imageStatus.last}">,</c:if>
        </c:forEach>
      ],
      "variants": [
        <c:forEach var="variant" items="${color.variants}" varStatus="variantStatus">
        {
          "id": ${variant.id},
          "sku": "${fn:escapeXml(variant.sku)}",
          "size": "${fn:escapeXml(variant.size)}",
          "stock": ${variant.stock},
          "active": ${variant.active}
        }<c:if test="${!variantStatus.last}">,</c:if>
        </c:forEach>
      ]
    }<c:if test="${!colorStatus.last}">,</c:if>
    </c:forEach>
  ]
}
</template>
<jsp:include page="/WEB-INF/views/user/layout/js.jsp" />
<script src="${env}/js/customer/pages/product-detail-page.js?v=nike20261224b"></script>
</body>
</html>
