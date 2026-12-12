<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/views/common/variables.jsp" %>
<%@ taglib prefix="form" uri="http://www.springframework.org/tags/form" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Dịch vụ khách hàng. Nike VN</title>
    <jsp:include page="/WEB-INF/views/user/layout/css.jsp" />
    <style>
        .nk-help-page { background: #fff; color: #111; padding: 48px 24px 80px; }
        .nk-help-wrap { max-width: 1076px; margin: 0 auto; }
        .nk-help-hero { text-align: center; padding: 8px 0 56px; }
        .nk-help-hero h1 {
            font-family: "Barlow Condensed", "Be Vietnam Pro", "Helvetica Neue", Arial, sans-serif;
            font-size: clamp(2.25rem, 4.5vw, 3rem);
            font-weight: 800;
            letter-spacing: 0.01em;
            text-transform: uppercase;
            margin: 0 0 24px;
            color: #111;
        }
        .nk-help-search {
            position: relative;
            max-width: 440px;
            margin: 0 auto;
        }
        .nk-help-search input {
            width: 100%;
            height: 52px;
            padding: 0 48px 0 18px;
            border: 1px solid #757575;
            border-radius: 8px;
            font-size: 1rem;
            color: #111;
            background: #fff;
            outline: none;
            transition: border-color 0.15s ease;
        }
        .nk-help-search input:focus { border-color: #111; }
        .nk-help-search button {
            position: absolute;
            right: 12px;
            top: 50%;
            transform: translateY(-50%);
            background: none;
            border: 0;
            padding: 6px;
            cursor: pointer;
            color: #111;
            display: inline-flex;
        }
        .nk-help-section { margin-top: 56px; }
        .nk-help-section:first-of-type { margin-top: 0; }
        .nk-help-head { padding-bottom: 18px; border-bottom: 1px solid #e5e5e5; margin-bottom: 28px; }
        .nk-help-head h2 { font-size: 1.5rem; font-weight: 500; margin: 0 0 6px; color: #111; }
        .nk-help-head p { margin: 0; color: #757575; font-size: 0.95rem; }
        .nk-assists-grid {
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 40px 32px;
        }
        .nk-assist-col h3 { font-size: 1rem; font-weight: 600; margin: 0 0 14px; color: #111; }
        .nk-faq-item { margin-bottom: 10px; }
        .nk-faq-item summary {
            list-style: none;
            cursor: pointer;
            font-size: 0.95rem;
            line-height: 1.55;
            color: #111;
            padding: 2px 0;
        }
        .nk-faq-item summary::-webkit-details-marker { display: none; }
        .nk-faq-item summary:hover { color: #757575; }
        .nk-faq-item[open] summary { font-weight: 600; }
        .nk-faq-answer {
            margin: 6px 0 12px;
            padding-left: 12px;
            border-left: 2px solid #e5e5e5;
            font-size: 0.88rem;
            line-height: 1.6;
            color: #555;
        }
        .nk-faq-answer a { color: #111; text-decoration: underline; }
        .nk-help-empty { display: none; padding: 24px 0; color: #757575; font-size: 0.95rem; }
        .nk-channels-grid {
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 36px 32px;
            padding: 12px 0 8px;
        }
        .nk-channel { display: flex; flex-direction: column; align-items: flex-start; gap: 10px; }
        .nk-channel-icon { width: 32px; height: 32px; color: #111; margin-bottom: 4px; }
        .nk-channel h3 { margin: 0; font-size: 1rem; font-weight: 600; color: #111; }
        .nk-channel p { margin: 0; font-size: 0.92rem; line-height: 1.6; color: #555; }
        .nk-channel-action {
            background: none;
            border: 0;
            padding: 0;
            font: inherit;
            font-weight: 600;
            color: #111;
            text-decoration: underline;
            text-underline-offset: 4px;
            cursor: pointer;
        }
        .nk-channel-action:hover { color: #757575; }
        .nk-phone-link { display: block; font-weight: 600; color: #111; text-decoration: none; font-size: 0.95rem; }
        .nk-phone-link:hover { text-decoration: underline; }
        .nk-stores-list {
            margin-top: 8px;
            padding-left: 0;
            list-style: none;
            font-size: 0.88rem;
            color: #555;
            line-height: 1.65;
        }
        .nk-form-grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 18px 24px;
            max-width: 760px;
        }
        .nk-field { display: flex; flex-direction: column; gap: 6px; }
        .nk-field.is-full { grid-column: 1 / -1; }
        .nk-field label { font-size: 0.88rem; font-weight: 500; color: #111; }
        .nk-field input, .nk-field select, .nk-field textarea {
            width: 100%;
            border: 1px solid #ccc;
            border-radius: 8px;
            padding: 12px 14px;
            font: inherit;
            font-size: 0.95rem;
            color: #111;
            background: #fff;
            outline: none;
        }
        .nk-field input:focus, .nk-field select:focus, .nk-field textarea:focus { border-color: #111; }
        .nk-field-err { color: #c62828; font-size: 0.82rem; }
        .nk-submit-btn {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            height: 48px;
            padding: 0 28px;
            border-radius: 999px;
            border: 0;
            background: #111;
            color: #fff;
            font-size: 0.95rem;
            font-weight: 600;
            cursor: pointer;
            transition: opacity 0.15s ease;
        }
        .nk-submit-btn:hover { opacity: 0.82; }
        .nk-alert-success {
            max-width: 760px;
            margin-bottom: 20px;
            padding: 14px 18px;
            border: 1px solid #111;
            border-radius: 8px;
            background: #f5f5f5;
            font-size: 0.94rem;
            color: #111;
        }
        @media (max-width: 900px) {
            .nk-assists-grid, .nk-channels-grid { grid-template-columns: repeat(2, minmax(0, 1fr)); }
        }
        @media (max-width: 640px) {
            .nk-help-page { padding: 32px 16px 64px; }
            .nk-assists-grid, .nk-channels-grid, .nk-form-grid { grid-template-columns: 1fr; }
        }
    </style>
</head>
<body>
<jsp:include page="/WEB-INF/views/user/layout/header.jsp" />

<main class="nk-help-page">
    <div class="nk-help-wrap">
        <!-- Hero: Nike GET HELP -->
        <section class="nk-help-hero" aria-label="Tìm kiếm trợ giúp">
            <h1>NHẬN TRỢ GIÚP</h1>
            <form class="nk-help-search" id="nkHelpSearchForm" role="search">
                <input type="search" id="nkHelpSearchInput" placeholder="Chúng tôi có thể giúp gì cho bạn?" aria-label="Tìm câu hỏi thường gặp" />
                <button type="submit" aria-label="Tìm kiếm">
                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                        <circle cx="11" cy="11" r="8"></circle><path d="m21 21-4.3-4.3"></path>
                    </svg>
                </button>
            </form>
        </section>

        <!-- Quick Assists: 3x2 Flat Grid -->
        <section class="nk-help-section" aria-labelledby="quickAssistsHeading">
            <div class="nk-help-head">
                <h2 id="quickAssistsHeading">Hỗ trợ nhanh</h2>
                <p>Câu trả lời cho các câu hỏi thường gặp nhất chỉ cách một cú nhấp chuột.</p>
            </div>

            <div class="nk-assists-grid" id="nkAssistsGrid">
                <div class="nk-assist-col" data-assist-group>
                    <h3>Đổi trả hàng</h3>
                    <details class="nk-faq-item">
                        <summary>Chính sách đổi trả của Nike là gì?</summary>
                        <div class="nk-faq-answer">Bạn có thể đổi trả sản phẩm chưa qua sử dụng, còn nguyên tem nhãn và hộp trong vòng 30 ngày kể từ ngày nhận hàng.</div>
                    </details>
                    <details class="nk-faq-item">
                        <summary>Làm thế nào để gửi trả đơn hàng?</summary>
                        <div class="nk-faq-answer">Mở <a href="${env}/orders">Đơn hàng của tôi</a>, chọn đơn cần đổi trả hoặc gửi mã đơn qua biểu mẫu <a href="#contact-form">Liên hệ</a> bên dưới.</div>
                    </details>
                    <details class="nk-faq-item">
                        <summary>Khi nào tôi nhận được tiền hoàn?</summary>
                        <div class="nk-faq-answer">Tiền hoàn được xử lý trong 3–7 ngày làm việc sau khi kho xác nhận tình trạng sản phẩm hoàn trả.</div>
                    </details>
                </div>

                <div class="nk-assist-col" data-assist-group>
                    <h3>Giao hàng &amp; Vận chuyển</h3>
                    <details class="nk-faq-item">
                        <summary>Các phương thức giao hàng hiện có?</summary>
                        <div class="nk-faq-answer">Giao tiêu chuẩn (2–5 ngày làm việc) và giao nhanh nội thành TP.HCM / Hà Nội (1–2 ngày làm việc).</div>
                    </details>
                    <details class="nk-faq-item">
                        <summary>Làm sao để được miễn phí vận chuyển?</summary>
                        <div class="nk-faq-answer">Đơn hàng từ 1.500.000 ₫ hoặc hội viên Nike đăng nhập sẽ được ưu đãi miễn phí giao hàng tiêu chuẩn.</div>
                    </details>
                    <details class="nk-faq-item">
                        <summary>Tôi có thể thay đổi địa chỉ nhận hàng không?</summary>
                        <div class="nk-faq-answer">Bạn có thể yêu cầu đổi địa chỉ trước khi đơn chuyển sang trạng thái Đang giao bằng cách nhắn Bloub hoặc gửi yêu cầu bên dưới.</div>
                    </details>
                </div>

                <div class="nk-assist-col" data-assist-group>
                    <h3>Đơn hàng &amp; Thanh toán</h3>
                    <details class="nk-faq-item">
                        <summary>Kiểm tra tình trạng đơn hàng ở đâu?</summary>
                        <div class="nk-faq-answer">Xem tiến độ giao hàng theo thời gian thực tại trang <a href="${env}/orders">Đơn hàng của tôi</a>.</div>
                    </details>
                    <details class="nk-faq-item">
                        <summary>Tôi có thể hủy đơn hàng đã đặt không?</summary>
                        <div class="nk-faq-answer">Đơn ở trạng thái Chờ thanh toán hoặc Đang xử lý có thể yêu cầu hủy ngay trong <a href="${env}/orders">Đơn hàng</a> hoặc qua trợ lý AI Bloub.</div>
                    </details>
                    <details class="nk-faq-item">
                        <summary>Nike chấp nhận phương thức thanh toán nào?</summary>
                        <div class="nk-faq-answer">Hỗ trợ thanh toán khi nhận hàng (COD) và cổng thanh toán trực tuyến VNPay (ATM nội địa, QR, thẻ quốc tế).</div>
                    </details>
                </div>

                <div class="nk-assist-col" data-assist-group>
                    <h3>Mua sắm &amp; Chọn size</h3>
                    <details class="nk-faq-item">
                        <summary>Làm sao chọn đúng size giày Nike?</summary>
                        <div class="nk-faq-answer">Đo chiều dài bàn chân (cm) và đối chiếu bảng size EU/US ngay trên trang chi tiết sản phẩm; với dòng chạy bộ ôm chân, nên tăng 0.5 size.</div>
                    </details>
                    <details class="nk-faq-item">
                        <summary>Làm sao áp dụng mã giảm giá tốt nhất?</summary>
                        <div class="nk-faq-answer">Nhập mã ưu đãi tại bước <a href="${env}/checkout">Thanh toán</a> hoặc xem danh mục <a href="${env}/products/list?sale=true">Giảm giá</a>.</div>
                    </details>
                    <details class="nk-faq-item">
                        <summary>Nike có tư vấn chọn giày theo môn thể thao không?</summary>
                        <div class="nk-faq-answer">Có — mở trợ lý AI Bloub ở góc dưới phải để nhận gợi ý giày chạy bộ, bóng rổ, lifestyle theo ngân sách của bạn.</div>
                    </details>
                </div>

                <div class="nk-assist-col" data-assist-group>
                    <h3>Hội viên Nike</h3>
                    <details class="nk-faq-item">
                        <summary>Hội viên Nike được hưởng quyền lợi gì?</summary>
                        <div class="nk-faq-answer">Lưu danh sách Yêu thích, theo dõi đơn hàng nhanh, tự điền địa chỉ thanh toán và nhận ưu đãi dành riêng cho thành viên.</div>
                    </details>
                    <details class="nk-faq-item">
                        <summary>Làm sao quản lý tài khoản và mật khẩu?</summary>
                        <div class="nk-faq-answer">Cập nhật thông tin cá nhân và sổ địa chỉ bất cứ lúc nào tại trang <a href="${env}/profile">Hồ sơ</a>.</div>
                    </details>
                    <details class="nk-faq-item">
                        <summary>Làm sao cập nhật mẫu giày phát hành mới nhất?</summary>
                        <div class="nk-faq-answer">Khám phá ngay bộ sưu tập <a href="${env}/products/list?sort=newest">Mới &amp; Nổi bật</a> được cập nhật liên tục.</div>
                    </details>
                </div>

                <div class="nk-assist-col" data-assist-group>
                    <h3>Thông tin &amp; Bảo hành</h3>
                    <details class="nk-faq-item">
                        <summary>Giày Nike có được bảo hành không?</summary>
                        <div class="nk-faq-answer">Sản phẩm chính hãng được hỗ trợ kiểm tra lỗi sản xuất (keo, đường may) trong 6 tháng kèm hóa đơn hoặc mã đơn hàng.</div>
                    </details>
                    <details class="nk-faq-item">
                        <summary>Làm sao xác minh sản phẩm chính hãng?</summary>
                        <div class="nk-faq-answer">Mọi đơn đặt trực tiếp trên Nike VN đều đi kèm mã đơn hàng điện tử và chứng từ xác nhận trong lịch sử đơn hàng.</div>
                    </details>
                    <details class="nk-faq-item">
                        <summary>Tôi cần gửi phản hồi hoặc báo cáo sự cố?</summary>
                        <div class="nk-faq-answer">Sử dụng biểu mẫu <a href="#contact-form">Gửi yêu cầu hỗ trợ</a> bên dưới — đội ngũ CSKH phản hồi trong vòng 24 giờ làm việc.</div>
                    </details>
                </div>
            </div>
            <p class="nk-help-empty" id="nkHelpEmpty">Không tìm thấy câu hỏi phù hợp. Hãy thử từ khóa khác hoặc gửi yêu cầu trực tiếp bên dưới.</p>
        </section>

        <!-- Contact Us: 3-Column Official Nike VN Layout -->
        <section class="nk-help-section" id="contact" aria-labelledby="contactUsHeading">
            <div class="nk-help-head">
                <h2 id="contactUsHeading">Liên hệ chúng tôi</h2>
            </div>

            <div class="nk-channels-grid">
                <div class="nk-channel">
                    <svg class="nk-channel-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                        <path d="M21 11.5a8.38 8.38 0 0 1-.9 3.8 8.5 8.5 0 0 1-7.6 4.7 8.38 8.38 0 0 1-3.8-.9L3 21l1.9-5.7a8.38 8.38 0 0 1-.9-3.8 8.5 8.5 0 0 1 4.7-7.6 8.38 8.38 0 0 1 3.8-.9h.5a8.48 8.48 0 0 1 8 8v.5z"/>
                    </svg>
                    <h3><button type="button" class="nk-channel-action" id="nkOpenAiChatBtn">Chat với chúng tôi</button></h3>
                    <p>7:00 – 21:00, Thứ 2 – Thứ 6 (GMT+7)<br/>7:00 – 16:00, Thứ 7 – Chủ nhật (GMT+7)</p>
                </div>

                <div class="nk-channel">
                    <svg class="nk-channel-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                        <rect x="6" y="2" width="12" height="20" rx="2"/><line x1="12" y1="18" x2="12.01" y2="18"/>
                    </svg>
                    <h3>Gọi cho chúng tôi</h3>
                    <div>
                        <a class="nk-phone-link" href="tel:12280903">12280903 (Viettel)</a>
                        <a class="nk-phone-link" href="tel:12032487">12032487 (Mạng khác)</a>
                    </div>
                    <p>7:00 – 21:00, Thứ 2 – Thứ 6 (GMT+7)<br/>7:00 – 16:00, Thứ 7 – Chủ nhật (GMT+7)</p>
                </div>

                <div class="nk-channel" id="stores">
                    <svg class="nk-channel-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                        <path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z"/><circle cx="12" cy="10" r="3"/>
                    </svg>
                    <h3>Tìm cửa hàng</h3>
                    <ul class="nk-stores-list">
                        <li><strong>TP.HCM:</strong> Vincom Center Đồng Khởi, Q.1 (9:30 – 22:00)</li>
                        <li><strong>Hà Nội:</strong> Vincom Center Bà Triệu, Hai Bà Trưng (9:30 – 22:00)</li>
                        <li><strong>Đà Nẵng:</strong> Vincom Plaza Ngô Quyền, Sơn Trà (9:30 – 22:00)</li>
                    </ul>
                </div>
            </div>
        </section>

        <!-- Direct Message Form -->
        <section class="nk-help-section" id="contact-form" aria-labelledby="contactFormHeading">
            <div class="nk-help-head">
                <h2 id="contactFormHeading">Gửi yêu cầu hỗ trợ</h2>
                <p>Để lại thông tin chi tiết, đội ngũ CSKH Nike VN sẽ phản hồi qua email trong vòng 24 giờ.</p>
            </div>

            <c:if test="${not empty contactSuccessId}">
                <div class="nk-alert-success" role="status" id="nkContactSuccess">
                    Cảm ơn bạn đã liên hệ! Yêu cầu hỗ trợ <strong>#<c:out value="${contactSuccessId}" /></strong> đã được tiếp nhận. Chúng tôi sẽ phản hồi sớm nhất.
                </div>
            </c:if>

            <form:form method="post" action="${env}/contact" modelAttribute="contactForm" cssClass="nk-form-grid">
                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}" />

                <div class="nk-field">
                    <label for="contactName">Họ và tên *</label>
                    <form:input path="name" id="contactName" maxlength="80" required="required" placeholder="Nguyễn Văn A" />
                    <form:errors path="name" cssClass="nk-field-err" />
                </div>

                <div class="nk-field">
                    <label for="contactEmail">Email *</label>
                    <form:input path="email" id="contactEmail" type="email" maxlength="100" required="required" placeholder="name@example.com" />
                    <form:errors path="email" cssClass="nk-field-err" />
                </div>

                <div class="nk-field">
                    <label for="contactTopic">Chủ đề hỗ trợ</label>
                    <form:select path="topic" id="contactTopic">
                        <form:option value="RETURNS">Đổi trả hàng</form:option>
                        <form:option value="DELIVERY">Giao hàng &amp; Vận chuyển</form:option>
                        <form:option value="ORDERS_PAYMENT">Đơn hàng &amp; Thanh toán</form:option>
                        <form:option value="SHOPPING">Mua sắm &amp; Chọn size</form:option>
                        <form:option value="MEMBERSHIP">Hội viên Nike</form:option>
                        <form:option value="WARRANTY">Bảo hành &amp; Sản phẩm</form:option>
                        <form:option value="GENERAL">Khác</form:option>
                    </form:select>
                </div>

                <div class="nk-field">
                    <label for="contactOrderCode">Mã đơn hàng (không bắt buộc)</label>
                    <form:input path="orderCode" id="contactOrderCode" maxlength="40" placeholder="#NK-000001" />
                    <form:errors path="orderCode" cssClass="nk-field-err" />
                </div>

                <div class="nk-field is-full">
                    <label for="contactMessage">Nội dung cần hỗ trợ *</label>
                    <form:textarea path="message" id="contactMessage" rows="4" minlength="10" maxlength="500" required="required" placeholder="Mô tả vấn đề bạn đang gặp phải (tối thiểu 10 ký tự)..." />
                    <form:errors path="message" cssClass="nk-field-err" />
                </div>

                <div class="nk-field is-full" style="align-items:flex-start;">
                    <button type="submit" class="nk-submit-btn" id="nkContactSubmitBtn">Gửi yêu cầu</button>
                </div>
            </form:form>
        </section>
    </div>
</main>

<jsp:include page="/WEB-INF/views/user/layout/footer.jsp" />
<jsp:include page="/WEB-INF/views/user/layout/js.jsp" />
<script>
(function () {
    var form = document.getElementById('nkHelpSearchForm');
    var input = document.getElementById('nkHelpSearchInput');
    var groups = document.querySelectorAll('[data-assist-group]');
    var emptyMsg = document.getElementById('nkHelpEmpty');
    function filterFaq() {
        var q = (input.value || '').trim().toLowerCase();
        var visibleTotal = 0;
        groups.forEach(function (g) {
            var items = g.querySelectorAll('.nk-faq-item');
            var groupHits = 0;
            items.forEach(function (item) {
                var match = !q || item.textContent.toLowerCase().indexOf(q) !== -1;
                item.style.display = match ? '' : 'none';
                if (q && match) item.open = true;
                if (!q) item.open = false;
                if (match) groupHits++;
            });
            g.style.display = groupHits > 0 ? '' : 'none';
            visibleTotal += groupHits;
        });
        emptyMsg.style.display = visibleTotal === 0 ? 'block' : 'none';
    }
    if (form && input) {
        form.addEventListener('submit', function (e) { e.preventDefault(); filterFaq(); });
        input.addEventListener('input', filterFaq);
    }
    var chatBtn = document.getElementById('nkOpenAiChatBtn');
    if (chatBtn) {
        chatBtn.addEventListener('click', function () {
            var launcher = document.getElementById('vwAiBubbleLauncher') || document.querySelector('.vw-ai-launcher');
            if (launcher) launcher.click();
        });
    }
})();
</script>
</body>
</html>
