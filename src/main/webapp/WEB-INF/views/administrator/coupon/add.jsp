<%@ include file="/WEB-INF/views/common/variables.jsp" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Nike Direct — Tạo Mã Giảm Giá Mới</title>
    <jsp:include page="/WEB-INF/views/administrator/layout/css.jsp" />
</head>
<body data-admin-v2 data-page="coupon-add">
<div class="av2-shell">
    <jsp:include page="/WEB-INF/views/administrator/layout/sidebar.jsp">
        <jsp:param name="activeNav" value="coupons" />
    </jsp:include>

    <main class="av2-main">
        <jsp:include page="/WEB-INF/views/administrator/layout/header.jsp">
            <jsp:param name="pageTitle" value="Tạo mã ưu đãi" />
        </jsp:include>

        <div class="av2-content-wrap">
            <!-- Single Clean Page Action Header -->
            <div class="av2-page-header">
                <div class="av2-page-header-left">
                    <a class="av2-btn av2-btn-outline av2-btn-sm" href="${env}/admin/coupons" title="Quay lại danh sách mã ưu đãi">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <path d="m15 18-6-6 6-6"/>
                        </svg>
                        <span>Mã ưu đãi</span>
                    </a>
                    <div style="min-width:0;">
                        <h1 class="av2-page-title">Tạo Mã Giảm Giá Mới</h1>
                        <p class="av2-page-subtitle">Thiết lập thông số chiến dịch khuyến mãi và quy tắc chiết khấu Nike Direct.</p>
                    </div>
                </div>
                <div class="av2-page-header-actions">
                    <a class="av2-btn av2-btn-outline" href="${env}/admin/coupons">Hủy</a>
                    <button class="av2-btn av2-btn-primary" id="saveCouponBtn" type="button">
                        <span>Lưu &amp; Kích hoạt</span>
                    </button>
                </div>
            </div>

            <!-- Responsive 2:1 Split Form Grid (Stacks cleanly on <1024px & mobile) -->
            <div class="av2-split-2-1">
                <!-- Left Column: Core Coupon Identity & Discount -->
                <section class="av2-card">
                    <div class="av2-card-body" style="display:flex; flex-direction:column; gap:16px;">
                        <div class="av2-card-header" style="margin-bottom:0;">
                            <div>
                                <h2 class="av2-card-title">Thông tin mã ưu đãi</h2>
                                <p class="av2-card-desc">Định danh mã code và phương thức tính mức giảm giá.</p>
                            </div>
                        </div>

                        <div class="av2-form-group">
                            <label class="av2-label" for="couponCode">Mã ưu đãi (Code) *</label>
                            <input class="av2-input" id="couponCode" type="text" placeholder="Ví dụ: NIKEVIP20" style="text-transform:uppercase; font-family:var(--av2-font-mono); font-weight:700;" required autofocus />
                            <span style="font-size:0.75rem; color:var(--av2-ink-500);">Mã viết liền không dấu, khách hàng nhập trực tiếp tại bước thanh toán.</span>
                        </div>

                        <div class="av2-form-group">
                            <label class="av2-label" for="couponDesc">Mô tả chiến dịch</label>
                            <input class="av2-input" id="couponDesc" type="text" placeholder="Ví dụ: Giảm 20% cho thành viên mùa hè" />
                        </div>

                        <div style="display:grid; grid-template-columns:repeat(auto-fit, minmax(180px, 1fr)); gap:12px;">
                            <div class="av2-form-group">
                                <label class="av2-label" for="discountType">Loại chiết khấu *</label>
                                <select class="av2-select" id="discountType">
                                    <option value="PERCENTAGE">Phần trăm (%)</option>
                                    <option value="FIXED_AMOUNT">Số tiền cố định (VNĐ)</option>
                                </select>
                            </div>
                            <div class="av2-form-group">
                                <label class="av2-label" for="discountVal">Mức giảm *</label>
                                <input class="av2-input" id="discountVal" type="number" min="1" placeholder="Ví dụ: 20 hoặc 100000" required />
                            </div>
                        </div>
                    </div>
                </section>

                <!-- Right Column: Rules, Limits & Validity Window -->
                <section class="av2-card">
                    <div class="av2-card-body" style="display:flex; flex-direction:column; gap:16px;">
                        <div class="av2-card-header" style="margin-bottom:0;">
                            <div>
                                <h2 class="av2-card-title">Điều kiện áp dụng</h2>
                                <p class="av2-card-desc">Giới hạn giá trị đơn hàng, trần giảm giá và khung thời gian hiệu lực.</p>
                            </div>
                        </div>

                        <div class="av2-form-group">
                            <label class="av2-label" for="minOrder">Đơn hàng tối thiểu (VNĐ)</label>
                            <input class="av2-input" id="minOrder" type="number" min="0" value="0" placeholder="0" />
                        </div>

                        <div class="av2-form-group">
                            <label class="av2-label" for="maxDiscount">Giảm tối đa (VNĐ)</label>
                            <input class="av2-input" id="maxDiscount" type="number" min="0" placeholder="Để trống nếu không giới hạn" />
                        </div>

                        <div class="av2-form-group">
                            <label class="av2-label" for="usageLimit">Giới hạn tổng lượt dùng</label>
                            <input class="av2-input" id="usageLimit" type="number" min="1" placeholder="Để trống nếu không giới hạn" />
                        </div>

                        <div class="av2-form-group">
                            <label class="av2-label" for="startDate">Bắt đầu hiệu lực</label>
                            <input class="av2-input" id="startDate" type="datetime-local" />
                        </div>

                        <div class="av2-form-group">
                            <label class="av2-label" for="endDate">Kết thúc hiệu lực</label>
                            <input class="av2-input" id="endDate" type="datetime-local" />
                        </div>
                    </div>
                </section>
            </div>
        </div>
    </main>
</div>

<jsp:include page="/WEB-INF/views/administrator/layout/js.jsp" />
<script>
document.addEventListener("DOMContentLoaded", () => {
    const now = new Date();
    const nextMonth = new Date(Date.now() + 30 * 86400000);
    const startEl = document.getElementById("startDate");
    const endEl = document.getElementById("endDate");
    if (startEl) startEl.value = now.toISOString().slice(0, 16);
    if (endEl) endEl.value = nextMonth.toISOString().slice(0, 16);

    const saveBtn = document.getElementById("saveCouponBtn");
    saveBtn?.addEventListener("click", async () => {
        const code = (document.getElementById("couponCode").value || "").trim().toUpperCase();
        const desc = (document.getElementById("couponDesc").value || "").trim();
        const type = document.getElementById("discountType").value;
        const val = parseFloat(document.getElementById("discountVal").value);
        const minOrder = parseFloat(document.getElementById("minOrder").value) || 0;
        const maxDiscount = document.getElementById("maxDiscount").value ? parseFloat(document.getElementById("maxDiscount").value) : null;
        const usageLimit = document.getElementById("usageLimit").value ? parseInt(document.getElementById("usageLimit").value, 10) : null;
        const start = document.getElementById("startDate").value ? document.getElementById("startDate").value + ":00" : null;
        const end = document.getElementById("endDate").value ? document.getElementById("endDate").value + ":00" : null;

        if (!code) {
            AdminToast.error("Vui lòng nhập mã ưu đãi.");
            document.getElementById("couponCode").focus();
            return;
        }
        if (!val || val <= 0) {
            AdminToast.error("Mức giảm phải lớn hơn 0.");
            document.getElementById("discountVal").focus();
            return;
        }

        const payload = {
            code,
            description: desc,
            discountType: type,
            discountValue: val,
            minimumOrderAmount: minOrder,
            maximumDiscount: maxDiscount,
            usageLimit,
            startDate: start,
            endDate: end,
            active: true
        };

        try {
            saveBtn.disabled = true;
            saveBtn.innerHTML = "<span>Đang lưu...</span>";
            await AdminApi.fetchJson(`${AdminApi.ctx()}/admin/api/coupons`, {
                method: "POST",
                body: JSON.stringify(payload)
            });
            AdminToast.success(`Mã giảm giá "${code}" đã được kích hoạt thành công!`);
            setTimeout(() => {
                window.location.href = `${AdminApi.ctx()}/admin/coupons`;
            }, 500);
        } catch (err) {
            console.error("Lỗi tạo coupon:", err);
            AdminToast.error("Không thể tạo coupon: " + err.message);
            saveBtn.disabled = false;
            saveBtn.innerHTML = "<span>Lưu &amp; Kích hoạt</span>";
        }
    });
});
</script>
</body>
</html>
