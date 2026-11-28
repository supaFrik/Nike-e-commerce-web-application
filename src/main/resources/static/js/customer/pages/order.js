/**
 * Nike Order Detail Page Interactions
 */

(function () {
    'use strict';

    function initExchangesBanner() {
        const dismissBtn = document.getElementById('dismissExchangesBtn');
        const banner = document.getElementById('exchangesBanner');

        if (dismissBtn && banner) {
            dismissBtn.addEventListener('click', function () {
                banner.classList.add('banner-dismissed');
                sessionStorage.setItem('nike_exchanges_banner_dismissed', 'true');
            });

            if (sessionStorage.getItem('nike_exchanges_banner_dismissed') === 'true') {
                banner.classList.add('banner-dismissed');
            }
        }
    }

    function initCancelOrder() {
        const cancelButtons = document.querySelectorAll('.cancel-order-btn');
        cancelButtons.forEach(function (btn) {
            btn.addEventListener('click', function (e) {
                e.preventDefault();
                const orderId = btn.getAttribute('data-order-id');
                const confirmed = window.confirm('Bạn có chắc chắn muốn hủy đơn hàng này không?');
                if (confirmed) {
                    alert('Yêu cầu hủy đơn hàng #' + orderId + ' đã được ghi nhận. Đội ngũ Nike sẽ liên hệ xác nhận trong ít phút.');
                }
            });
        });
    }

    document.addEventListener('DOMContentLoaded', function () {
        initExchangesBanner();
        initCancelOrder();
    });
})();
