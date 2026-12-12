<%@ include file="/WEB-INF/views/common/variables.jsp" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<!-- Nike Official Reference Footer -->
<footer class="nike-footer" role="contentinfo" aria-label="Nike Footer">
    <div class="nike-footer__container">
        <!-- Top Section: 3 Columns & Location -->
        <div class="nike-footer__main">
            <div class="nike-footer__columns">
                <!-- Column 1: Resources (Expanded by default on mobile like Nike.com) -->
                <div class="nike-footer__col is-open" data-footer-accordion>
                    <h4 class="nike-footer__title">
                        <button type="button" class="nike-footer__accordion-btn" aria-expanded="true" aria-controls="footer-col-resources">
                            <span>Tài nguyên</span>
                            <svg class="nike-footer__chevron" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                <polyline points="6 9 12 15 18 9"></polyline>
                            </svg>
                        </button>
                    </h4>
                    <ul class="nike-footer__list" id="footer-col-resources">
                        <li><a href="${env}/contact#stores" class="nike-footer__link">Tìm cửa hàng</a></li>
                        <li><a href="${env}/login" class="nike-footer__link">Trở thành hội viên</a></li>
                        <li><a href="${env}/products/list" class="nike-footer__link">Công cụ tìm giày chạy bộ</a></li>
                        <li><a href="${env}/products/list" class="nike-footer__link">Huấn luyện Nike</a></li>
                        <li><a href="${env}/products/list" class="nike-footer__link">Tạp chí Nike</a></li>
                        <li><a href="${env}/contact" class="nike-footer__link">Gửi phản hồi cho chúng tôi</a></li>
                    </ul>
                </div>

                <!-- Column 2: Help -->
                <div class="nike-footer__col" data-footer-accordion>
                    <h4 class="nike-footer__title">
                        <button type="button" class="nike-footer__accordion-btn" aria-expanded="false" aria-controls="footer-col-help">
                            <span>Trợ giúp</span>
                            <svg class="nike-footer__chevron" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                <polyline points="6 9 12 15 18 9"></polyline>
                            </svg>
                        </button>
                    </h4>
                    <ul class="nike-footer__list" id="footer-col-help">
                        <li><a href="${env}/contact" class="nike-footer__link">Nhận trợ giúp</a></li>
                        <li><a href="${env}/orders" class="nike-footer__link">Tình trạng đơn hàng</a></li>
                        <li><a href="${env}/checkout" class="nike-footer__link">Giao hàng</a></li>
                        <li><a href="${env}/orders" class="nike-footer__link">Đổi trả hàng</a></li>
                        <li><a href="${env}/checkout" class="nike-footer__link">Phương thức thanh toán</a></li>
                        <li><a href="${env}/contact" class="nike-footer__link">Liên hệ chúng tôi</a></li>
                    </ul>
                </div>

                <!-- Column 3: Company -->
                <div class="nike-footer__col" data-footer-accordion>
                    <h4 class="nike-footer__title">
                        <button type="button" class="nike-footer__accordion-btn" aria-expanded="false" aria-controls="footer-col-company">
                            <span>Công ty</span>
                            <svg class="nike-footer__chevron" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                <polyline points="6 9 12 15 18 9"></polyline>
                            </svg>
                        </button>
                    </h4>
                    <ul class="nike-footer__list" id="footer-col-company">
                        <li><a href="${env}/" class="nike-footer__link">Về Nike</a></li>
                        <li><a href="${env}/" class="nike-footer__link">Tin tức</a></li>
                        <li><a href="${env}/" class="nike-footer__link">Tuyển dụng</a></li>
                        <li><a href="${env}/" class="nike-footer__link">Nhà đầu tư</a></li>
                        <li><a href="${env}/" class="nike-footer__link">Tính bền vững</a></li>
                        <li><a href="${env}/" class="nike-footer__link">Tác động xã hội</a></li>
                        <li><a href="${env}/contact" class="nike-footer__link">Báo cáo quan ngại</a></li>
                    </ul>
                </div>
            </div>

            <!-- Top Right: Location -->
            <div class="nike-footer__location">
                <a href="#" class="nike-footer__location-link" aria-label="Vị trí: Việt Nam">
                    <svg class="nike-footer__globe" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                        <circle cx="12" cy="12" r="10"></circle>
                        <line x1="2" y1="12" x2="22" y2="12"></line>
                        <path d="M12 2a15.3 15.3 0 0 1 4 10 15.3 15.3 0 0 1-4 10 15.3 15.3 0 0 1-4-10 15.3 15.3 0 0 1 4-10z"></path>
                    </svg>
                    <span>Việt Nam</span>
                </a>
            </div>
        </div>

        <!-- Bottom Section: Copyright & Legal Bar -->
        <div class="nike-footer__bottom">
            <div class="nike-footer__copyright-group">
                <p class="nike-footer__copyright">&copy; 2026 Nike, Inc. Tất cả quyền được bảo lưu.</p>
            </div>

            <div class="nike-footer__legal-links">
                <div class="nike-footer__guides-dropdown">
                    <button type="button" class="nike-footer__guides-btn" id="footerGuidesBtn" aria-expanded="false" aria-controls="footerGuidesMenu">
                        <span>Hướng dẫn</span>
                        <svg class="nike-footer__dropdown-icon" width="10" height="6" viewBox="0 0 10 6" fill="currentColor" aria-hidden="true">
                            <path d="M5 6L0 0.5L1.2 0L5 3.8L8.8 0L10 0.5L5 6Z"/>
                        </svg>
                    </button>
                    <ul class="nike-footer__guides-menu" id="footerGuidesMenu" role="menu">
                        <li role="none"><a href="${env}/products/list" role="menuitem" class="nike-footer__guide-item">Hướng dẫn chọn kích thước giày</a></li>
                        <li role="none"><a href="${env}/products/list" role="menuitem" class="nike-footer__guide-item">Hướng dẫn bảo quản sản phẩm</a></li>
                        <li role="none"><a href="${env}/orders" role="menuitem" class="nike-footer__guide-item">Chính sách bảo hành &amp; đổi trả</a></li>
                    </ul>
                </div>
                <a href="#" class="nike-footer__legal-link">Điều khoản bán hàng</a>
                <a href="#" class="nike-footer__legal-link">Điều khoản sử dụng</a>
                <a href="#" class="nike-footer__legal-link">Chính sách quyền riêng tư của Nike</a>
                <a href="#" class="nike-footer__legal-link">Cài đặt quyền riêng tư</a>
            </div>
        </div>
    </div>
</footer>
<script>
(function () {
    var cols = document.querySelectorAll('[data-footer-accordion]');
    if (!cols.length) return;
    cols.forEach(function (col) {
        var btn = col.querySelector('.nike-footer__accordion-btn');
        if (!btn) return;
        btn.addEventListener('click', function () {
            if (window.innerWidth >= 768) return;
            var isOpen = col.classList.toggle('is-open');
            btn.setAttribute('aria-expanded', isOpen ? 'true' : 'false');
        });
    });
})();
</script>
<link rel="stylesheet" href="${env}/css/ai-chat-widget.css">
<script src="${env}/js/common/ai-message-kit.js" defer></script>
<script src="${env}/js/customer/components/ai-chat-widget.js" defer></script>
