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
        <jsp:include page="/WEB-INF/views/administrator/layout/header.jsp">
            <jsp:param name="pageTitle" value="Chi tiết đơn hàng #${orderId}" />
        </jsp:include>

        <div class="av2-content-wrap" style="max-width:1120px;">
            <!-- Standardized Shadcn Page Header -->
            <div class="av2-page-header">
                <div class="av2-page-header-left" style="align-items:flex-start;">
                    <a href="${env}/admin/order/list" class="av2-btn av2-btn-outline av2-btn-sm" title="Quay lại danh sách đơn hàng" aria-label="Quay lại danh sách đơn hàng">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <path d="m15 18-6-6 6-6"/>
                        </svg>
                        <span>Đơn hàng</span>
                    </a>
                    <div style="min-width:0;">
                        <div style="display:flex; align-items:center; flex-wrap:wrap; gap:8px;">
                            <h1 class="av2-page-title">Đơn hàng #${orderId}</h1>
                            <span id="orderStatusBadge" class="av2-badge av2-badge-neutral">Đang tải...</span>
                        </div>
                        <p id="orderPlacedInfo" class="av2-page-subtitle">Đang tải thông tin đơn hàng...</p>
                    </div>
                </div>

                <div class="av2-page-header-actions">
                    <a class="av2-btn av2-btn-outline" id="downloadInvoicePdfBtn" href="${env}/api/orders/${orderId}/receipt.pdf" download="nike-direct-order-${orderId}.pdf">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="7 10 12 15 17 10"/><line x1="12" y1="15" x2="12" y2="3"/>
                        </svg>
                        <span>Tải hóa đơn PDF</span>
                    </a>
                    <button class="av2-btn av2-btn-outline" id="printInvoiceBtn" type="button">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <polyline points="6 9 6 2 18 2 18 9"/><path d="M6 18H4a2 2 0 0 1-2-2v-5a2 2 0 0 1 2-2h16a2 2 0 0 1 2 2v5a2 2 0 0 1-2 2h-2"/><rect width="12" height="8" x="6" y="14"/>
                        </svg>
                        <span>In hóa đơn</span>
                    </button>
                    <button class="av2-btn av2-btn-primary" id="editStatusJumpBtn" type="button">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <path d="M17 3a2.85 2.83 0 1 1 4 4L7.5 20.5 2 22l1.5-5.5Z"/>
                        </svg>
                        <span>Cập nhật trạng thái</span>
                    </button>
                </div>
            </div>

            <!-- Shadcn 2:1 Responsive Split Grid (stacks cleanly on <1024px) -->
            <div class="av2-split-2-1">
                <!-- Left Column: Delivery Stepper & Line Items -->
                <div style="display:flex; flex-direction:column; gap:16px; min-width:0;">
                    <!-- Delivery Status Stepper Card -->
                    <section class="av2-card">
                        <div class="av2-card-body">
                            <div class="av2-card-header">
                                <div>
                                    <h2 class="av2-card-title">Tiến trình giao hàng</h2>
                                    <p id="deliveryTrackingInfo" class="av2-card-desc" style="font-family:var(--av2-font-mono); margin-top:3px;">Đang kiểm tra mã vận đơn...</p>
                                </div>
                            </div>

                            <div style="overflow-x:auto; -webkit-overflow-scrolling:touch;">
                                <div class="av2-delivery-stepper" id="orderDeliveryStepper" style="min-width:280px;">
                                    <div class="av2-stepper-track">
                                        <div class="av2-stepper-track-progress" id="stepperProgressLine" style="width:0%;"></div>
                                    </div>
                                    <div class="av2-stepper-item" id="stepProcessing">
                                        <div class="av2-stepper-circle">
                                            <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M20 6 9 17l-5-5"/></svg>
                                        </div>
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
                    </section>

                    <!-- Order Items Card -->
                    <section class="av2-card">
                        <div class="av2-card-body">
                            <div class="av2-card-header">
                                <h2 id="orderItemsTitle" class="av2-card-title">Danh sách sản phẩm</h2>
                            </div>
                            <div id="orderItemsMount" style="display:flex; flex-direction:column; gap:10px;">
                                <div class="av2-skeleton" style="height:64px;"></div>
                            </div>
                        </div>
                    </section>
                </div>

                <!-- Right Column: Payment Summary, Customer & Dispatch Controls -->
                <div style="display:flex; flex-direction:column; gap:16px; min-width:0;">
                    <!-- Order Summary Card -->
                    <section class="av2-card">
                        <div class="av2-card-body">
                            <div class="av2-card-header" style="padding-bottom:10px; border-bottom:1px solid var(--av2-hairline); align-items:center;">
                                <h2 class="av2-card-title">Tóm tắt thanh toán</h2>
                                <span id="paymentMethodBadge" class="av2-badge av2-badge-neutral">COD</span>
                            </div>

                            <div style="display:flex; flex-direction:column; gap:8px; font-size:0.8125rem; font-variant-numeric:tabular-nums;">
                                <div style="display:flex; justify-content:space-between; gap:8px; color:var(--av2-ink-500);">
                                    <span>Tạm tính tiền hàng</span>
                                    <span id="subtotalVal" style="font-weight:600; color:var(--av2-ink-950);">0₫</span>
                                </div>
                                <div style="display:flex; justify-content:space-between; gap:8px; color:var(--av2-status-success);" id="discountRow">
                                    <span id="couponCodeLabel">Giảm giá mã ưu đãi</span>
                                    <span id="discountVal" style="font-weight:600;">-0₫</span>
                                </div>
                                <div style="display:flex; justify-content:space-between; gap:8px; color:var(--av2-ink-500);">
                                    <span>Phí giao hàng</span>
                                    <span id="shippingVal" style="font-weight:600; color:var(--av2-ink-950);">0₫</span>
                                </div>
                                <div style="display:flex; justify-content:space-between; align-items:baseline; gap:8px; padding-top:10px; margin-top:4px; border-top:1px dashed var(--av2-hairline-strong); font-size:1rem; font-weight:700;">
                                    <span>Tổng thanh toán</span>
                                    <span id="totalVal" style="color:var(--av2-ink-950); font-family:var(--av2-font-mono); font-size:1.125rem;">0₫</span>
                                </div>
                            </div>
                        </div>
                    </section>

                    <!-- Customer Info Card -->
                    <section class="av2-card">
                        <div class="av2-card-body">
                            <div class="av2-card-header">
                                <h2 class="av2-card-title">Khách hàng &amp; Giao nhận</h2>
                            </div>
                            <div style="display:flex; flex-direction:column; gap:12px; font-size:0.8125rem;">
                                <div>
                                    <div style="font-size:0.72rem; color:var(--av2-ink-500); font-weight:500;">Người nhận</div>
                                    <div id="custNameVal" style="font-weight:600; color:var(--av2-ink-950); margin-top:2px;">--</div>
                                </div>
                                <div>
                                    <div style="font-size:0.72rem; color:var(--av2-ink-500); font-weight:500;">Email liên hệ</div>
                                    <div style="display:flex; align-items:center; justify-content:space-between; gap:8px; margin-top:2px;">
                                        <span id="custEmailVal" style="color:var(--av2-ink-950); overflow:hidden; text-overflow:ellipsis; white-space:nowrap;">--</span>
                                        <button class="av2-copy-btn" id="copyEmailBtn" type="button" title="Sao chép email" aria-label="Sao chép email">
                                            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                                <rect width="14" height="14" x="8" y="8" rx="2" ry="2"/><path d="M4 16c-1.1 0-2-.9-2-2V4c0-1.1.9-2 2-2h10c1.1 0 2 .9 2 2"/>
                                            </svg>
                                        </button>
                                    </div>
                                </div>
                                <div>
                                    <div style="font-size:0.72rem; color:var(--av2-ink-500); font-weight:500;">Số điện thoại</div>
                                    <div style="display:flex; align-items:center; justify-content:space-between; gap:8px; margin-top:2px;">
                                        <span id="custPhoneVal" style="color:var(--av2-ink-950); font-family:var(--av2-font-mono);">--</span>
                                        <button class="av2-copy-btn" id="copyPhoneBtn" type="button" title="Sao chép số điện thoại" aria-label="Sao chép số điện thoại">
                                            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                                <rect width="14" height="14" x="8" y="8" rx="2" ry="2"/><path d="M4 16c-1.1 0-2-.9-2-2V4c0-1.1.9-2 2-2h10c1.1 0 2 .9 2 2"/>
                                            </svg>
                                        </button>
                                    </div>
                                </div>
                                <div>
                                    <div style="font-size:0.72rem; color:var(--av2-ink-500); font-weight:500;">Địa chỉ nhận hàng</div>
                                    <div id="custAddressVal" style="color:var(--av2-ink-700); line-height:1.45; margin-top:2px;">--</div>
                                </div>
                            </div>
                        </div>
                    </section>

                    <!-- Dispatch & Status Transition Card -->
                    <section class="av2-card" id="dispatchCard">
                        <div class="av2-card-body" style="display:flex; flex-direction:column; gap:12px;">
                            <div class="av2-card-header" style="margin-bottom:0;">
                                <div>
                                    <h2 class="av2-card-title">Điều phối đơn hàng</h2>
                                    <p class="av2-card-desc">Cập nhật trạng thái xử lý và thông tin vận đơn.</p>
                                </div>
                            </div>

                            <div class="av2-form-group">
                                <label class="av2-label" for="orderStatusSelect">Trạng thái đơn</label>
                                <select class="av2-select" id="orderStatusSelect">
                                    <option value="PROCESSING">Đang xử lý (Đóng gói)</option>
                                    <option value="SHIPPING">Đang giao hàng (In Transit)</option>
                                    <option value="DELIVERED">Đã giao thành công</option>
                                    <option value="CANCELLED">Hủy đơn hàng</option>
                                </select>
                            </div>

                            <div class="av2-form-group">
                                <label class="av2-label" for="orderCarrierInput">Đơn vị vận chuyển</label>
                                <input class="av2-input" id="orderCarrierInput" type="text" list="carrierSuggestions" placeholder="GHTK, ViettelPost...">
                                <datalist id="carrierSuggestions">
                                    <option value="GHTK (Giao Hàng Tiết Kiệm)">
                                    <option value="ViettelPost">
                                    <option value="VNPost (Bưu Điện VN)">
                                    <option value="Shopee Xpress">
                                    <option value="Ahamove (Hỏa tốc)">
                                    <option value="GrabExpress">
                                </datalist>
                            </div>

                            <div class="av2-form-group">
                                <label class="av2-label" for="orderTrackingInput">Mã vận đơn (Tracking)</label>
                                <input class="av2-input" id="orderTrackingInput" type="text" placeholder="VD: GHTK-9821..." style="font-family:var(--av2-font-mono);">
                            </div>

                            <div class="av2-form-group">
                                <label class="av2-label" for="orderNoteInput">Ghi chú nội bộ</label>
                                <textarea class="av2-textarea" id="orderNoteInput" rows="2" placeholder="Ghi chú đóng gói / chuyển hàng..."></textarea>
                            </div>

                            <button class="av2-btn av2-btn-primary" id="saveOrderDetailStatusBtn" type="button" style="width:100%;">
                                Lưu cập nhật đơn hàng
                            </button>
                        </div>
                    </section>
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
