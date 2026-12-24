<%@ include file="/WEB-INF/views/common/variables.jsp" %>
<div
        id="appRuntime"
        hidden
        data-app-ctx="${env}"
        data-authenticated="${pageContext.request.userPrincipal != null}"
        data-csrf-token="${_csrf.token}"
        data-csrf-header="${_csrf.headerName}">
</div>
<script src="${env}/js/common/runtime.js"></script>
<script src="${env}/js/common/locale-switch.js"></script>
<script src="${env}/js/common/mobile-nav.js?v=nike20261202e"></script>
<script src="${env}/js/customer/components/header.js?v=nike20261202e"></script>
<script src="${env}/js/customer/components/footer.js"></script>
<script src="${env}/js/customer/components/overlay-panels.js"></script>
<script src="${env}/js/customer/components/wishlist.js?v=nike20261201a"></script>

<script src="${env}/js/common/toast.js"></script>
<script src="${env}/js/common/waiting-overlay.js"></script>
