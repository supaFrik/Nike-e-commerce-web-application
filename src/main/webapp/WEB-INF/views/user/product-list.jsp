<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="cfmt" uri="/WEB-INF/tlds/currency.tld" %>
<%@ include file="/WEB-INF/views/common/variables.jsp" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<c:set var="selectedGenders" value="," />
<c:if test="${not empty paramValues.genders}">
    <c:set var="selectedGenders" value=",${fn:join(paramValues.genders, ',')}," />
</c:if>
<c:set var="selectedSizes" value="," />
<c:if test="${not empty paramValues.sizes}">
    <c:set var="selectedSizes" value=",${fn:join(paramValues.sizes, ',')}," />
</c:if>
<c:set var="selectedColors" value="," />
<c:if test="${not empty paramValues.colors}">
    <c:set var="selectedColors" value=",${fn:join(paramValues.colors, ',')}," />
</c:if>
<c:set var="selectedShoeHeights" value="," />
<c:if test="${not empty paramValues.shoeHeights}">
    <c:set var="selectedShoeHeights" value=",${fn:join(paramValues.shoeHeights, ',')}," />
</c:if>
<c:set var="selectedWidths" value="," />
<c:if test="${not empty paramValues.widths}">
    <c:set var="selectedWidths" value=",${fn:join(paramValues.widths, ',')}," />
</c:if>
<c:set var="selectedSports" value="," />
<c:if test="${not empty paramValues.sports}">
    <c:set var="selectedSports" value=",${fn:join(paramValues.sports, ',')}," />
</c:if>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>
        <c:choose>
            <c:when test="${not empty selectedCategoryName}">
                <c:out value="${selectedCategoryName}" /> | Nike VN
            </c:when>
            <c:when test="${not empty selectedType}"><c:out value="${selectedType}" /> | Nike VN</c:when>
            <c:otherwise>Men's Shoes | Nike VN</c:otherwise>
        </c:choose>
    </title>

    <jsp:include page="/WEB-INF/views/user/layout/css.jsp" />
        <link rel="stylesheet" href="${env}/css/customer/product-list/index.css">

</head>

<body>
    <jsp:include page="/WEB-INF/views/user/layout/header.jsp" />

    <!-- Main Content -->
    <main class="main" role="main" aria-labelledby="page-title">
        <div class="catalog-shell">
            <div class="product-header" role="region" aria-labelledby="page-title">
                <div class="product-title-section">
                    <h1 class="product-title" id="page-title">
                        <span id="page-title-label">
                            <c:choose>
                                <c:when test="${not empty selectedCategoryName}">
                                    <c:out value="${selectedCategoryName}"/>
                                </c:when>
                                <c:when test="${not empty selectedType}"><c:out value="${selectedType}"/></c:when>
                                <c:otherwise>Tất cả</c:otherwise>
                            </c:choose>
                        </span>
                        <span id="page-title-count"><c:out value=" ${totalProducts}"/></span>
                    </h1>
                    <div class="mobile-category-tabs" role="navigation" aria-label="Product categories">
                        <c:forEach var="cat" items="${categories}">
                            <a href="${env}/products/list?categoryId=${cat.id}<c:if test='${not empty sort}'>&amp;sort=${sort}</c:if>"
                               data-category-link="true"
                               data-category-id="${cat.id}"
                               class="mobile-category-tab<c:if test='${cat.id == selectedCategoryId}'> active</c:if>">
                                <c:out value="${cat.name}"/>
                            </a>
                        </c:forEach>
                    </div>
                </div>
                <div class="header-controls" role="group" aria-label="Page controls">
                    <div class="mobile-filter-chip-track" aria-label="Mobile sort and filter chips">
                    <button class="mobile-filter-btn" type="button" data-mobile-filters-toggle="open" style="display: none;"
                            aria-label="Hiển thị bộ lọc" aria-describedby="mobile-filter-desc">
                        <i class="fas fa-filter" aria-hidden="true"></i>
                        Bộ lọc
                    </button>
                    <span id="mobile-filter-desc" class="sr-only">Mở thanh bộ lọc để thu hẹp danh sách sản phẩm</span>
                    <button class="hide-filters-btn" type="button" aria-label="Chuyển đổi hiển thị bộ lọc"
                            aria-describedby="hide-filters-desc">
                        <span class="hide-filters-label">Ẩn bộ lọc</span>
                        <svg aria-hidden="true" class="icon-filter-ds" focusable="false" viewBox="0 0 24 24" role="img" width="24px" height="24px" fill="none">
    <path stroke="currentColor" stroke-width="1.5" d="M21 8.25H10m-5.25 0H3"></path>
    <path stroke="currentColor" stroke-width="1.5" d="M7.5 6v0a2.25 2.25 0 100 4.5 2.25 2.25 0 000-4.5z" clip-rule="evenodd"></path>
    <path stroke="currentColor" stroke-width="1.5" d="M3 15.75h10.75m5 0H21"></path>
    <path stroke="currentColor" stroke-width="1.5" d="M16.5 13.5v0a2.25 2.25 0 100 4.5 2.25 2.25 0 000-4.5z" clip-rule="evenodd"></path>
  </svg>
                    </button>
                    <span id="hide-filters-desc" class="sr-only">Ẩn hoặc hiện bảng bộ lọc sản phẩm</span>
                    <div class="sort-by-btn" id="sortByBtn">
                        <button id="sort-toggle" class="sort-btn" type="button" aria-haspopup="listbox" aria-expanded="false" aria-controls="sort-options">
                            Sắp xếp theo
                            <svg id="sort-arrow" width="20" height="20" class="sort-arrow-icon" viewBox="0 0 20 20"><path d="M6 8l4 4 4-4" stroke="currentColor" stroke-width="2" fill="none"/></svg>
                        </button>
                        <form id="sort-form" method="GET" action="${env}/products/list">
                            <ul id="sort-options" class="sort-options" role="listbox" tabindex="-1">
                                <li class="sort-option${param.sort == 'newest' || empty param.sort ? ' active' : ''}" data-value="newest" role="option" aria-selected="${param.sort == 'newest' || empty param.sort ? 'true' : 'false'}">Mới nhất</li>
                                <li class="sort-option${param.sort == 'price_desc' ? ' active' : ''}" data-value="price_desc" role="option" aria-selected="${param.sort == 'price_desc' ? 'true' : 'false'}">Giá cao nhất</li>
                                <li class="sort-option${param.sort == 'price_asc' ? ' active' : ''}" data-value="price_asc" role="option" aria-selected="${param.sort == 'price_asc' ? 'true' : 'false'}">Giá thấp nhất</li>
                            </ul>
                            <input type="hidden" name="sort" id="sort-input" value="${not empty sort ? sort : 'newest'}" />
                            <c:if test="${not empty selectedCategoryId}">
                                <input type="hidden" name="categoryId" value="${selectedCategoryId}" />
                            </c:if>
                            <c:if test="${not empty selectedType}"><input type="hidden" name="type" value="${fn:escapeXml(selectedType)}" /></c:if>
                            <c:forEach var="segment" items="${paramValues.segments}">
                                <input type="hidden" name="segments" value="${segment}" />
                            </c:forEach>
                            <c:forEach var="gender" items="${paramValues.genders}">
                                <input type="hidden" name="genders" value="${gender}" />
                            </c:forEach>
                            <c:if test="${param.sale == 'true'}">
                                <input type="hidden" name="sale" value="true" />
                            </c:if>
                            <c:forEach var="size" items="${paramValues.sizes}">
                                <input type="hidden" name="sizes" value="${size}" />
                            </c:forEach>
                            <c:forEach var="color" items="${paramValues.colors}">
                                <input type="hidden" name="colors" value="${color}" />
                            </c:forEach>
                            <c:forEach var="shoeHeight" items="${paramValues.shoeHeights}">
                                <input type="hidden" name="shoeHeights" value="${shoeHeight}" />
                            </c:forEach>
                            <c:forEach var="width" items="${paramValues.widths}">
                                <input type="hidden" name="widths" value="${width}" />
                            </c:forEach>
                            <c:forEach var="sport" items="${paramValues.sports}">
                                <input type="hidden" name="sports" value="${sport}" />
                            </c:forEach>
                            <c:forEach var="pr" items="${paramValues.priceRanges}">
                                <input type="hidden" name="priceRanges" value="${pr}" />
                            </c:forEach>
                        </form>
                    </div>
                    <button class="mobile-filter-chip" type="button" data-mobile-filter-target="gender">Giới tính</button>
                    <button class="mobile-filter-chip" type="button" data-mobile-filter-target="price">Khoảng giá</button>
                    <button class="mobile-filter-chip" type="button" data-mobile-filter-target="sale">Giảm giá</button>
                    <button class="mobile-filter-chip" type="button" data-mobile-filter-target="size">Kích cỡ</button>
                    <button class="mobile-filter-chip" type="button" data-mobile-filter-target="colour">Màu sắc</button>
                    <button class="mobile-filter-chip" type="button" data-mobile-filter-target="sports">Thể thao</button>
                    </div>
                    <span id="sort-desc" class="sr-only">Change the order products are displayed</span>
                </div>
            </div>
            <div class="product-listing">
            <div class="sidebar" role="complementary" aria-labelledby="filters-title">
                <!-- Nike-style sidebar categories -->
                <div class="left-nav-categories" role="navigation" aria-labelledby="categories-title">
                    <div class="left-nav-container">
                        <div class="categories__content">
                            <h2 id="categories-title" class="sr-only">Danh mục sản phẩm</h2>
                            <c:forEach var="cat" items="${categories}">
                                <a href="${env}/products/list?categoryId=${cat.id}<c:if test='${not empty sort}'>&amp;sort=${sort}</c:if>"
                                   data-category-link="true"
                                   data-category-id="${cat.id}"
                                   class="categories__item<c:if test='${cat.id == selectedCategoryId}'> active</c:if>"
                                   aria-describedby="${cat.id}-desc">
                                    <c:out value="${cat.name}"/>
                                    <span id="${cat.id}-desc" class="sr-only">Browse <c:out value='${cat.name}'/> collection</span>
                                </a>
                            </c:forEach>
                            <a href="${env}/products/list?type=Lifestyle<c:if test='${not empty sort}'>&amp;sort=${sort}</c:if>" class="categories__item<c:if test='${selectedType == "Lifestyle"}'> active</c:if>">Thời trang</a>
                            <a href="${env}/products/list?type=Running<c:if test='${not empty sort}'>&amp;sort=${sort}</c:if>" class="categories__item<c:if test='${selectedType == "Running"}'> active</c:if>">Chạy bộ</a>
                            <a href="${env}/products/list?type=Basketball<c:if test='${not empty sort}'>&amp;sort=${sort}</c:if>" class="categories__item<c:if test='${selectedType == "Basketball"}'> active</c:if>">Bóng rổ</a>
                            <a href="${env}/products/list?type=Football<c:if test='${not empty sort}'>&amp;sort=${sort}</c:if>" class="categories__item<c:if test='${selectedType == "Football"}'> active</c:if>">Bóng đá</a>
                            <a href="${env}/products/list?type=Training<c:if test='${not empty sort}'>&amp;sort=${sort}</c:if>" class="categories__item<c:if test='${selectedType == "Training"}'> active</c:if>">Tập luyện &amp; Gym</a>
                            <a href="${env}/products/list?type=Skateboarding<c:if test='${not empty sort}'>&amp;sort=${sort}</c:if>" class="categories__item<c:if test='${selectedType == "Skateboarding"}'> active</c:if>">Trượt ván</a>
                            <a href="${env}/products/list?type=Golf<c:if test='${not empty sort}'>&amp;sort=${sort}</c:if>" class="categories__item<c:if test='${selectedType == "Golf"}'> active</c:if>">Golf</a>
                            <a href="${env}/products/list?type=Tennis<c:if test='${not empty sort}'>&amp;sort=${sort}</c:if>" class="categories__item<c:if test='${selectedType == "Tennis"}'> active</c:if>">Quần vợt</a>
                            <a href="${env}/products/list?type=Yoga<c:if test='${not empty sort}'>&amp;sort=${sort}</c:if>" class="categories__item<c:if test='${selectedType == "Yoga"}'> active</c:if>">Yoga</a>
                        </div>
                    </div>
                </div>

                <aside class="filters" id="left-nav" role="region" aria-labelledby="filters-title">
                    <div class="filters-inner">
                        <c:if test="${hasActiveFilters}">
                            <a href="${env}/products/list" class="filter-clear-link">Xóa bộ lọc</a>
                        </c:if>
                        <form id="catalog-filter-form" method="GET" action="${env}/products/list" aria-label="Product filters">
                            <h2 id="filters-title" class="sr-only">Filter Products</h2>
                            <input type="hidden" name="sort" value="${not empty sort ? sort : 'newest'}" id="catalog-sort-input" />
                            <c:if test="${not empty selectedCategoryId}">
                                <input type="hidden" name="categoryId" value="${selectedCategoryId}" />
                            </c:if>
                            <c:if test="${not empty selectedType}"><input type="hidden" name="type" value="${fn:escapeXml(selectedType)}" /></c:if>
                            <c:forEach var="segment" items="${paramValues.segments}">
                                <input type="hidden" name="segments" value="${segment}" />
                            </c:forEach>
                            <div class="filter-group" role="group" aria-label="Product filtering options">
                                <div class="filters-group__wrapper">
                                    <c:set var="genderOpen" value="${not empty selectedGenders or not empty selectedSegments}" />
                                    <div class="${genderOpen ? 'filters-group__open' : 'filters-group__close'}" data-mobile-filter-key="gender" aria-expanded="${genderOpen}">
                                        <span class="filters-group-btn">
                                            <div aria-expanded="${genderOpen}" aria-label="Filter by gender" role="button"
                                                 class="trigger-content" tabindex="0" aria-describedby="gender-filter-desc">
                                                <div class="trigger-content__label">
                                                    Giới tính
                                                    <span class="filter-group_count"></span>
                                                </div>
                                                <svg viewBox="0 0 1024 1024" class="icon" xmlns="http://www.w3.org/2000/svg" fill="#000000" aria-hidden="true">
                                                    <path fill="#000000" d="M488.832 344.32l-339.84 356.672a32 32 0 000 44.16l.384.384a29.44 29.44 0 0042.688 0l320-335.872 319.872 335.872a29.44 29.44 0 0042.688 0l.384-.384a32 32 0 000-44.16L535.168 344.32a32 32 0 00-46.336 0z"></path>
                                                </svg>
                                            </div>
                                            <span id="gender-filter-desc" class="sr-only">Click to expand gender filter options</span>
                                        </span>
                                        <div class="filter-panel" data-filter-panel <c:if test="${not genderOpen}">hidden</c:if>>
                                            <label class="filter-option">
                                                <input type="checkbox" name="genders" value="MEN" <c:if test="${fn:contains(selectedGenders, ',MEN,')}">checked</c:if>>
                                                <span class="pseudo-checkbox" aria-hidden="true"></span>
                                                <span>Nam</span>
                                            </label>
                                            <label class="filter-option">
                                                <input type="checkbox" name="genders" value="WOMEN" <c:if test="${fn:contains(selectedGenders, ',WOMEN,')}">checked</c:if>>
                                                <span class="pseudo-checkbox" aria-hidden="true"></span>
                                                <span>Nữ</span>
                                            </label>
                                            <label class="filter-option">
                                                <input type="checkbox" name="genders" value="KIDS" <c:if test="${fn:contains(selectedGenders, ',KIDS,') or fn:contains(selectedSegments, ',KIDS,')}">checked</c:if>>
                                                <span class="pseudo-checkbox" aria-hidden="true"></span>
                                                <span>Trẻ em</span>
                                            </label>
                                            <label class="filter-option">
                                                <input type="checkbox" name="genders" value="UNISEX" <c:if test="${fn:contains(selectedGenders, ',UNISEX,')}">checked</c:if>>
                                                <span class="pseudo-checkbox" aria-hidden="true"></span>
                                                <span>Unisex</span>
                                            </label>
                                        </div>
                                    </div>
                                    <c:set var="priceOpen" value="${not empty selectedPriceRanges}" />
                                    <div class="${priceOpen ? 'filters-group__open' : 'filters-group__close'}" data-mobile-filter-key="price" aria-expanded="${priceOpen}">
                                        <span class="filters-group-btn">
                                            <div aria-expanded="${priceOpen}" aria-label="Lọc theo khoảng giá" role="button"
                                                 class="trigger-content" tabindex="0">
                                                <div class="trigger-content__label">
                                                    Khoảng giá
                                                    <span class="filter-group_count"></span>
                                                </div>
                                                <svg viewBox="0 0 1024 1024" class="icon" xmlns="http://www.w3.org/2000/svg" fill="#000000" aria-hidden="true">
                                                    <path fill="#000000" d="M488.832 344.32l-339.84 356.672a32 32 0 000 44.16l.384.384a29.44 29.44 0 0042.688 0l320-335.872 319.872 335.872a29.44 29.44 0 0042.688 0l.384-.384a32 32 0 000-44.16L535.168 344.32a32 32 0 00-46.336 0z"></path>
                                                </svg>
                                            </div>
                                        </span>
                                        <div class="filter-panel" data-filter-panel <c:if test="${not priceOpen}">hidden</c:if>>
                                            <label class="filter-option">
                                                <input type="checkbox" name="priceRanges" value="UNDER_2M" <c:if test="${fn:contains(selectedPriceRanges, ',UNDER_2M,')}">checked</c:if>>
                                                <span class="pseudo-checkbox" aria-hidden="true"></span>
                                                <span>Dưới 2.000.000₫</span>
                                            </label>
                                            <label class="filter-option">
                                                <input type="checkbox" name="priceRanges" value="2M_4M" <c:if test="${fn:contains(selectedPriceRanges, ',2M_4M,')}">checked</c:if>>
                                                <span class="pseudo-checkbox" aria-hidden="true"></span>
                                                <span>2.000.000₫ – 4.000.000₫</span>
                                            </label>
                                            <label class="filter-option">
                                                <input type="checkbox" name="priceRanges" value="4M_6M" <c:if test="${fn:contains(selectedPriceRanges, ',4M_6M,')}">checked</c:if>>
                                                <span class="pseudo-checkbox" aria-hidden="true"></span>
                                                <span>4.000.000₫ – 6.000.000₫</span>
                                            </label>
                                            <label class="filter-option">
                                                <input type="checkbox" name="priceRanges" value="OVER_6M" <c:if test="${fn:contains(selectedPriceRanges, ',OVER_6M,')}">checked</c:if>>
                                                <span class="pseudo-checkbox" aria-hidden="true"></span>
                                                <span>Trên 6.000.000₫</span>
                                            </label>
                                        </div>
                                    </div>
                                    <c:set var="saleOpen" value="${param.sale == 'true'}" />
                                    <div class="${saleOpen ? 'filters-group__open' : 'filters-group__close'}" data-mobile-filter-key="sale" aria-expanded="${saleOpen}">
                                        <span class="filters-group-btn">
                                            <div aria-expanded="${saleOpen}" aria-label="Filter by sale offers" role="button"
                                                 class="trigger-content" tabindex="0" aria-describedby="sale-filter-desc">
                                                <div class="trigger-content__label">
                                                    Ưu đãi &amp; Giảm giá
                                                    <span class="filter-group_count"></span>
                                                </div>
                                                <svg viewBox="0 0 1024 1024" class="icon" xmlns="http://www.w3.org/2000/svg" fill="#000000" aria-hidden="true">
                                                    <path fill="#000000" d="M488.832 344.32l-339.84 356.672a32 32 0 000 44.16l.384.384a29.44 29.44 0 0042.688 0l320-335.872 319.872 335.872a29.44 29.44 0 0042.688 0l.384-.384a32 32 0 000-44.16L535.168 344.32a32 32 0 00-46.336 0z"></path>
                                                </svg>
                                            </div>
                                            <span id="sale-filter-desc" class="sr-only">Click to expand sale filter options</span>
                                        </span>
                                        <div class="filter-panel" data-filter-panel <c:if test="${not saleOpen}">hidden</c:if>>
                                            <label class="filter-option">
                                                <input type="checkbox" name="sale" value="true" <c:if test="${param.sale == 'true'}">checked</c:if>>
                                                <span class="pseudo-checkbox" aria-hidden="true"></span>
                                                <span>Giảm giá</span>
                                            </label>
                                        </div>
                                    </div>
                                    <c:set var="sizeOpen" value="${not empty selectedSizes}" />
                                    <div class="${sizeOpen ? 'filters-group__open' : 'filters-group__close'}" data-mobile-filter-key="size" aria-expanded="${sizeOpen}">
                                        <span class="filters-group-btn">
                                            <div aria-expanded="${sizeOpen}" aria-label="Filter by shoe size" role="button"
                                                 class="trigger-content" tabindex="0" aria-describedby="size-filter-desc">
                                                <div class="trigger-content__label">
                                                    Kích cỡ
                                                    <span class="filter-group_count"></span>
                                                </div>
                                                <svg viewBox="0 0 1024 1024" class="icon" xmlns="http://www.w3.org/2000/svg" fill="#000000" aria-hidden="true">
                                                    <path fill="#000000" d="M488.832 344.32l-339.84 356.672a32 32 0 000 44.16l.384.384a29.44 29.44 0 0042.688 0l320-335.872 319.872 335.872a29.44 29.44 0 0042.688 0l.384-.384a32 32 0 000-44.16L535.168 344.32a32 32 0 00-46.336 0z"></path>
                                                </svg>
                                            </div>
                                            <span id="size-filter-desc" class="sr-only">Click to expand size filter options</span>
                                        </span>
                                        <div class="filter-panel filter-panel--sizes" data-filter-panel <c:if test="${not sizeOpen}">hidden</c:if>>
                                            <c:choose>
                                                <c:when test="${not empty availableSizes}">
                                                    <c:forEach var="sizeOption" items="${availableSizes}">
                                                        <c:set var="sizeToken" value=",${sizeOption}," />
                                                        <label class="filter-size-pill">
                                                            <input type="checkbox" name="sizes" value="${sizeOption}" <c:if test="${fn:contains(selectedSizes, sizeToken)}">checked</c:if>>
                                                            <span><c:out value="${sizeOption}" /></span>
                                                        </label>
                                                    </c:forEach>
                                                </c:when>
                                                <c:otherwise>
                                                    <p class="filter-note">Chưa có kích cỡ khả dụng.</p>
                                                </c:otherwise>
                                            </c:choose>
                                        </div>
                                    </div>
                                    <c:set var="colorOpen" value="${not empty selectedColors}" />
                                    <div class="${colorOpen ? 'filters-group__open' : 'filters-group__close'}" data-mobile-filter-key="colour" aria-expanded="${colorOpen}">
                                        <span class="filters-group-btn">
                                            <div aria-expanded="${colorOpen}" aria-label="Lọc theo màu sắc" role="button"
                                                 class="trigger-content" tabindex="0" aria-describedby="colour-filter-desc">
                                                <div class="trigger-content__label">
                                                    Màu sắc
                                                    <span class="filter-group_count"></span>
                                                </div>
                                                <svg viewBox="0 0 1024 1024" class="icon" xmlns="http://www.w3.org/2000/svg" fill="#000000" aria-hidden="true">
                                                    <path fill="#000000" d="M488.832 344.32l-339.84 356.672a32 32 0 000 44.16l.384.384a29.44 29.44 0 0042.688 0l320-335.872 319.872 335.872a29.44 29.44 0 0042.688 0l.384-.384a32 32 0 000-44.16L535.168 344.32a32 32 0 00-46.336 0z"></path>
                                                </svg>
                                            </div>
                                            <span id="colour-filter-desc" class="sr-only">Click to expand colour filter options</span>
                                        </span>
                                        <div class="filter-panel filter-panel--colors" data-filter-panel <c:if test="${not colorOpen}">hidden</c:if>>
                                            <c:forEach var="colorOption" items="${availableColors}">
                                                <c:set var="colorToken" value=",${colorOption}," />
                                                <c:set var="isLightColor" value="${colorOption == 'White' or colorOption == 'Yellow'}" />
                                                <label class="filter-color-tile${isLightColor ? ' is-light' : ''}">
                                                    <input type="checkbox" name="colors" value="${colorOption}" <c:if test="${fn:contains(selectedColors, colorToken)}">checked</c:if>>
                                                    <span class="filter-color-swatch" style="background-color:${colorOption == 'White' ? '#F5F5F5' : colorOption};"></span>
                                                    <span class="filter-color-label"><c:choose><c:when test="${colorOption == 'Black'}">Đen</c:when><c:when test="${colorOption == 'White'}">Trắng</c:when><c:when test="${colorOption == 'Grey'}">Xám</c:when><c:when test="${colorOption == 'Red'}">Đỏ</c:when><c:when test="${colorOption == 'Blue'}">Xanh dương</c:when><c:when test="${colorOption == 'Green'}">Xanh lá</c:when><c:when test="${colorOption == 'Yellow'}">Vàng</c:when><c:when test="${colorOption == 'Orange'}">Cam</c:when><c:when test="${colorOption == 'Pink'}">Hồng</c:when><c:when test="${colorOption == 'Purple'}">Tím</c:when><c:when test="${colorOption == 'Brown'}">Nâu</c:when><c:otherwise><c:out value="${colorOption}" /></c:otherwise></c:choose></span>
                                                </label>
                                            </c:forEach>
                                        </div>
                                    </div>
                                    <c:set var="sportsOpen" value="${not empty selectedSports}" />
                                    <div class="${sportsOpen ? 'filters-group__open' : 'filters-group__close'}" data-mobile-filter-key="sports" aria-expanded="${sportsOpen}">
                                        <span class="filters-group-btn">
                                            <div aria-expanded="${sportsOpen}" aria-label="Filter by sport" role="button"
                                                 class="trigger-content" tabindex="0" aria-describedby="sports-filter-desc">
                                                <div class="trigger-content__label">
                                                    Môn thể thao
                                                    <span class="filter-group_count"></span>
                                                </div>
                                                <svg viewBox="0 0 1024 1024" class="icon" xmlns="http://www.w3.org/2000/svg" fill="#000000" aria-hidden="true">
                                                    <path fill="#000000" d="M488.832 344.32l-339.84 356.672a32 32 0 000 44.16l.384.384a29.44 29.44 0 0042.688 0l320-335.872 319.872 335.872a29.44 29.44 0 0042.688 0l.384-.384a32 32 0 000-44.16L535.168 344.32a32 32 0 00-46.336 0z"></path>
                                                </svg>
                                            </div>
                                            <span id="sports-filter-desc" class="sr-only">Click to expand sports filter options</span>
                                        </span>
                                        <div class="filter-panel" data-filter-panel <c:if test="${not sportsOpen}">hidden</c:if>>
                                            <label class="filter-option">
                                                <input type="checkbox" name="sports" value="Lifestyle" <c:if test="${fn:contains(selectedSports, ',Lifestyle,')}">checked</c:if>>
                                                <span class="pseudo-checkbox" aria-hidden="true"></span>
                                                <span>Thời trang</span>
                                            </label>
                                            <label class="filter-option">
                                                <input type="checkbox" name="sports" value="Running" <c:if test="${fn:contains(selectedSports, ',Running,')}">checked</c:if>>
                                                <span class="pseudo-checkbox" aria-hidden="true"></span>
                                                <span>Chạy bộ</span>
                                            </label>
                                            <label class="filter-option">
                                                <input type="checkbox" name="sports" value="Training" <c:if test="${fn:contains(selectedSports, ',Training,')}">checked</c:if>>
                                                <span class="pseudo-checkbox" aria-hidden="true"></span>
                                                <span>Tập luyện &amp; Gym</span>
                                            </label>
                                            <label class="filter-option">
                                                <input type="checkbox" name="sports" value="Basketball" <c:if test="${fn:contains(selectedSports, ',Basketball,')}">checked</c:if>>
                                                <span class="pseudo-checkbox" aria-hidden="true"></span>
                                                <span>Bóng rổ</span>
                                            </label>
                                            <label class="filter-option filter-option--more" hidden>
                                                <input type="checkbox" name="sports" value="Football" <c:if test="${fn:contains(selectedSports, ',Football,')}">checked</c:if>>
                                                <span class="pseudo-checkbox" aria-hidden="true"></span>
                                                <span>Bóng đá</span>
                                            </label>
                                            <label class="filter-option filter-option--more" hidden>
                                                <input type="checkbox" name="sports" value="Tennis" <c:if test="${fn:contains(selectedSports, ',Tennis,')}">checked</c:if>>
                                                <span class="pseudo-checkbox" aria-hidden="true"></span>
                                                <span>Quần vợt</span>
                                            </label>
                                            <label class="filter-option filter-option--more" hidden>
                                                <input type="checkbox" name="sports" value="Skateboarding" <c:if test="${fn:contains(selectedSports, ',Skateboarding,')}">checked</c:if>>
                                                <span class="pseudo-checkbox" aria-hidden="true"></span>
                                                <span>Trượt ván</span>
                                            </label>
                                            <label class="filter-option filter-option--more" hidden>
                                                <input type="checkbox" name="sports" value="Yoga" <c:if test="${fn:contains(selectedSports, ',Yoga,')}">checked</c:if>>
                                                <span class="pseudo-checkbox" aria-hidden="true"></span>
                                                <span>Yoga</span>
                                            </label>
                                            <label class="filter-option filter-option--more" hidden>
                                                <input type="checkbox" name="sports" value="Golf" <c:if test="${fn:contains(selectedSports, ',Golf,')}">checked</c:if>>
                                                <span class="pseudo-checkbox" aria-hidden="true"></span>
                                                <span>Golf</span>
                                            </label>
                                            <button class="filter-more-btn" type="button" data-sports-toggle="false">+Xem thêm</button>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </form>
                    </div>
                </aside>
            </div>
            <div class="product-list-content">
                <!-- Product List header -->
                <div class="product-header product-header-legacy" hidden aria-hidden="true" role="region" aria-labelledby="page-title-legacy">
                    <div class="product-title-section">
                        <h1 class="product-title" id="page-title-legacy">
                            <span id="page-title-label-legacy">
                                <c:choose>
                                    <c:when test="${not empty selectedCategoryName}">
                                        <c:out value="${selectedCategoryName}"/>
                                    </c:when>
                                    <c:when test="${not empty selectedType}"><c:out value="${selectedType}"/></c:when>
                                <c:otherwise>Tất cả</c:otherwise>
                                </c:choose>
                            </span>
                            <span id="page-title-count-legacy"><c:out value=" ${totalProducts}"/></span>
                        </h1>
                    </div>
                    <div class="header-controls" role="group" aria-label="Page controls">
                        <button class="mobile-filter-btn" type="button" data-mobile-filters-toggle="open" style="display: none;"
                                aria-label="Hiển thị bộ lọc" aria-describedby="mobile-filter-desc">
                            <i class="fas fa-filter" aria-hidden="true"></i>
                        Bộ lọc
                    </button>
                        <span id="mobile-filter-desc" class="sr-only">Mở thanh bộ lọc để thu hẹp danh sách sản phẩm</span>
                        <button class="hide-filters-btn" type="button" aria-label="Chuyển đổi hiển thị bộ lọc"
                                aria-describedby="hide-filters-desc">
                            <span class="hide-filters-label">Ẩn bộ lọc</span>
                            <svg aria-hidden="true" class="icon-filter-ds" focusable="false" viewBox="0 0 24 24" role="img" width="24px" height="24px" fill="none">
    <path stroke="currentColor" stroke-width="1.5" d="M21 8.25H10m-5.25 0H3"></path>
    <path stroke="currentColor" stroke-width="1.5" d="M7.5 6v0a2.25 2.25 0 100 4.5 2.25 2.25 0 000-4.5z" clip-rule="evenodd"></path>
    <path stroke="currentColor" stroke-width="1.5" d="M3 15.75h10.75m5 0H21"></path>
    <path stroke="currentColor" stroke-width="1.5" d="M16.5 13.5v0a2.25 2.25 0 100 4.5 2.25 2.25 0 000-4.5z" clip-rule="evenodd"></path>
  </svg>
                        </button>
                        <span id="hide-filters-desc" class="sr-only">Ẩn hoặc hiện bảng bộ lọc sản phẩm</span>
                        <div class="sort-by-btn" id="sortByBtnLegacy">
                            <button id="sort-toggle-legacy" class="sort-btn" type="button" aria-haspopup="listbox" aria-expanded="false" aria-controls="sort-options-legacy">
                                Sắp xếp theo
                                <svg id="sort-arrow-legacy" width="20" height="20" class="sort-arrow-icon" viewBox="0 0 20 20"><path d="M6 8l4 4 4-4" stroke="currentColor" stroke-width="2" fill="none"/></svg>
                            </button>
                            <form id="sort-form-legacy" method="GET" action="${env}/products/list">
                                <ul id="sort-options-legacy" class="sort-options" role="listbox" tabindex="-1">
                                    <li class="sort-option${param.sort == 'newest' || empty param.sort ? ' active' : ''}" data-value="newest" role="option" aria-selected="${param.sort == 'newest' || empty param.sort ? 'true' : 'false'}">Mới nhất</li>
                                    <li class="sort-option${param.sort == 'price_desc' ? ' active' : ''}" data-value="price_desc" role="option" aria-selected="${param.sort == 'price_desc' ? 'true' : 'false'}">Giá: Cao → Thấp</li>
                                    <li class="sort-option${param.sort == 'price_asc' ? ' active' : ''}" data-value="price_asc" role="option" aria-selected="${param.sort == 'price_asc' ? 'true' : 'false'}">Giá: Thấp → Cao</li>
                                </ul>
                                <input type="hidden" name="sort" id="sort-input-legacy" value="${not empty sort ? sort : 'newest'}" />
                                <c:if test="${not empty selectedCategoryId}">
                                    <input type="hidden" name="categoryId" value="${selectedCategoryId}" />
                                </c:if>
                                <c:if test="${not empty selectedType}"><input type="hidden" name="type" value="${fn:escapeXml(selectedType)}" /></c:if>
                            <c:forEach var="segment" items="${paramValues.segments}">
                                    <input type="hidden" name="segments" value="${segment}" />
                                </c:forEach>
                                <c:forEach var="gender" items="${paramValues.genders}">
                                    <input type="hidden" name="genders" value="${gender}" />
                                </c:forEach>
                                <c:if test="${param.sale == 'true'}">
                                    <input type="hidden" name="sale" value="true" />
                                </c:if>
                                <c:forEach var="size" items="${paramValues.sizes}">
                                    <input type="hidden" name="sizes" value="${size}" />
                                </c:forEach>
                                <c:forEach var="color" items="${paramValues.colors}">
                                    <input type="hidden" name="colors" value="${color}" />
                                </c:forEach>
                                <c:forEach var="shoeHeight" items="${paramValues.shoeHeights}">
                                    <input type="hidden" name="shoeHeights" value="${shoeHeight}" />
                                </c:forEach>
                                <c:forEach var="width" items="${paramValues.widths}">
                                    <input type="hidden" name="widths" value="${width}" />
                                </c:forEach>
                                <c:forEach var="sport" items="${paramValues.sports}">
                                    <input type="hidden" name="sports" value="${sport}" />
                                </c:forEach>
                            </form>
                        </div>
                        <span id="sort-desc" class="sr-only">Change the order products are displayed</span>
                    </div>
                </div>

                <section aria-labelledby="products-section-title">
                    <h2 id="products-section-title" class="sr-only">Product List</h2>
                    <!-- Product Grid -->
                    <div class="product-grid__items" id="skip-to-content" role="region"
                         aria-labelledby="products-section-title" aria-live="polite">
                        <c:choose>
                            <c:when test="${empty products}">
                                <div style="padding:2rem; text-align:center; color:red; font-weight:bold;">
                                    Không tìm thấy sản phẩm.
                                </div>
                            </c:when>
                            <c:otherwise>
                                <c:forEach var="product" items="${products}" varStatus="status">
                                    <div class="product-card product-grid__card" data-testid="product-card"
                                         data-product-card="true"
                                         data-price="${product.hasSale ? product.salePrice : product.price}"
                                         data-has-sale="${product.hasSale}"
                                         role="article" aria-labelledby="product-${status.index + 1}-title">
                                        <div class="product-card__body" data-testid="product-card__body">
                                            <figure>
                                                <a aria-label="${product.name}" href="${env}/product-detail?id=${product.id}"
                                                   class="product-card__img-link-overlay" data-testid="product-card-img-link-overlay"
                                                   aria-describedby="product-${status.index + 1}-desc">
                                                        <div class="wall-image-loader content-card__image" data-testid="wall-image-loader">
                                                        <c:if test="${not empty product.model3dUrl}">
                                                            <span class="product-card__badge-3d" data-testid="product-card-3d-badge" aria-label="Có mô hình 3D" title="Xem mô hình 3D">
                                                                <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                                                    <path d="M12 2 3 7v10l9 5 9-5V7l-9-5z"/>
                                                                    <path d="M3 7l9 5 9-5"/>
                                                                    <path d="M12 12v10"/>
                                                                </svg>
                                                                <span>3D</span>
                                                            </span>
                                                        </c:if>
                                                        <c:choose>
                                                            <c:when test="${not empty product.heroImg}">
                                                                <img src="${product.heroImg}"
                                                                     alt="${product.name}" loading="lazy"
                                                                     aria-describedby="product-${status.index + 1}-desc">
                                                            </c:when>
                                                            <c:otherwise>
                                                                <img src="${env}/images/products/product-1.jpg"
                                                                     alt="${product.name}" loading="lazy"
                                                                     aria-describedby="product-${status.index + 1}-desc">
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </div>
                                                </a>
                                                <c:if test="${not empty product.colorThumbnails}">
                                                    <div class="product-card__color-thumbs" data-color-thumbs>
                                                        <c:forEach var="thumb" items="${product.colorThumbnails}" varStatus="st">
                                                            <c:if test="${st.index < 5}">
                                                                <button type="button"
                                                                        class="product-card__color-thumb${st.index == 0 ? ' is-active' : ''}"
                                                                        data-thumb-src="${fn:escapeXml(thumb.imageUrl)}"
                                                                        aria-label="${fn:escapeXml(thumb.colorName)}">
                                                                    <img src="${fn:escapeXml(thumb.imageUrl)}" alt="${fn:escapeXml(thumb.colorName)}" loading="lazy">
                                                                </button>
                                                            </c:if>
                                                        </c:forEach>
                                                        <c:if test="${fn:length(product.colorThumbnails) > 5}">
                                                            <span class="product-card__color-more">+${fn:length(product.colorThumbnails) - 5}</span>
                                                        </c:if>
                                                    </div>
                                                </c:if>
                                                <div class="product-card__info">
                                                    <div class="product_msg_info">
                                                        <div class="product-card__messaging" role="status" aria-label="Product status">
                                                            <c:out value="${product.status.displayName}" />
                                                        </div>
                                                        <div class="product-card__titles">
                                                            <div class="product-card__title" id="product-${status.index + 1}-title">
                                                                ${product.name}
                                                            </div>
                                                            <div class="product-card__subtitle" id="product-${status.index + 1}-desc">
                                                                <c:out value="${product.categoryName}" />
                                                            </div>
                                                        </div>
                                                    </div>
                                                </div>
                                                <div class="product-card__price-wrapper">
                                                    <div class="product-card__price-container">
                                                        <div class="product-card__price" data-testid="product-card__price">
                                                            <c:choose>
                                                                <c:when test="${product.hasSale}">
                                                                    <span class="sale-price">
                                                                        ${cfmt:format(product.salePrice)}
                                                                    </span>
                                                                    <span class="orig-price" style="text-decoration:line-through; color:#777; margin-left:4px;">
                                                                        ${cfmt:format(product.price)}
                                                                    </span>
                                                                </c:when>
                                                                <c:otherwise>
                                                                    ${cfmt:format(product.price)}
                                                                </c:otherwise>
                                                            </c:choose>
                                                        </div>
                                                    </div>
                                                </div>
                                            </figure>
                                        </div>
                                    </div>
                                </c:forEach>
                            </c:otherwise>
                        </c:choose>
                    </div>
                    <div id="infinite-scroll-state" data-current-page="${currentPage}" data-total-pages="${totalPages}" data-has-next="${hasNext}" data-category-id="${selectedCategoryId}" data-type="${fn:escapeXml(selectedType)}" data-sort="${sort}" hidden></div>
                    <div id="infinite-scroll-sentinel" aria-hidden="true" style="height:1px;"></div>
                    <div id="infinite-scroll-loading" hidden style="text-align:center;padding:1rem;">Đang tải...</div>
                    <div id="infinite-scroll-end" hidden style="text-align:center;padding:1rem;color:#777;">Đã hiển thị tất cả sản phẩm</div>
                    <div id="client-filter-empty" class="filter-empty-state" hidden>
                        Không có sản phẩm nào phù hợp với bộ lọc hiện tại.
                    </div>
                </section>
            </div>
        </div>
        </div>

        <!-- Related Stories Section -->
        <section class="related-stories-section" aria-labelledby="related-stories-title">
            <div class="container">
                <div class="related-stories-header">
                    <h2 class="section-title" id="related-stories-title">Bài viết liên quan</h2>
                    <div class="carousel-controls" role="group" aria-label="Story carousel navigation">
                        <button class="story-nav-btn prev" id="storyPrev"
                                aria-label="Bài trước" aria-controls="storySliderTrack">
                            <i class="fas fa-chevron-left" aria-hidden="true"></i>
                        </button>
                        <button class="story-nav-btn next" id="storyNext"
                                aria-label="Bài tiếp theo" aria-controls="storySliderTrack">
                            <i class="fas fa-chevron-right" aria-hidden="true"></i>
                        </button>
                    </div>
                </div>

                <div class="story-slider-container" role="region" aria-labelledby="related-stories-title"
                     aria-describedby="stories-desc">
                    <span id="stories-desc" class="sr-only">Băng chuyền các bài viết và hướng dẫn mua sắm liên quan đến Nike</span>
                    <div class="story-slider-track" id="storySliderTrack" role="list" aria-live="polite">
                        <div class="story-slide" data-story="winter-sneakers" role="listitem"
                             aria-labelledby="story-1-title" tabindex="0">
                            <img src="${env}/images/the-best-nike-sneakers-to-wear-in-the-winter.jpg"
                                 alt="The Best Nike Sneakers to Wear in Winter" aria-describedby="story-1-desc">
                            <div class="story-button" role="button" aria-describedby="story-1-desc">
                                <div class="story-content">
                                    <span class="story-category" aria-label="Danh mục bài viết">Hướng dẫn mua</span>
                                    <span class="story-title" id="story-1-title">Những đôi sneaker Nike tốt nhất cho mùa đông</span>
                                </div>
                            </div>
                            <span id="story-1-desc" class="sr-only">Đọc hướng dẫn của chúng tôi về những đôi sneaker Nike tốt nhất cho mùa đông</span>
                        </div>

                        <div class="story-slide" data-story="cycling-gifts" role="listitem"
                             aria-labelledby="story-2-title" tabindex="0">
                            <img src="${env}/images/the-11-best-nike-gifts-for-cyclists.jpg"
                                 alt="The 11 Best Nike Gifts for Cyclists" aria-describedby="story-2-desc">
                            <div class="story-button" role="button" aria-describedby="story-2-desc">
                                <div class="story-content">
                                    <span class="story-category" aria-label="Danh mục bài viết">Hướng dẫn mua</span>
                                    <span class="story-title" id="story-2-title">11 món quà Nike tuyệt vời cho người đạp xe</span>
                                </div>
                            </div>
                            <span id="story-2-desc" class="sr-only">Khám phá trang bị và quà tặng Nike tốt nhất cho người đam mê đạp xe</span>
                        </div>

                        <div class="story-slide" data-story="winter-running" role="listitem"
                             aria-labelledby="story-3-title" tabindex="0">
                            <img src="${env}/images/the-best-nike-running-shoes-for-winter.jpg"
                                 alt="The Best Nike Running Shoes for Winter" aria-describedby="story-3-desc">
                            <div class="story-button" role="button" aria-describedby="story-3-desc">
                                <div class="story-content">
                                    <span class="story-category" aria-label="Danh mục bài viết">Hướng dẫn mua</span>
                                    <span class="story-title" id="story-3-title">Giày chạy bộ Nike tốt nhất cho mùa đông</span>
                                </div>
                            </div>
                            <span id="story-3-desc" class="sr-only">Tìm đôi giày chạy Nike hoàn hảo cho việc tập luyện trong thời tiết lạnh</span>
                        </div>

                        <div class="story-slide" data-story="standing-shoes" role="listitem"
                             aria-labelledby="story-4-title" tabindex="0">
                            <img src="${env}/images/the-best-shoes-for-standing-all-day.jpg"
                                 alt="The Best Shoes for Standing All Day" aria-describedby="story-4-desc">
                            <div class="story-button" role="button" aria-describedby="story-4-desc">
                                <div class="story-content">
                                    <span class="story-category" aria-label="Danh mục bài viết">Hướng dẫn mua</span>
                                    <span class="story-title" id="story-4-title">Những đôi giày êm nhất khi đứng cả ngày</span>
                                </div>
                            </div>
                            <span id="story-4-desc" class="sr-only">Learn about the most comfortable Nike shoes for long periods of standing</span>
                        </div>

                        <div class="story-slide" data-story="jeans-shoes" role="listitem"
                             aria-labelledby="story-5-title" tabindex="0">
                            <img src="${env}/images/the-best-shoes-to-wear-with-jeans.jpg"
                                 alt="The Best Shoes to Wear with Jeans" aria-describedby="story-5-desc">
                            <div class="story-button" role="button" aria-describedby="story-5-desc">
                                <div class="story-content">
                                    <span class="story-category" aria-label="Article category">Hướng dẫn phối đồ</span>
                                    <span class="story-title" id="story-5-title">Những đôi giày phối đẹp nhất với quần jeans</span>
                                </div>
                            </div>
                            <span id="story-5-desc" class="sr-only">Hướng dẫn phối đồ: kết hợp giày Nike với quần jeans</span>
                        </div>

                        <div class="story-slide" data-story="air-max-history" role="listitem"
                             aria-labelledby="story-6-title" tabindex="0">
                            <img src="${env}/images/the-history-of-the-air-max-97.jpg"
                                 alt="The History of the Air Max 97" aria-describedby="story-6-desc">
                            <div class="story-button" role="button" aria-describedby="story-6-desc">
                                <div class="story-content">
                                    <span class="story-category" aria-label="Article category">Câu chuyện nổi bật</span>
                                    <span class="story-title" id="story-6-title">Lịch sử thiết kế Air Max 97</span>
                                </div>
                            </div>
                            <span id="story-6-desc" class="sr-only">Explore the fascinating history and design of the iconic Air Max 97</span>
                        </div>

                        <div class="story-slide" data-story="winter-gear" role="listitem"
                             aria-labelledby="story-7-title" tabindex="0">
                            <img src="${env}/images/the-best-winter-running-gear-by-nike-to-shop-now.jpg"
                                 alt="The Best Winter Running Gear by Nike" aria-describedby="story-7-desc">
                            <div class="story-button" role="button" aria-describedby="story-7-desc">
                                <div class="story-content">
                                    <span class="story-category" aria-label="Danh mục bài viết">Hướng dẫn mua</span>
                                    <span class="story-title" id="story-7-title">Trang bị chạy bộ mùa đông tốt nhất từ Nike</span>
                                </div>
                            </div>
                            <span id="story-7-desc" class="sr-only">Complete guide to Nike winter running gear and apparel</span>
                        </div>

                        <div class="story-slide" data-story="tennis-gifts" role="listitem"
                             aria-labelledby="story-8-title" tabindex="0">
                            <img src="${env}/images/13-nike-tennis-gifts-for-players-of-all-levels.jpg"
                                 alt="13 Nike Tennis Gifts for Players" aria-describedby="story-8-desc">
                            <div class="story-button" role="button" aria-describedby="story-8-desc">
                                <div class="story-content">
                                    <span class="story-category" aria-label="Danh mục bài viết">Hướng dẫn mua</span>
                                    <span class="story-title" id="story-8-title">Gợi ý 13 Quà tặng Nike Tennis</span>
                                </div>
                            </div>
                            <span id="story-8-desc" class="sr-only">Khám phá set  Nike tennis phù hợp cho người chơi với mọi trình độ</span>
                        </div>
                    </div>
                </div>
            </div>
        </section>
    </main>

    <div class="mobile-filter-hub-backdrop" data-mobile-hub-backdrop hidden></div>
    <section class="mobile-filter-hub" data-mobile-filter-hub hidden aria-hidden="true"
             role="dialog" aria-modal="true" aria-labelledby="mobile-filter-hub-title">
        <div class="mobile-filter-hub__panel">
            <div class="mobile-filter-hub__header">
                <h2 class="mobile-filter-hub__title" id="mobile-filter-hub-title">Bộ lọc</h2>
                <button class="mobile-filter-hub__close" type="button" data-mobile-hub-close aria-label="Close filter hub">
                    <i class="fas fa-times" aria-hidden="true"></i>
                </button>
            </div>
            <div class="mobile-filter-hub__content" data-mobile-hub-content></div>
            <div class="mobile-filter-hub__footer">
                <button class="mobile-filter-hub__apply" type="button" data-mobile-hub-apply disabled>Áp dụng</button>
            </div>
        </div>
    </section>

    <div class="mobile-filter-sheet-backdrop" data-mobile-sheet-backdrop hidden></div>
    <section class="mobile-filter-sheet" data-mobile-filter-sheet hidden aria-hidden="true"
             role="dialog" aria-modal="true" aria-labelledby="mobile-filter-sheet-title">
        <div class="mobile-filter-sheet__panel">
            <div class="mobile-filter-sheet__header">
                <h2 class="mobile-filter-sheet__title" id="mobile-filter-sheet-title" data-mobile-sheet-title>Bộ lọc</h2>
                <button class="mobile-filter-sheet__close" type="button" data-mobile-sheet-close aria-label="Close filter sheet">
                    <i class="fas fa-times" aria-hidden="true"></i>
                </button>
            </div>
            <div class="mobile-filter-sheet__content" data-mobile-sheet-content></div>
            <div class="mobile-filter-sheet__footer">
                <button class="mobile-filter-sheet__apply" type="button" data-mobile-sheet-apply disabled>Áp dụng</button>
            </div>
        </div>
    </section>

    <jsp:include page="/WEB-INF/views/user/layout/footer.jsp" />

    <!-- Cart Sidebar -->
    <div class="cart-sidebar" id="cartSidebar" role="dialog" aria-labelledby="cart-title"
         aria-describedby="cart-description">
        <div class="cart-header">
            <h3 id="cart-title">Giỏ hàng</h3>
            <button class="cart-close" type="button" data-cart-toggle="close" aria-label="Đóng giỏ hàng">
                <i class="fas fa-times" aria-hidden="true"></i>
            </button>
        </div>

        <div class="cart-content" id="cart-description" aria-live="polite">
            <div class="cart-empty" id="cartEmpty" aria-label="Empty cart state">
                <i class="fas fa-shopping-bag" aria-hidden="true"></i>
                <p>Giỏ hàng của bạn đang trống</p>
                <a href="${env}/products/list" class="btn btn-primary" role="button"
                   aria-label="Bắt đầu mua sắm để thêm sản phẩm vào giỏ hàng">Mua ngay</a>
            </div>

            <div class="cart-items" id="cartItems" aria-label="Items in your shopping bag">
            </div>
        </div>

        <div class="cart-footer" id="cartFooter" style="display: none;" role="region" aria-labelledby="cart-total-title">
                    <div class="cart-total">
                <h4 id="cart-total-title" class="sr-only">Tóm tắt đơn hàng</h4>
                    <div class="total-row">
                    <span>Tạm tính</span>
                    <span id="cartSubtotal" aria-label="Số tiền tạm tính">${cfmt:format(0)}</span>
                </div>
                <div class="total-row">
                    <span>Phí vận chuyển ước tính</span>
                    <span aria-label="Delivery cost">Miễn phí</span>
                </div>
                <div class="total-row total-final">
                    <span>Tổng</span>
                    <span id="cartTotal" aria-label="Total amount">${cfmt:format(0)}</span>
                </div>
            </div>
            <button class="btn btn-primary btn-full" aria-describedby="member-checkout-desc">
                Thanh toán thành viên
            </button>
            <span id="member-checkout-desc" class="sr-only">Thanh toán như thành viên Nike để nhận ưu đãi</span>
            <button class="btn btn-outline btn-full" aria-describedby="guest-checkout-desc">
                Thanh toán cho khách
            </button>
            <span id="guest-checkout-desc" class="sr-only">Thanh toán không cần tạo tài khoản</span>
        </div>
    </div>

    <!-- JavaScript -->
    <jsp:include page="/WEB-INF/views/user/layout/js.jsp" />
    <script src="${env}/js/customer/components/carousel.js" defer></script>
    <script src="${env}/js/customer/pages/product-list-filters.js?v=nike20261203c" defer></script>
    <script src="${env}/js/customer/pages/product-list-infinite.js?v=nike20261203c" defer></script>
</body>
</html>
