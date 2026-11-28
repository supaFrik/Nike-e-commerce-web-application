<%@ include file="/WEB-INF/views/common/variables.jsp" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Đơn hàng #${orderId} — Chi tiết đơn hàng</title>
    <jsp:include page="/WEB-INF/views/administrator/layout/css.jsp" />
</head>
<body data-admin-v2 data-page="order-detail" data-order-id="${orderId}">
<div class="av2-shell">
    <jsp:include page="/WEB-INF/views/administrator/layout/sidebar.jsp">
        <jsp:param name="activeNav" value="orders" />
    </jsp:include>

    <main class="av2-main">
        <jsp:include page="/WEB-INF/views/administrator/layout/header.jsp" />

        <div class="av2-content" style="max-width:1300px; margin:0 auto; padding:28px;">
            <!-- Top action bar -->
            <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:24px;">
                <div style="display:flex; align-items:center; gap:14px;">
                    <a href="${env}/admin/order/list" class="av2-icon-btn" title="Quay lại danh sách đơn hàng">
                        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="m15 18-6-6 6-6"/></svg>
                    </a>
                    <div>
                        <div style="display:flex; align-items:center; gap:10px;">
                            <h1 class="av2-page-title" style="margin:0; font-size:1.45rem;">Đơn hàng #${orderId}</h1>
                            <span id="orderStatusBadge" class="av2-badge av2-badge-neutral">Đang tải...</span>
                        </div>
                        <p id="orderPlacedInfo" class="av2-page-subtitle" style="margin-top:2px;">Đang tải thông tin đơn hàng...</p>
                    </div>
                </div>

                <div style="display:flex; align-items:center; gap:10px;">
                    <button class="av2-btn av2-btn-outline" id="printInvoiceBtn" type="button">
                        <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><polyline points="6 9 6 2 18 2 18 9"/><path d="M6 18H4a2 2 0 0 1-2-2v-5a2 2 0 0 1 2-2h16a2 2 0 0 1 2 2v5a2 2 0 0 1-2 2h-2"/><rect width="12" height="8" x="6" y="14"/></svg>
                        <span>In hóa đơn</span>
                    </button>
                    <button class="av2-btn av2-btn-primary" id="editStatusJumpBtn" type="button">
                        <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><path d="M17 3a2.85 2.83 0 1 1 4 4L7.5 20.5 2 22l1.5-5.5Z"/></svg>
                        <span>Cập nhật trạng thái</span>
                    </button>
                </div>
            </div>

            <!-- Two-column layout: 65% left / 35% right -->
            <div style="display:grid; grid-template-columns:1fr 380px; gap:24px; align-items:start;">
                <!-- Left Column -->
                <div style="display:flex; flex-direction:column; gap:20px;">
                    <!-- Delivery Status Stepper Card -->
                    <div class="av2-bezel">
                        <div class="av2-bezel-core" style="padding:24px;">
                            <div style="display:flex; justify-content:space-between; align-items:flex-start; margin-bottom:12px;">
                                <div>
                                    <h3 style="margin:0; font-size:1.05rem; font-weight:700; color:var(--av2-ink-950);">Tiến trình giao hàng (Delivery status)</h3>
                                    <p id="deliveryTrackingInfo" style="margin:4px 0 0; font-size:0.8rem; color:var(--av2-ink-500); font-family:var(--av2-font-mono);">Đang kiểm tra mã vận đơn...</p>
                                </div>
                            </div>

                            <div class="av2-delivery-stepper" id="orderDeliveryStepper">
                                <div class="av2-stepper-track">
                                    <div class="av2-stepper-track-progress" id="stepperProgressLine" style="width:0%;"></div>
                                </div>
                                <div class="av2-stepper-item" id="stepProcessing">
                                    <div class="av2-stepper-circle">✓</div>
                                    <div class="av2-stepper-label">Chờ xử lý</div>
                                    <div class="av2-stepper-sub" id="stepProcessingDate">Khởi tạo</div>
                                </div>
                                <div class="av2-stepper-item" id="stepShipped">
                                    <div class="av2-stepper-circle">2</div>
                                    <div class="av2-stepper-label">Đang giao</div>
                                    <div class="av2-stepper-sub" id="stepShippedDate">Xuất kho</div>
                                </div>
                                <div class="av2-stepper-item" id="stepOutForDelivery">
                                    <div class="av2-stepper-circle">3</div>
                                    <div class="av2-stepper-label">Phát bưu tá</div>
                                    <div class="av2-stepper-sub" id="stepOutDate">Đang chuyển</div>
                                </div>
                                <div class="av2-stepper-item" id="stepDelivered">
                                    <div class="av2-stepper-circle">4</div>
                                    <div class="av2-stepper-label">Thành công</div>
                                    <div class="av2-stepper-sub" id="stepDeliveredDate">Đã nhận</div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Order Items Card -->
                    <div class="av2-bezel">
                        <div class="av2-bezel-core" style="padding:24px;">
                            <h3 id="orderItemsTitle" style="margin:0 0 16px; font-size:1.05rem; font-weight:700; color:var(--av2-ink-950);">Danh sách sản phẩm</h3>
                            <div id="orderItemsMount" style="display:flex; flex-direction:column; gap:12px;">
                                <div class="av2-skeleton" style="height:60px;"></div>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Right Column -->
                <div style="display:flex; flex-direction:column; gap:20px;">
                    <!-- Order Summary Card -->
                    <div class="av2-bezel">
                        <div class="av2-bezel-core" style="padding:22px;">
                            <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:14px; padding-bottom:10px; border-bottom:1px solid var(--av2-hairline);">
                                <h3 style="margin:0; font-size:0.95rem; font-weight:700; color:var(--av2-ink-950);">Tóm tắt thanh toán</h3>
                                <span id="paymentMethodBadge" class="av2-badge av2-badge-neutral" style="font-size:0.75rem;">COD</span>
                            </div>

                            <div style="display:flex; flex-direction:column; gap:8px; font-size:0.85rem;">
                                <div style="display:flex; justify-content:space-between; color:var(--av2-ink-500);">
                                    <span>Tạm tính tiền hàng:</span>
                                    <span id="subtotalVal" style="font-weight:600; color:var(--av2-ink-950);">0 ₫</span>
                                </div>
                                <div style="display:flex; justify-content:space-between; color:var(--av2-status-success);" id="discountRow">
                                    <span id="couponCodeLabel">Giảm giá mã ưu đãi:</span>
                                    <span id="discountVal" style="font-weight:600;">-0 ₫</span>
                                </div>
                                <div style="display:flex; justify-content:space-between; color:var(--av2-ink-500);">
                                    <span>Phí giao hàng:</span>
                                    <span id="shippingVal" style="font-weight:600; color:var(--av2-ink-950);">0 ₫</span>
                                </div>
                                <div style="display:flex; justify-content:space-between; padding-top:10px; margin-top:6px; border-top:1px dashed var(--av2-hairline-strong); font-size:1.15rem; font-weight:700;">
                                    <span>Tổng thanh toán:</span>
                                    <span id="totalVal" style="color:var(--av2-accent-crimson); font-family:var(--av2-font-mono);">0 ₫</span>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Customer Info Card -->
                    <div class="av2-bezel">
                        <div class="av2-bezel-core" style="padding:22px;">
                            <h3 style="margin:0 0 14px; font-size:0.95rem; font-weight:700; color:var(--av2-ink-950);">Khách hàng & Giao nhận</h3>
                            <div style="display:flex; flex-direction:column; gap:10px; font-size:0.85rem;">
                                <div>
                                    <div style="font-size:0.72rem; text-transform:uppercase; color:var(--av2-ink-500); font-weight:700;">Người nhận</div>
                                    <div id="custNameVal" style="font-weight:700; color:var(--av2-ink-950); margin-top:2px;">--</div>
                                </div>
                                <div>
                                    <div style="font-size:0.72rem; text-transform:uppercase; color:var(--av2-ink-500); font-weight:700;">Email liên hệ</div>
                                    <div style="display:flex; align-items:center; justify-content:space-between; margin-top:2px;">
                                        <span id="custEmailVal" style="color:var(--av2-ink-950);">--</span>
                                        <button class="av2-icon-btn" id="copyEmailBtn" type="button" style="width:26px; height:26px;" title="Sao chép email">📋</button>
                                    </div>
                                </div>
                                <div>
                                    <div style="font-size:0.72rem; text-transform:uppercase; color:var(--av2-ink-500); font-weight:700;">Số điện thoại</div>
                                    <div style="display:flex; align-items:center; justify-content:space-between; margin-top:2px;">
                                        <span id="custPhoneVal" style="color:var(--av2-ink-950); font-family:var(--av2-font-mono);">--</span>
                                        <button class="av2-icon-btn" id="copyPhoneBtn" type="button" style="width:26px; height:26px;" title="Sao chép SĐT">📋</button>
                                    </div>
                                </div>
                                <div>
                                    <div style="font-size:0.72rem; text-transform:uppercase; color:var(--av2-ink-500); font-weight:700;">Địa chỉ nhận hàng</div>
                                    <div id="custAddressVal" style="color:var(--av2-ink-700); line-height:1.4; margin-top:2px;">--</div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Dispatch & Status Transition Card -->
                    <div class="av2-bezel" id="dispatchCard">
                        <div class="av2-bezel-core" style="padding:22px; display:flex; flex-direction:column; gap:12px;">
                            <h3 style="margin:0; font-size:0.95rem; font-weight:700; color:var(--av2-ink-950);">Điều phối đơn hàng</h3>
                            <div>
                                <label style="display:block; font-size:0.75rem; font-weight:600; margin-bottom:4px; color:var(--av2-ink-700);">Trạng thái đơn:</label>
                                <select class="av2-input" id="orderStatusSelect" style="width:100%;">
                                    <option value="PROCESSING">Đang xử lý (Đóng gói)</option>
                                    <option value="SHIPPING">Đang giao hàng (In Transit)</option>
                                    <option value="DELIVERED">Đã giao thành công</option>
                                    <option value="CANCELLED">Hủy đơn hàng</option>
                                </select>
                            </div>
                            <div>
                                <label style="display:block; font-size:0.75rem; font-weight:600; margin-bottom:4px; color:var(--av2-ink-700);">Đơn vị vận chuyển:</label>
                                <input class="av2-input" id="orderCarrierInput" type="text" list="carrierSuggestions" placeholder="GHTK, ViettelPost..." style="width:100%;">
                                <datalist id="carrierSuggestions">
                                    <option value="GHTK (Giao Hàng Tiết Kiệm)">
                                    <option value="ViettelPost">
                                    <option value="VNPost (Bưu Điện VN)">
                                    <option value="Shopee Xpress">
                                    <option value="Ahamove (Hỏa tốc)">
                                    <option value="GrabExpress">
                                </datalist>
                            </div>
                            <div>
                                <label style="display:block; font-size:0.75rem; font-weight:600; margin-bottom:4px; color:var(--av2-ink-700);">Mã vận đơn (Tracking):</label>
                                <input class="av2-input" id="orderTrackingInput" type="text" placeholder="VD: GHTK-9821..." style="width:100%; font-family:var(--av2-font-mono);">
                            </div>
                            <div>
                                <label style="display:block; font-size:0.75rem; font-weight:600; margin-bottom:4px; color:var(--av2-ink-700);">Ghi chú nội bộ:</label>
                                <textarea class="av2-input" id="orderNoteInput" rows="2" placeholder="Ghi chú đóng gói / chuyển hàng..." style="width:100%; resize:vertical;"></textarea>
                            </div>
                            <button class="av2-btn av2-btn-primary" id="saveOrderDetailStatusBtn" type="button" style="width:100%; margin-top:4px;">
                                Lưu cập nhật đơn hàng
                            </button>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Hidden printable mount -->
        <div id="invoicePrintMount" class="av2-print-only"></div>
    </main>
</div>

<jsp:include page="/WEB-INF/views/administrator/layout/js.jsp" />
<script src="${env}/js/admin/pages/order-detail.js"></script>
</body>
</html>
