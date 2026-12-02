<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="cfmt" uri="/WEB-INF/tlds/currency.tld" %>
<%@ include file="/WEB-INF/views/common/variables.jsp" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Kết quả tìm kiếm</title>
    <jsp:include page="/WEB-INF/views/user/layout/css.jsp" />
    <link rel="stylesheet" href="${env}/css/customer/search/search.css?v=nike20261202b">
</head>
<body class="search-page">
<div id="appRuntime" hidden data-app-ctx="${env}" data-csrf-token="${_csrf.token}" data-csrf-header="${_csrf.headerName}"></div>
<div class="container search-page-container">
    <!-- Search Header -->
    <div class="search-header">
        <!-- Close (X) Button -->
        <button type="button" class="search-close-btn" id="closeSearchBtn" aria-label="Đóng tìm kiếm và quay lại" title="Đóng">&times;</button>
        <div class="search-info">
            <div class="search-input-wrapper">
                <form action="${env}/search" method="get" id="searchForm">
                    <input type="text" class="search-input" id="liveSearchInput" name="q" placeholder="Tìm kiếm sản phẩm..." value="${fn:escapeXml(query)}" autocomplete="off" />
                    <c:if test="${not empty category}">
                        <input type="hidden" name="category" value="${fn:escapeXml(category)}" />
                    </c:if>
                    <c:if test="${not empty sort}">
                        <input type="hidden" name="sort" value="${fn:escapeXml(sort)}" />
                    </c:if>
                </form>
                <div class="live-search-status" id="liveSearchStatus" aria-live="polite" aria-atomic="true"></div>
            </div>
            <p class="search-results-count" id="resultsCount">
                <c:choose>
                    <c:when test="${searchResult.total == 0}">Không có kết quả</c:when>
                    <c:otherwise>Hiển thị ${searchResult.total} kết quả</c:otherwise>
                </c:choose>
            </p>
        </div>
    </div>

    <!-- Filters Row -->
    <div class="category-filter-row">
        <div class="category-scroll">
            <ul class="category-list">
                <c:url var="allCategoryUrl" value="/search">
                    <c:if test="${not empty query}"><c:param name="q" value="${query}" /></c:if>
                    <c:if test="${not empty sort}"><c:param name="sort" value="${sort}" /></c:if>
                </c:url>
                <li class="category-item">
                    <a href="${allCategoryUrl}" data-category="" class="category-link ${empty category ? 'active' : ''}">Tất cả</a>
                </li>
                <c:forEach var="cat" items="${categories}">
                    <c:set var="catName" value="${cat.name}" />
                    <c:url var="catUrl" value="/search">
                        <c:if test="${not empty query}"><c:param name="q" value="${query}" /></c:if>
                        <c:param name="category" value="${catName}" />
                        <c:if test="${not empty sort}"><c:param name="sort" value="${sort}" /></c:if>
                    </c:url>
                    <li class="category-item">
                        <a href="${catUrl}" data-category="${fn:escapeXml(catName)}"
                           class="category-link ${catName==category ? 'active' : ''}">${fn:escapeXml(catName)}</a>
                    </li>
                </c:forEach>
            </ul>
        </div>
        <div class="sort-wrapper ml-auto">
            <button type="button" class="sort-btn" id="sortToggleBtn" aria-haspopup="true" aria-expanded="false">
                Sắp xếp
                <span class="sort-chevron" aria-hidden="true"></span>
            </button>
            <div class="sort-dropdown" id="sortMenu" role="menu" aria-label="Sắp xếp sản phẩm">
                <button class="sort-option ${sort=='newest' or empty sort ? 'active' : ''}" data-sort="newest" role="menuitem" type="button">Mới nhất</button>
                <button class="sort-option ${sort=='price-low' ? 'active' : ''}" data-sort="price-low" role="menuitem" type="button">Giá: Thấp -> Cao</button>
                <button class="sort-option ${sort=='price-high' ? 'active' : ''}" data-sort="price-high" role="menuitem" type="button">Giá: Cao -> Thấp</button>
                <button class="sort-option ${sort=='featured' ? 'active' : ''}" data-sort="featured" role="menuitem" type="button">Nổi bật</button>
            </div>
            <form id="sortHiddenForm" action="${env}/search" method="get" style="display:none;">
                <input type="hidden" name="q" value="${fn:escapeXml(query)}" />
                <c:if test="${not empty category}">
                    <input type="hidden" name="category" value="${fn:escapeXml(category)}" />
                </c:if>
                <input type="hidden" name="sort" id="sortHiddenInput" value="${fn:escapeXml(sort)}" />
            </form>
        </div>
    </div>

    <!-- Product Grid -->
    <div class="product-grid" id="productGrid">
        <c:choose>
            <c:when test="${empty products}">
                <div class="no-products">Không tìm thấy sản phẩm phù hợp với tìm kiếm của bạn.</div>
            </c:when>
            <c:otherwise>
                <c:forEach var="p" items="${products}">
                    <a class="product-card" data-id="${p.id}" href="${env}/product-detail?id=${p.id}">
                        <div class="product-image-wrapper">
                            <c:choose>
                                <c:when test="${not empty p.imageUrl}">
                                    <img src="${fn:escapeXml(p.imageUrl)}" alt="${fn:escapeXml(p.name)}" class="product-image" loading="lazy" />
                                </c:when>
                                <c:otherwise>
                                    <img src="${env}/images/products/default-product.avif" alt="${fn:escapeXml(p.name)}" class="product-image" loading="lazy" />
                                </c:otherwise>
                            </c:choose>
                        </div>
                        <div class="product-info">
                            <c:if test="${p.hasSale}">
                                <p class="product-badge">Giảm giá</p>
                            </c:if>
                            <h3 class="product-name">${fn:escapeXml(p.name)}</h3>
                            <p class="product-category">${fn:escapeXml(p.categoryName)}</p>
                            <p class="product-price">
                                <c:choose>
                                    <c:when test="${p.hasSale}">
                                        <span class="sale-price">${cfmt:format(p.salePrice)}</span>
                                        <span class="old-price">${cfmt:format(p.price)}</span>
                                    </c:when>
                                    <c:otherwise>
                                        ${cfmt:format(p.price)}
                                    </c:otherwise>
                                </c:choose>
                            </p>
                        </div>
                    </a>
                </c:forEach>
            </c:otherwise>
        </c:choose>
    </div>

    <!-- Compact Windowed Pagination -->
    <div class="pagination" id="paginationContainer"<c:if test="${searchResult.totalPages <= 1}"> style="display:none;"</c:if>>
        <c:if test="${searchResult.totalPages > 1}">
            <c:set var="currPage" value="${searchResult.page}" />
            <c:set var="totalPages" value="${searchResult.totalPages}" />
            <c:set var="prevPage" value="${currPage > 1 ? currPage - 1 : 1}" />
            <c:set var="nextPage" value="${currPage < totalPages ? currPage + 1 : totalPages}" />

            <c:url var="prevUrl" value="/search">
                <c:param name="page" value="${prevPage}" />
                <c:if test="${not empty query}"><c:param name="q" value="${query}" /></c:if>
                <c:if test="${not empty category}"><c:param name="category" value="${category}" /></c:if>
                <c:if test="${not empty sort}"><c:param name="sort" value="${sort}" /></c:if>
            </c:url>
            <a href="${prevUrl}" data-page="${prevPage}" class="page-link page-nav${currPage <= 1 ? ' is-disabled' : ''}" aria-label="Trang trước"<c:if test="${currPage <= 1}"> aria-disabled="true" tabindex="-1"</c:if>>&lsaquo;</a>

            <c:choose>
                <c:when test="${totalPages <= 7}">
                    <c:forEach var="i" begin="1" end="${totalPages}">
                        <c:url var="pageUrl" value="/search">
                            <c:param name="page" value="${i}" />
                            <c:if test="${not empty query}"><c:param name="q" value="${query}" /></c:if>
                            <c:if test="${not empty category}"><c:param name="category" value="${category}" /></c:if>
                            <c:if test="${not empty sort}"><c:param name="sort" value="${sort}" /></c:if>
                        </c:url>
                        <a href="${pageUrl}" data-page="${i}" class="page-link${i == currPage ? ' active' : ''}"<c:if test="${i == currPage}"> aria-current="page"</c:if>>${i}</a>
                    </c:forEach>
                </c:when>
                <c:otherwise>
                    <c:url var="firstUrl" value="/search">
                        <c:param name="page" value="1" />
                        <c:if test="${not empty query}"><c:param name="q" value="${query}" /></c:if>
                        <c:if test="${not empty category}"><c:param name="category" value="${category}" /></c:if>
                        <c:if test="${not empty sort}"><c:param name="sort" value="${sort}" /></c:if>
                    </c:url>
                    <a href="${firstUrl}" data-page="1" class="page-link${1 == currPage ? ' active' : ''}"<c:if test="${1 == currPage}"> aria-current="page"</c:if>>1</a>

                    <c:set var="winStart" value="${currPage - 1 > 2 ? currPage - 1 : 2}" />
                    <c:set var="winEnd" value="${currPage + 1 < totalPages - 1 ? currPage + 1 : totalPages - 1}" />

                    <c:if test="${winStart > 2}">
                        <span class="page-ellipsis" aria-hidden="true">&hellip;</span>
                    </c:if>
                    <c:if test="${winStart <= winEnd}">
                        <c:forEach var="i" begin="${winStart}" end="${winEnd}">
                            <c:url var="midUrl" value="/search">
                                <c:param name="page" value="${i}" />
                                <c:if test="${not empty query}"><c:param name="q" value="${query}" /></c:if>
                                <c:if test="${not empty category}"><c:param name="category" value="${category}" /></c:if>
                                <c:if test="${not empty sort}"><c:param name="sort" value="${sort}" /></c:if>
                            </c:url>
                            <a href="${midUrl}" data-page="${i}" class="page-link${i == currPage ? ' active' : ''}"<c:if test="${i == currPage}"> aria-current="page"</c:if>>${i}</a>
                        </c:forEach>
                    </c:if>
                    <c:if test="${winEnd < totalPages - 1}">
                        <span class="page-ellipsis" aria-hidden="true">&hellip;</span>
                    </c:if>

                    <c:url var="lastUrl" value="/search">
                        <c:param name="page" value="${totalPages}" />
                        <c:if test="${not empty query}"><c:param name="q" value="${query}" /></c:if>
                        <c:if test="${not empty category}"><c:param name="category" value="${category}" /></c:if>
                        <c:if test="${not empty sort}"><c:param name="sort" value="${sort}" /></c:if>
                    </c:url>
                    <a href="${lastUrl}" data-page="${totalPages}" class="page-link${totalPages == currPage ? ' active' : ''}"<c:if test="${totalPages == currPage}"> aria-current="page"</c:if>>${totalPages}</a>
                </c:otherwise>
            </c:choose>

            <c:url var="nextUrl" value="/search">
                <c:param name="page" value="${nextPage}" />
                <c:if test="${not empty query}"><c:param name="q" value="${query}" /></c:if>
                <c:if test="${not empty category}"><c:param name="category" value="${category}" /></c:if>
                <c:if test="${not empty sort}"><c:param name="sort" value="${sort}" /></c:if>
            </c:url>
            <a href="${nextUrl}" data-page="${nextPage}" class="page-link page-nav${currPage >= totalPages ? ' is-disabled' : ''}" aria-label="Trang sau"<c:if test="${currPage >= totalPages}"> aria-disabled="true" tabindex="-1"</c:if>>&rsaquo;</a>
        </c:if>
    </div>
</div>

<script src="${env}/js/common/runtime.js"></script>
<script src="${env}/js/customer/pages/search.js?v=nike20261202b"></script>
</body>
</html>
