<%@ include file="/WEB-INF/views/common/variables.jsp" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="cfmt" uri="/WEB-INF/tlds/currency.tld" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="_csrf" content="${_csrf.token}">
    <meta name="_csrf_header" content="${_csrf.headerName}">
    <title>Yêu thích - Nike</title>

    <jsp:include page="/WEB-INF/views/user/layout/css.jsp" />
</head>
<body>
    <jsp:include page="/WEB-INF/views/user/layout/header.jsp" />

    <main class="favourites-page-container" role="main">
        <div class="favourites-page-header">
            <h1 class="favourites-page-title">Yêu thích</h1>
            <div class="favourites-page-count" id="favouritesCountLabel">0 Sản phẩm</div>
        </div>

        <!-- Favourites Product Grid -->
        <div class="favourites-grid" id="favouritesGrid">
            <!-- Dynamically populated by wishlist.js from localStorage -->
        </div>

        <!-- Empty State (Shown when no items in favourites) -->
        <div class="favourites-empty-state" id="favouritesEmptyState" style="display: none;">
            <div class="favourites-empty-icon" aria-hidden="true">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
                    <path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"></path>
                </svg>
            </div>
            <h2 class="favourites-empty-title">Các sản phẩm được thêm vào danh sách Yêu thích sẽ được lưu tại đây.</h2>
            <p class="favourites-empty-text">Bạn muốn lưu lại những sản phẩm yêu thích khi mua sắm? Chỉ cần nhấn vào biểu tượng trái tim ở bất kỳ sản phẩm nào.</p>
            <a href="${env}/products/list?sort=newest" class="favourites-empty-cta">Khám phá sản phẩm</a>
        </div>
    </main>

    <jsp:include page="/WEB-INF/views/user/layout/footer.jsp" />
    <jsp:include page="/WEB-INF/views/user/layout/js.jsp" />
</body>
</html>
