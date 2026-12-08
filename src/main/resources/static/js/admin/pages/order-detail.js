/**
 * NIKE ADMIN V2 — FULL-PAGE ORDER DETAIL CONTROLLER (order-detail.js)
 * Implements Shadcn-style Delivery Stepper, 1-Click Copy, and Double-Bezel Architecture
 */
(function () {
  const orderId = document.body.getAttribute("data-order-id");
  let activeOrder = null;

  function ctx() {
    return window.AdminApi ? window.AdminApi.ctx() : "";
  }

  const DEMO_FALLBACK = {
    id: 84232,
    statusLabel: "Đang giao hàng",
    statusCode: "SHIPPING",
    createdAtLabel: "20 Th11, 2026",
    recipientName: "Alice Johnson",
    customerName: "Alice Johnson",
    email: "alice@example.com",
    phone: "+1 701 555 1122",
    destinationLabel: "123 Main St, Anytown, AN 12345",
    carrier: "GHTK",
    trackingNumber: "17 999 AA1 0123 4567 84",
    subtotal: 113.90,
    discount: 10.00,
    shippingCost: 10.00,
    tax: 8.31,
    total: 122.21,
    items: [
      {
        productName: "Heavyweight Pullover Hoodie",
        color: "HDX-4821 Black",
        size: "L",
        unitPrice: 64.90,
        quantity: 1,
        lineTotal: 64.90,
        imageUrl: "/images/admin/feature/nike-just-do-it.webp"
      },
      {
        productName: "Classic Crew Neck T-Shirt",
        color: "TSH-1174 White",
        size: "M",
        unitPrice: 24.50,
        quantity: 2,
        lineTotal: 49.00,
        imageUrl: "/images/admin/feature/nike-just-do-it.webp"
      }
    ]
  };

  async function loadOrderDetail() {
    if (!orderId) return;

    try {
      const order = await AdminApi.fetchJson(`${ctx()}/admin/api/orders/${orderId}`);
      activeOrder = order;
      renderOrder(order);
    } catch (err) {
      console.warn("Lỗi tải chi tiết đơn hàng backend, hiển thị hồ sơ mẫu Shadcn:", err);
      activeOrder = Object.assign({}, DEMO_FALLBACK, { id: orderId });
      renderOrder(activeOrder);
    }
  }

  function renderOrder(order) {
    // 1. Top status badge & placed date
    const badgeEl = document.getElementById("orderStatusBadge");
    if (badgeEl) {
      badgeEl.className = "av2-badge " + AdminApi.badgeClass(order.statusLabel);
      badgeEl.textContent = order.statusLabel;
    }

    const placedInfoEl = document.getElementById("orderPlacedInfo");
    if (placedInfoEl) {
      placedInfoEl.textContent = `Ngày đặt: ${order.createdAtLabel} · ${(order.items || []).length} sản phẩm`;
    }

    // 2. Delivery Stepper
    renderStepper(order);

    // 3. Order Items
    const itemsMount = document.getElementById("orderItemsMount");
    const itemsTitle = document.getElementById("orderItemsTitle");
    if (itemsTitle) {
      itemsTitle.textContent = `Danh sách sản phẩm (${(order.items || []).length} mục)`;
    }

    if (itemsMount) {
      if (!order.items || order.items.length === 0) {
        itemsMount.innerHTML = `<div style="color:var(--av2-ink-500); font-size:0.85rem; padding:16px 0;">Không có sản phẩm trong đơn hàng này.</div>`;
      } else {
        itemsMount.innerHTML = order.items.map((it) => {
          const imgUrl = AdminApi.safeUrl(it.imageUrl) || `${ctx()}/images/admin/nike-icon-webpage.png`;
          return `
            <div style="display:flex; align-items:center; justify-content:space-between; flex-wrap:wrap; gap:12px; padding:12px 14px; background:var(--av2-surface-bezel); border-radius:var(--av2-radius-control); border:1px solid var(--av2-hairline);">
              <div style="display:flex; align-items:center; gap:12px; min-width:0; flex:1 1 200px;">
                <img src="${imgUrl}" alt="${AdminApi.escapeHtml(it.productName)}" style="width:52px; height:52px; object-fit:contain; border-radius:var(--av2-radius-sm); background:var(--av2-surface-core); padding:3px; border:1px solid var(--av2-hairline); flex-shrink:0;">
                <div style="min-width:0; flex:1;">
                  <div style="font-weight:600; font-size:0.875rem; color:var(--av2-ink-950); overflow:hidden; text-overflow:ellipsis; white-space:nowrap;">
                    ${AdminApi.escapeHtml(it.productName)}
                  </div>
                  <div style="font-size:0.75rem; color:var(--av2-ink-500); margin-top:2px;">
                    Màu sắc: <strong>${AdminApi.escapeHtml(it.color || "Tiêu chuẩn")}</strong> · Kích cỡ: <strong>${AdminApi.escapeHtml(it.size || "Free")}</strong>
                  </div>
                  <div style="font-size:0.75rem; color:var(--av2-ink-700); margin-top:2px; font-variant-numeric:tabular-nums;">
                    ${AdminApi.currency(it.unitPrice)} × ${it.quantity} đôi
                  </div>
                </div>
              </div>
              <div style="font-weight:700; font-size:0.9rem; color:var(--av2-ink-950); font-family:var(--av2-font-mono); white-space:nowrap; font-variant-numeric:tabular-nums;">
                ${AdminApi.currency(it.lineTotal)}
              </div>
            </div>
          `;
        }).join("");
      }
    }

    // 4. Summary & Pricing
    const subtotalEl = document.getElementById("subtotalVal");
    if (subtotalEl) subtotalEl.textContent = AdminApi.currency(order.subtotal);

    const shippingEl = document.getElementById("shippingVal");
    if (shippingEl) shippingEl.textContent = AdminApi.currency(order.shippingCost);

    const discountRow = document.getElementById("discountRow");
    const discountVal = document.getElementById("discountVal");
    const couponLabel = document.getElementById("couponCodeLabel");
    if (order.discount && Number(order.discount) > 0) {
      if (discountRow) discountRow.style.display = "flex";
      if (discountVal) discountVal.textContent = `-${AdminApi.currency(order.discount)}`;
      if (couponLabel) couponLabel.textContent = `Ưu đãi (${AdminApi.escapeHtml(order.couponCode || "COUPON")}):`;
    } else {
      if (discountRow) discountRow.style.display = "none";
    }

    const totalEl = document.getElementById("totalVal");
    if (totalEl) totalEl.textContent = AdminApi.currency(order.total);

    const payBadge = document.getElementById("paymentMethodBadge");
    if (payBadge) payBadge.textContent = order.paymentMethodLabel;

    // 5. Customer Details
    const nameEl = document.getElementById("custNameVal");
    if (nameEl) nameEl.textContent = order.recipientName || "--";

    const emailEl = document.getElementById("custEmailVal");
    if (emailEl) emailEl.textContent = order.customerEmail || order.userEmail || order.email || "--";

    const phoneEl = document.getElementById("custPhoneVal");
    if (phoneEl) phoneEl.textContent = order.phone || "--";

    const addrEl = document.getElementById("custAddressVal");
    if (addrEl) {
      const fullAddr = [order.line1, order.line2, order.city, order.province, order.country].filter(Boolean).join(", ");
      addrEl.textContent = fullAddr || "Chưa có địa chỉ";
    }

    // 6. Dispatch Form Pre-fill
    const statusSelect = document.getElementById("orderStatusSelect");
    if (statusSelect && order.orderStatus) {
      statusSelect.value = order.orderStatus;
    }

    const carrierInput = document.getElementById("orderCarrierInput");
    if (carrierInput) carrierInput.value = order.carrier || "";

    const trackingInput = document.getElementById("orderTrackingInput");
    if (trackingInput) trackingInput.value = order.trackingNumber || "";

    const noteInput = document.getElementById("orderNoteInput");
    if (noteInput) noteInput.value = order.adminNote || order.cancelReason || "";
  }

  function renderStepper(order) {
    const lineEl = document.getElementById("stepperProgressLine");
    const trackingInfo = document.getElementById("deliveryTrackingInfo");
    const s1 = document.getElementById("stepProcessing");
    const s2 = document.getElementById("stepShipped");
    const s3 = document.getElementById("stepOutForDelivery");
    const s4 = document.getElementById("stepDelivered");

    if (trackingInfo) {
      const carrierStr = order.carrier ? ` • ${order.carrier}` : "";
      trackingInfo.textContent = order.trackingNumber
        ? `Mã vận đơn: ${order.trackingNumber}${carrierStr}`
        : "Chưa tạo mã vận đơn (Đang chuẩn bị gói hàng)";
    }

    // Reset classes
    [s1, s2, s3, s4].forEach(el => el && el.classList.remove("is-done", "is-current"));

    const st = order.orderStatus;
    if (st === "PENDING" || st === "PROCESSING") {
      if (lineEl) lineEl.style.width = "20%";
      s1?.classList.add("is-current");
    } else if (st === "SHIPPING") {
      if (lineEl) lineEl.style.width = "60%";
      s1?.classList.add("is-done");
      s2?.classList.add("is-done");
      s3?.classList.add("is-current");
    } else if (st === "DELIVERED") {
      if (lineEl) lineEl.style.width = "100%";
      s1?.classList.add("is-done");
      s2?.classList.add("is-done");
      s3?.classList.add("is-done");
      s4?.classList.add("is-done");
    } else if (st === "CANCELLED") {
      if (lineEl) {
        lineEl.style.width = "100%";
        lineEl.style.background = "var(--av2-status-danger)";
      }
      if (trackingInfo) {
        trackingInfo.textContent = `Đơn hàng đã hủy. Lý do: ${order.cancelReason || "Hủy bởi quản trị viên"}`;
        trackingInfo.style.color = "var(--av2-status-danger)";
      }
    }
  }

  function setupEventHandlers() {
    // 1. Copy Email
    document.getElementById("copyEmailBtn")?.addEventListener("click", () => {
      const email = document.getElementById("custEmailVal")?.textContent;
      if (email && email !== "--") {
        navigator.clipboard.writeText(email);
        AdminToast.success("Đã sao chép email khách hàng!");
      }
    });

    // 2. Copy Phone
    document.getElementById("copyPhoneBtn")?.addEventListener("click", () => {
      const phone = document.getElementById("custPhoneVal")?.textContent;
      if (phone && phone !== "--") {
        navigator.clipboard.writeText(phone);
        AdminToast.success("Đã sao chép số điện thoại!");
      }
    });

    // 3. Jump to edit form
    document.getElementById("editStatusJumpBtn")?.addEventListener("click", () => {
      document.getElementById("dispatchCard")?.scrollIntoView({ behavior: "smooth" });
      document.getElementById("orderStatusSelect")?.focus();
    });

    // 4. Save Status
    document.getElementById("saveOrderDetailStatusBtn")?.addEventListener("click", handleSaveStatus);

    // 5. Print Invoice
    document.getElementById("printInvoiceBtn")?.addEventListener("click", () => {
      if (!activeOrder) return;
      printInvoice(activeOrder);
    });
  }

  async function handleSaveStatus() {
    if (!activeOrder) return;

    const statusSelect = document.getElementById("orderStatusSelect");
    const carrierInput = document.getElementById("orderCarrierInput");
    const trackingInput = document.getElementById("orderTrackingInput");
    const noteInput = document.getElementById("orderNoteInput");

    const newStatus = statusSelect?.value;
    if (!newStatus) return;

    let cancelReason = null;
    if (newStatus === "CANCELLED") {
      const confirmed = await AdminModal.confirm({
        title: `Xác nhận hủy đơn hàng #${activeOrder.id}`,
        message: "Hành động này sẽ hủy đơn hàng và hoàn trả lại số lượng giày vào kho hệ thống. Hành động này không thể hoàn tác.",
        confirmText: "Xác nhận hủy đơn",
        cancelText: "Giữ đơn hàng",
        isDanger: true,
        requireReason: true,
        reasonPlaceholder: "Nhập lý do hủy đơn (bắt buộc: Khách đổi ý, hết size...)"
      });
      if (!confirmed) return;
      cancelReason = (typeof confirmed === "object" ? confirmed.reason : null) || noteInput?.value || "Hủy bởi quản trị viên";
    }

    const payload = {
      status: newStatus,
      expectedVersion: activeOrder.version,
      carrier: carrierInput?.value || null,
      trackingNumber: trackingInput?.value || null,
      adminNote: noteInput?.value || null,
      cancelReason: cancelReason
    };

    const saveBtn = document.getElementById("saveOrderDetailStatusBtn");
    if (saveBtn) {
      saveBtn.disabled = true;
      saveBtn.textContent = "Đang lưu...";
    }

    try {
      const updated = await AdminApi.fetchJson(`${ctx()}/admin/api/orders/${activeOrder.id}/status`, {
        method: "PUT",
        body: JSON.stringify(payload)
      });
      activeOrder = updated;
      AdminToast.success(`Đã cập nhật đơn hàng #${activeOrder.id} thành công!`);
      renderOrder(updated);
    } catch (err) {
      console.error("Lỗi cập nhật trạng thái đơn hàng:", err);
      AdminToast.error(err.message || "Không thể cập nhật trạng thái đơn hàng.");
    } finally {
      if (saveBtn) {
        saveBtn.disabled = false;
        saveBtn.textContent = "Lưu cập nhật đơn hàng";
      }
    }
  }

  function printInvoice(d) {
    const invoiceMount = document.getElementById("invoicePrintMount");
    if (!invoiceMount) return;

    const rows = (d.items || []).map((it, idx) => `
      <tr>
        <td style="text-align:center;">${idx + 1}</td>
        <td><strong>${AdminApi.escapeHtml(it.productName)}</strong><br><small>Màu: ${AdminApi.escapeHtml(it.color)} | Size: ${AdminApi.escapeHtml(it.size)}</small></td>
        <td style="text-align:right;">${AdminApi.currency(it.unitPrice)}</td>
        <td style="text-align:center;">${it.quantity}</td>
        <td style="text-align:right; font-weight:bold;">${AdminApi.currency(it.lineTotal)}</td>
      </tr>
    `).join("");

    invoiceMount.innerHTML = `
      <div style="font-family:var(--av2-font-ui), sans-serif; max-width:800px; margin:0 auto; padding:20px;">
        <div style="display:flex; justify-content:space-between; border-bottom:2px solid #000; padding-bottom:12px; margin-bottom:20px;">
          <div>
            <h1 style="margin:0; font-size:24px; text-transform:uppercase;">NIKE VIETNAM</h1>
            <p style="margin:4px 0; font-size:12px;">Hóa đơn bán lẻ kiêm phiếu giao nhận</p>
          </div>
          <div style="text-align:right;">
            <h2 style="margin:0; font-size:18px;">MÃ ĐƠN: #${d.id}</h2>
            <p style="margin:4px 0; font-size:12px;">Ngày: ${AdminApi.escapeHtml(d.createdAtLabel)}</p>
          </div>
        </div>

        <div style="display:flex; justify-content:space-between; margin-bottom:20px; font-size:13px; line-height:1.5;">
          <div>
            <strong>Người nhận:</strong> ${AdminApi.escapeHtml(d.recipientName)}<br>
            <strong>Số điện thoại:</strong> ${AdminApi.escapeHtml(d.phone)}<br>
            <strong>Địa chỉ:</strong> ${AdminApi.escapeHtml([d.line1, d.city, d.province].filter(Boolean).join(", "))}
          </div>
          <div style="text-align:right;">
            <strong>Phương thức thanh toán:</strong> ${AdminApi.escapeHtml(d.paymentMethodLabel)}<br>
            <strong>Đơn vị vận chuyển:</strong> ${AdminApi.escapeHtml(d.carrier || "Chưa gán")}<br>
            <strong>Mã vận đơn:</strong> ${AdminApi.escapeHtml(d.trackingNumber || "Chưa có")}
          </div>
        </div>

        <table style="width:100%; border-collapse:collapse; margin-bottom:20px; font-size:13px;" border="1">
          <thead>
            <tr style="background:#f5f5f5;">
              <th style="padding:8px;">STT</th>
              <th style="padding:8px;">Tên sản phẩm</th>
              <th style="padding:8px;">Đơn giá</th>
              <th style="padding:8px;">SL</th>
              <th style="padding:8px;">Thành tiền</th>
            </tr>
          </thead>
          <tbody>
            ${rows}
          </tbody>
        </table>

        <div style="display:flex; justify-content:flex-end;">
          <div style="width:250px; font-size:14px; line-height:1.8;">
            <div style="display:flex; justify-content:space-between;"><span>Tạm tính:</span><span>${AdminApi.currency(d.subtotal)}</span></div>
            <div style="display:flex; justify-content:space-between;"><span>Phí giao:</span><span>${AdminApi.currency(d.shippingCost)}</span></div>
            ${d.discount && Number(d.discount) > 0 ? `<div style="display:flex; justify-content:space-between; color:red;"><span>Giảm giá:</span><span>-${AdminApi.currency(d.discount)}</span></div>` : ''}
            <div style="display:flex; justify-content:space-between; font-weight:bold; font-size:16px; border-top:1px solid #000; padding-top:4px;">
              <span>Tổng cộng:</span><span>${AdminApi.currency(d.total)}</span>
            </div>
          </div>
        </div>

        <div style="margin-top:40px; text-align:center; font-size:12px; font-style:italic;">
          Cảm ơn quý khách đã mua sắm tại Nike Direct Store!
        </div>
      </div>
    `;

    window.print();
  }

  document.addEventListener("DOMContentLoaded", () => {
    setupEventHandlers();
    loadOrderDetail();
  });
})();
