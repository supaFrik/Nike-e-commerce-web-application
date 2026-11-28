<%@ include file="/WEB-INF/views/common/variables.jsp" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Nike Admin — Tạo Mã Giảm Giá Mới</title>
    <jsp:include page="/WEB-INF/views/administrator/layout/css.jsp" />
</head>
<body data-admin-v2 data-page="coupon-add">
<div class="av2-shell">
    <jsp:include page="/WEB-INF/views/administrator/layout/sidebar.jsp">
        <jsp:param name="activeNav" value="coupons" />
    </jsp:include>

    <main class="av2-main">
        <jsp:include page="/WEB-INF/views/administrator/layout/header.jsp" />

        <header class="av2-topbar">
            <div class="av2-topbar-inner">
                <div>
                    <div style="font-size:0.75rem; color:var(--av2-ink-500); margin-bottom:4px;">
                        <a href="${env}/admin/coupons" style="color:var(--av2-ink-500); text-decoration:none;">Mã giảm giá</a> &nbsp;/&nbsp; <span style="color:var(--av2-ink-950); font-weight:600;">Tạo mới</span>
                    </div>
                    <h1 class="av2-page-title">Tạo Mã Giảm Giá Mới</h1>
                    <p class="av2-page-subtitle">Thiết lập thông số chiến dịch khuyến mãi và chiết khấu Nike.</p>
                </div>
                <div style="display:flex; align-items:center; gap:10px;">
                    <a class="av2-btn av2-btn-outline" href="${env}/admin/coupons">Hủy</a>
                    <button class="av2-btn av2-btn-primary" id="saveCouponBtn" type="button">
                        <span>Lưu & Kích hoạt</span>
                    </button>
                </div>
            </div>
        </header>

        <div class="av2-content-wrap">
            <div style="display:grid; grid-template-columns: repeat(12, 1fr); gap:20px; max-width:1100px;">
                <!-- Column 1: Core details (7 cols) -->
                <div style="grid-column: span 7; display:flex; flex-direction:column; gap:20px;">
                    <section class="av2-bezel">
                        <div class="av2-bezel-core" style="display:flex; flex-direction:column; gap:16px;">
                            <h3 style="margin:0; font-family:var(--av2-font-heading); font-size:1.05rem; font-weight:700;">Thông tin mã ưu đãi</h3>
                            
                            <div style="display:flex; flex-direction:column; gap:6px;">
                                <label for="couponCode" style="font-size:0.75rem; font-weight:700; text-transform:uppercase; color:var(--av2-ink-700);">Mã ưu đãi (Code) *</label>
                                <input class="av2-input" id="couponCode" type="text" placeholder="Ví dụ: NIKEVIP20" style="text-transform:uppercase; font-family:var(--av2-font-mono); font-weight:700;" required autofocus />
                                <span style="font-size:0.72rem; color:var(--av2-ink-400);">Mã viết liền không dấu, khách hàng nhập khi thanh toán.</span>
                            </div>

                            <div style="display:flex; flex-direction:column; gap:6px;">
                                <label for="couponDesc" style="font-size:0.75rem; font-weight:700; text-transform:uppercase; color:var(--av2-ink-700);">Mô tả chiến dịch</label>
                                <input class="av2-input" id="couponDesc" type="text" placeholder="Ví dụ: Giảm 20% cho thành viên mùa hè" />
                            </div>

                            <div style="display:grid; grid-template-columns: 1fr 1fr; gap:12px;">
                                <div style="display:flex; flex-direction:column; gap:6px;">
                                    <label for="discountType" style="font-size:0.75rem; font-weight:700; text-transform:uppercase; color:var(--av2-ink-700);">Loại chiết khấu *</label>
                                    <select class="av2-select" id="discountType">
                                        <option value="PERCENTAGE">Phần trăm (%)</option>
                                        <option value="FIXED_AMOUNT">Số tiền cố định (VNĐ)</option>
                                    </select>
                                </div>
                                <div style="display:flex; flex-direction:column; gap:6px;">
                                    <label for="discountVal" style="font-size:0.75rem; font-weight:700; text-transform:uppercase; color:var(--av2-ink-700);">Mức giảm *</label>
                                    <input class="av2-input" id="discountVal" type="number" min="1" placeholder="Ví dụ: 20 hoặc 100000" required />
                                </div>
                            </div>
                        </div>
                    </section>
                </div>

                <!-- Column 2: Rules & Validity (5 cols) -->
                <div style="grid-column: span 5; display:flex; flex-direction:column; gap:20px;">
                    <section class="av2-bezel">
                        <div class="av2-bezel-core" style="display:flex; flex-direction:column; gap:16px;">
                            <h3 style="margin:0; font-family:var(--av2-font-heading); font-size:1.05rem; font-weight:700;">Điều kiện áp dụng</h3>

                            <div style="display:flex; flex-direction:column; gap:6px;">
                                <label for="minOrder" style="font-size:0.75rem; font-weight:700; text-transform:uppercase; color:var(--av2-ink-700);">Đơn hàng tối thiểu (VNĐ)</label>
                                <input class="av2-input" id="minOrder" type="number" min="0" value="0" placeholder="0" />
                            </div>

                            <div style="display:flex; flex-direction:column; gap:6px;">
                                <label for="maxDiscount" style="font-size:0.75rem; font-weight:700; text-transform:uppercase; color:var(--av2-ink-700);">Giảm tối đa (VNĐ)</label>
                                <input class="av2-input" id="maxDiscount" type="number" min="0" placeholder="Để trống nếu không giới hạn" />
                            </div>

                            <div style="display:flex; flex-direction:column; gap:6px;">
                                <label for="usageLimit" style="font-size:0.75rem; font-weight:700; text-transform:uppercase; color:var(--av2-ink-700);">Giới hạn tổng lượt dùng</label>
                                <input class="av2-input" id="usageLimit" type="number" min="1" placeholder="Để trống nếu không giới hạn" />
                            </div>

                            <div style="display:grid; grid-template-columns: 1fr; gap:12px;">
                                <div style="display:flex; flex-direction:column; gap:6px;">
                                    <label for="startDate" style="font-size:0.75rem; font-weight:700; text-transform:uppercase; color:var(--av2-ink-700);">Bắt đầu hiệu lực</label>
                                    <input class="av2-input" id="startDate" type="datetime-local" />
                                </div>
                                <div style="display:flex; flex-direction:column; gap:6px;">
                                    <label for="endDate" style="font-size:0.75rem; font-weight:700; text-transform:uppercase; color:var(--av2-ink-700);">Kết thúc hiệu lực</label>
                                    <input class="av2-input" id="endDate" type="datetime-local" />
                                </div>
                            </div>
                        </div>
                    </section>
                </div>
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
            saveBtn.innerHTML = "<span>Lưu & Kích hoạt</span>";
        }
    });
});
</script>
</body>
</html>
