/**
 * NIKE ADMIN V2 — ORDER FULFILLMENT OPERATIONS (orders.js)
 */
(function () {
  const tableBody = document.getElementById("orderTableBody");
  const searchInput = document.getElementById("orderSearchInput");
  const filterTabs = document.querySelectorAll("#statusFilterTabs [data-status]");
  const countBadge = document.getElementById("orderCountBadge");

  // KPI elements
  const kpiTotal = document.getElementById("kpiTotalOrders");
  const kpiPending = document.getElementById("kpiPendingOrders");
  const kpiProcessing = document.getElementById("kpiProcessingOrders");
  const kpiDelivered = document.getElementById("kpiDeliveredOrders");

  // Drawer elements
  const drawerTitle = document.getElementById("drawerOrderTitle");
  const drawerBody = document.getElementById("drawerBody");
  const closeDrawerBtn = document.getElementById("closeDrawerBtn");
  const printOrderBtn = document.getElementById("printOrderBtn");
  const invoiceMount = document.getElementById("invoicePrintMount");

  let orders = [];
  let activeStatusFilter = "ALL";
  let activeOrderDetail = null;
  let tableTools = null;

  function initTableTools() {
    const table = document.getElementById("orderTable");
    if (table && window.AdminTableTools) {
      tableTools = AdminTableTools.setupTableEnhancements({
        tableEl: table,
        entityName: "đơn hàng",
        columnToggleBtnId: "orderColumnToggleBtn"
      });
    }
  }

  function ctx() {
    return AdminApi.ctx();
  }

  const SAMPLE_ORDERS = [
    { id: 84231, createdAtLabel: "24 Th11, 2026", customerName: "Liam Johnson", recipientName: "Liam Johnson", phone: "liam.johnson@example.com", statusLabel: "Đã giao hàng", total: 64.90, shippingMethodLabel: "Tiêu chuẩn", itemCount: 1, destinationLabel: "New York, USA" },
    { id: 84230, createdAtLabel: "22 Th11, 2026", customerName: "Emma Brown", recipientName: "Emma Brown", phone: "emma.brown@example.com", statusLabel: "Chờ thanh toán", total: 1249.00, shippingMethodLabel: "Hỏa tốc", itemCount: 1, destinationLabel: "California, USA" },
    { id: 84229, createdAtLabel: "21 Th11, 2026", customerName: "Noah Fischer", recipientName: "Noah Fischer", phone: "noah.fischer@example.com", statusLabel: "Đang giao", total: 24.50, shippingMethodLabel: "Tiêu chuẩn", itemCount: 2, destinationLabel: "Berlin, Đức" },
    { id: 84228, createdAtLabel: "19 Th11, 2026", customerName: "Olivia Martin", recipientName: "Olivia Martin", phone: "olivia.martin@example.com", statusLabel: "Đã giao hàng", total: 89.00, shippingMethodLabel: "Tiêu chuẩn", itemCount: 1, destinationLabel: "London, UK" },
    { id: 84227, createdAtLabel: "17 Th11, 2026", customerName: "Ava Wilson", recipientName: "Ava Wilson", phone: "ava.wilson@example.com", statusLabel: "Đã hủy", total: 19.99, shippingMethodLabel: "Tiêu chuẩn", itemCount: 1, destinationLabel: "Toronto, Canada" },
    { id: 84226, createdAtLabel: "15 Th11, 2026", customerName: "James Miller", recipientName: "James Miller", phone: "james.miller@example.com", statusLabel: "Đã giao hàng", total: 49.90, shippingMethodLabel: "Tiêu chuẩn", itemCount: 2, destinationLabel: "Sydney, Úc" },
    { id: 84225, createdAtLabel: "13 Th11, 2026", customerName: "Sophia Davis", recipientName: "Sophia Davis", phone: "sophia.davis@example.com", statusLabel: "Đang xử lý", total: 44.50, shippingMethodLabel: "Tiêu chuẩn", itemCount: 1, destinationLabel: "Paris, Pháp" },
    { id: 84224, createdAtLabel: "11 Th11, 2026", customerName: "Mia Garcia", recipientName: "Mia Garcia", phone: "mia.garcia@example.com", statusLabel: "Chờ thanh toán", total: 59.90, shippingMethodLabel: "Tiêu chuẩn", itemCount: 1, destinationLabel: "Madrid, TBN" },
    { id: 84223, createdAtLabel: "08 Th11, 2026", customerName: "Lucas Rodriguez", recipientName: "Lucas Rodriguez", phone: "lucas.rodriguez@example.com", statusLabel: "Đã giao hàng", total: 29.99, shippingMethodLabel: "Tiêu chuẩn", itemCount: 1, destinationLabel: "Tokyo, Nhật" },
    { id: 84222, createdAtLabel: "05 Th11, 2026", customerName: "Isabella Martinez", recipientName: "Isabella Martinez", phone: "isabella.martinez@example.com", statusLabel: "Đã hủy", total: 39.99, shippingMethodLabel: "Tiêu chuẩn", itemCount: 1, destinationLabel: "Rome, Ý" }
  ];

  async function loadOrders() {
    try {
      orders = await AdminApi.fetchJson(`${ctx()}/admin/api/page-data/orders`);
      if (!orders || orders.length === 0) {
        orders = SAMPLE_ORDERS;
      }
      updateKpis();
      renderRows();
    } catch (err) {
      console.warn("Lỗi tải đơn hàng backend, nạp danh sách mẫu:", err);
      orders = SAMPLE_ORDERS;
      updateKpis();
      renderRows();
    }
  }

  function updateKpis() {
    if (!orders) return;
    const total = orders.length;
    let pending = 0;
    let processing = 0;
    let delivered = 0;

    orders.forEach((o) => {
      const s = (o.statusLabel || "").toUpperCase();
      if (s.includes("CHỜ") || s.includes("PENDING")) pending++;
      else if (s.includes("XỬ LÝ") || s.includes("GIAO HÀNG") || s.includes("SHIPPING") || s.includes("PROCESSING")) processing++;
      else if (s.includes("GIAO THÀNH CÔNG") || s.includes("DELIVERED") || s.includes("ĐÃ GIAO")) delivered++;
    });

    if (kpiTotal) kpiTotal.textContent = total;
    if (kpiPending) kpiPending.textContent = pending;
    if (kpiProcessing) kpiProcessing.textContent = processing;
    if (kpiDelivered) kpiDelivered.textContent = delivered;
  }

  function filteredOrders() {
    const q = (searchInput?.value || "").trim().toLowerCase();
    return orders.filter((order) => {
      let matchesStatus = true;
      if (activeStatusFilter !== "ALL") {
        const s = (order.statusLabel || "").toUpperCase();
        if (activeStatusFilter === "PENDING_PAYMENT") {
          matchesStatus = s.includes("CHỜ") || s.includes("PENDING");
        } else if (activeStatusFilter === "PROCESSING") {
          matchesStatus = s.includes("XỬ LÝ") || s.includes("PROCESSING");
        } else if (activeStatusFilter === "SHIPPING") {
          matchesStatus = s.includes("ĐANG GIAO") || s.includes("SHIPPING");
        } else if (activeStatusFilter === "DELIVERED") {
          matchesStatus = s.includes("ĐÃ GIAO") || s.includes("DELIVERED");
        } else if (activeStatusFilter === "CANCELLED") {
          matchesStatus = s.includes("HỦY") || s.includes("CANCEL");
        }
      }

      const haystack = [
        order.id,
        order.customerName,
        order.recipientName,
        order.phone,
        order.destinationLabel,
        order.statusLabel
      ].join(" ").toLowerCase();

      return matchesStatus && haystack.includes(q);
    });
  }

  function renderRows() {
    const visible = filteredOrders();
    if (countBadge) {
      countBadge.textContent = `${visible.length} / ${orders.length} đơn hàng`;
    }

    if (!tableBody) return;

    if (!visible.length) {
      tableBody.innerHTML = window.AdminTableTools
        ? AdminTableTools.emptyRow(9, "Không tìm thấy đơn hàng", "Thử thay đổi trạng thái hoặc từ khóa tìm kiếm đơn hàng.")
        : `<tr><td colspan="9" style="text-align:center; padding:48px; color:var(--av2-ink-500);">Không tìm thấy đơn hàng nào phù hợp.</td></tr>`;
      return;
    }

    tableBody.innerHTML = visible.map((order) => {
      const badgeCls = AdminApi.badgeClass(order.statusLabel);
      return `
        <tr data-order-id="${order.id}" data-id="${order.id}" style="cursor:pointer;">
          <td style="font-family:var(--av2-font-mono); font-weight:700; color:var(--av2-ink-950);">#${order.id}</td>
          <td style="color:var(--av2-ink-500); font-size:0.8rem;">${AdminApi.escapeHtml(order.createdAtLabel)}</td>
          <td>
            <div style="font-weight:600; color:var(--av2-ink-950);">${AdminApi.escapeHtml(order.recipientName || order.customerName)}</div>
            <div style="font-size:0.75rem; color:var(--av2-ink-500);">${AdminApi.escapeHtml(order.phone || "Chưa có SĐT")}</div>
          </td>
          <td><span class="av2-badge ${badgeCls}">${AdminApi.escapeHtml(order.statusLabel)}</span></td>
          <td style="font-weight:700; color:var(--av2-ink-950); font-variant-numeric:tabular-nums;">${AdminApi.currency(order.total)}</td>
          <td style="font-size:0.8rem;">${AdminApi.escapeHtml(order.shippingMethodLabel || "Tiêu chuẩn")}</td>
          <td style="text-align:center;"><span class="av2-badge av2-badge-neutral">${order.itemCount || 1} món</span></td>
          <td style="font-size:0.8rem; max-width:180px; overflow:hidden; text-overflow:ellipsis; white-space:nowrap;">${AdminApi.escapeHtml(order.destinationLabel || "Chưa có")}</td>
          <td style="text-align:right;">
            <a class="av2-btn av2-btn-secondary" href="${ctx()}/admin/order/${order.id}" style="padding:4px 12px; font-size:0.78rem;" data-action="inspect" data-id="${order.id}">
              Chi tiết ↗
            </a>
          </td>
        </tr>
      `;
    }).join("");

    if (tableTools) tableTools.wireRowCheckboxes();

    tableBody.querySelectorAll("[data-order-id]").forEach((row) => {
      row.addEventListener("click", (e) => {
        if (e.target.closest("input, a, button")) return;
        const id = Number(row.dataset.orderId);
        openOrderDetail(id);
      });
    });
  }

  async function openOrderDetail(orderId) {
    AdminDrawer.open("orderDetailDrawer");
    if (drawerTitle) drawerTitle.textContent = `Đơn hàng #${orderId}`;
    const fullDetailLink = document.getElementById("viewFullOrderDetailBtn");
    if (fullDetailLink) fullDetailLink.href = `${ctx()}/admin/order/${orderId}`;
    if (drawerBody) {
      drawerBody.innerHTML = `
        <div style="display:flex; flex-direction:column; gap:16px;">
          <div class="av2-skeleton" style="height:60px;"></div>
          <div class="av2-skeleton" style="height:120px;"></div>
          <div class="av2-skeleton" style="height:160px;"></div>
        </div>
      `;
    }

    try {
      const detail = await AdminApi.fetchJson(`${ctx()}/admin/api/orders/${orderId}`);
      activeOrderDetail = detail;
      renderDrawerContent(detail);
    } catch (err) {
      if (drawerBody) {
        drawerBody.innerHTML = `
          <div style="padding:24px; text-align:center; color:var(--av2-status-danger);">
            ${AdminApi.escapeHtml(err.message)}
          </div>
        `;
      }
      AdminToast.error("Không thể tải chi tiết đơn hàng #" + orderId);
    }
  }

  function renderDrawerContent(detail) {
    if (!drawerBody) return;
    const badgeCls = AdminApi.badgeClass(detail.statusLabel);

    const fullAddress = [
      detail.line1,
      detail.line2,
      detail.city,
      detail.province,
      detail.country
    ].filter(Boolean).join(", ");

    const itemsHtml = (detail.items || []).map((item) => {
      const img = AdminApi.safeUrl(item.imageUrl) || `${ctx()}/images/admin/nike-icon-webpage.png`;
      return `
        <div style="display:flex; align-items:center; gap:14px; padding:12px; background:var(--av2-surface-bezel); border-radius:var(--av2-radius-md); border:1px solid var(--av2-hairline);">
          <img src="${img}" alt="${AdminApi.escapeHtml(item.productName)}" style="width:52px; height:52px; object-fit:contain; border-radius:var(--av2-radius-sm); background:var(--av2-surface-core); padding:3px; border:1px solid var(--av2-hairline); flex-shrink:0;">
          <div style="flex:1; min-width:0;">
            <div style="font-weight:600; font-size:0.86rem; color:var(--av2-ink-950); overflow:hidden; text-overflow:ellipsis; white-space:nowrap;">
              ${AdminApi.escapeHtml(item.productName)}
            </div>
            <div style="font-size:0.75rem; color:var(--av2-ink-500); margin-top:2px;">
              Màu: <strong>${AdminApi.escapeHtml(item.color || "Tiêu chuẩn")}</strong> · Size: <strong>${AdminApi.escapeHtml(item.size || "Free")}</strong>
            </div>
            <div style="font-size:0.75rem; color:var(--av2-ink-700); margin-top:2px;">
              ${AdminApi.currency(item.unitPrice)} × ${item.quantity} đôi
            </div>
          </div>
          <div style="font-weight:700; font-size:0.88rem; color:var(--av2-ink-950); font-variant-numeric:tabular-nums;">
            ${AdminApi.currency(item.lineTotal)}
          </div>
        </div>
      `;
    }).join("");

    drawerBody.innerHTML = `
      <!-- Recipient card -->
      <div style="padding:16px; background:var(--av2-surface-subtle); border-radius:var(--av2-radius-md); border:1px solid var(--av2-hairline); display:flex; flex-direction:column; gap:8px;">
        <div style="display:flex; justify-content:space-between; align-items:center;">
          <span style="font-size:0.72rem; font-weight:700; color:var(--av2-ink-500); text-transform:uppercase;">Thông tin giao nhận</span>
          <span class="av2-badge ${badgeCls}">${AdminApi.escapeHtml(detail.statusLabel)}</span>
        </div>
        <div style="font-size:0.92rem; font-weight:700; color:var(--av2-ink-950);">
          ${AdminApi.escapeHtml(detail.recipientName)} · ${AdminApi.escapeHtml(detail.phone)}
        </div>
        <div style="font-size:0.82rem; color:var(--av2-ink-700); line-height:1.4;">
          ${AdminApi.escapeHtml(fullAddress || "Chưa có địa chỉ")}
        </div>
        <div style="display:flex; gap:12px; font-size:0.78rem; color:var(--av2-ink-500); margin-top:4px; padding-top:6px; border-top:1px solid var(--av2-hairline);">
          <span>Thanh toán: <strong>${AdminApi.escapeHtml(detail.paymentMethodLabel)}</strong></span>
          <span>Vận chuyển: <strong>${AdminApi.escapeHtml(detail.shippingMethodLabel)}</strong></span>
        </div>
      </div>

      <!-- Order items -->
      <div>
        <div style="font-size:0.75rem; font-weight:700; letter-spacing:0.12em; text-transform:uppercase; color:var(--av2-ink-500); margin-bottom:10px;">
          Sản phẩm trong đơn (${(detail.items || []).length} mục)
        </div>
        <div style="display:flex; flex-direction:column; gap:8px;">
          ${itemsHtml || '<div style="color:var(--av2-ink-500); font-size:0.82rem;">Không có sản phẩm trong đơn</div>'}
        </div>
      </div>

      <!-- Financial breakdown -->
      <div style="padding:14px 16px; background:var(--av2-surface-core); border-radius:var(--av2-radius-md); border:1px solid var(--av2-hairline); display:flex; flex-direction:column; gap:6px; font-size:0.82rem;">
        <div style="display:flex; justify-content:space-between; color:var(--av2-ink-500);">
          <span>Tạm tính tiền hàng:</span>
          <span style="font-weight:600; color:var(--av2-ink-950);">${AdminApi.currency(detail.subtotal)}</span>
        </div>
        <div style="display:flex; justify-content:space-between; color:var(--av2-ink-500);">
          <span>Phí vận chuyển:</span>
          <span style="font-weight:600; color:var(--av2-ink-950);">${AdminApi.currency(detail.shippingCost)}</span>
        </div>
        ${detail.discount && Number(detail.discount) > 0 ? `
          <div style="display:flex; justify-content:space-between; color:var(--av2-status-danger);">
            <span>Mã giảm giá (${AdminApi.escapeHtml(detail.couponCode || "VOUCHER")}):</span>
            <span style="font-weight:600;">-${AdminApi.currency(detail.discount)}</span>
          </div>
        ` : ''}
        <div style="display:flex; justify-content:space-between; padding-top:8px; margin-top:4px; border-top:1px dashed var(--av2-hairline-strong); font-size:1rem; font-weight:700; color:var(--av2-ink-950);">
          <span>Tổng thanh toán:</span>
          <span style="color:var(--av2-accent-crimson); font-family:var(--av2-font-display);">${AdminApi.currency(detail.total)}</span>
        </div>
      </div>

      <!-- Status transition panel -->
      <div style="padding:16px; background:var(--av2-surface-bezel); border-radius:var(--av2-radius-md); border:1px solid var(--av2-hairline-strong); display:flex; flex-direction:column; gap:12px;">
        <div style="font-size:0.75rem; font-weight:700; letter-spacing:0.08em; text-transform:uppercase; color:var(--av2-ink-950);">
          Điều phối &amp; Chuyển trạng thái
        </div>

        <div>
          <label style="display:block; font-size:0.75rem; font-weight:600; margin-bottom:4px; color:var(--av2-ink-700);" for="updateOrderStatusSelect">Trạng thái tiếp theo:</label>
          <select class="av2-select" id="updateOrderStatusSelect" style="width:100%;">
            <option value="PROCESSING" ${detail.orderStatus === 'PROCESSING' ? 'selected' : ''}>Đang xử lý (Đóng gói)</option>
            <option value="SHIPPING" ${detail.orderStatus === 'SHIPPING' ? 'selected' : ''}>Đang giao hàng (In Transit)</option>
            <option value="DELIVERED" ${detail.orderStatus === 'DELIVERED' ? 'selected' : ''}>Đã giao thành công</option>
            <option value="CANCELLED" ${detail.orderStatus === 'CANCELLED' ? 'selected' : ''}>Hủy đơn hàng</option>
          </select>
        </div>

        <div style="display:grid; grid-template-columns:repeat(auto-fit, minmax(170px, 1fr)); gap:10px;">
          <div>
            <label style="display:block; font-size:0.75rem; font-weight:600; margin-bottom:4px; color:var(--av2-ink-700);" for="updateCarrierInput">Đơn vị vận chuyển:</label>
            <input class="av2-input" id="updateCarrierInput" type="text" list="carrierSuggestions" placeholder="GHTK, ViettelPost..." value="${AdminApi.escapeHtml(detail.carrier || '')}" style="width:100%;">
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
            <label style="display:block; font-size:0.75rem; font-weight:600; margin-bottom:4px; color:var(--av2-ink-700);" for="updateTrackingInput">Mã vận đơn (Tracking):</label>
            <input class="av2-input" id="updateTrackingInput" type="text" placeholder="VD: GHTK-9821..." value="${AdminApi.escapeHtml(detail.trackingNumber || '')}" style="width:100%; font-family:var(--av2-font-mono);">
          </div>
        </div>

        <div>
          <label style="display:block; font-size:0.75rem; font-weight:600; margin-bottom:4px; color:var(--av2-ink-700);" for="updateAdminNoteInput">Ghi chú vận hành / Lý do hủy:</label>
          <textarea class="av2-textarea" id="updateAdminNoteInput" rows="2" placeholder="Ghi chú nội bộ cho ca giao nhận..." style="width:100%; resize:vertical;">${AdminApi.escapeHtml(detail.adminNote || detail.cancelReason || '')}</textarea>
        </div>

        <button class="av2-btn av2-btn-primary" id="saveOrderStatusBtn" type="button" style="width:100%; margin-top:4px;">
          Lưu cập nhật trạng thái
        </button>
      </div>
    `;

    const saveBtn = document.getElementById("saveOrderStatusBtn");
    if (saveBtn) {
      saveBtn.addEventListener("click", () => handleSaveOrderStatus(detail.id, detail.version));
    }

    const drawerEl = document.getElementById("orderDetailDrawer");
    if (drawerEl) {
      drawerEl.onkeydown = (e) => {
        if ((e.ctrlKey || e.metaKey) && e.key === "Enter") {
          e.preventDefault();
          handleSaveOrderStatus(detail.id, detail.version);
        }
      };
    }
  }

  async function handleSaveOrderStatus(orderId, expectedVersion) {
    const statusSelect = document.getElementById("updateOrderStatusSelect");
    const carrierInput = document.getElementById("updateCarrierInput");
    const trackingInput = document.getElementById("updateTrackingInput");
    const noteInput = document.getElementById("updateAdminNoteInput");

    const newStatus = statusSelect?.value;
    if (!newStatus) return;

    let cancelReason = null;
    if (newStatus === "CANCELLED") {
      const confirmed = await AdminModal.confirm({
        title: "Xác nhận hủy đơn hàng #" + orderId,
        message: "Hành động này sẽ hủy đơn hàng và hoàn trả lại số lượng giày vào tồn kho hệ thống. Hành động này không thể hoàn tác.",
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
      expectedVersion: expectedVersion,
      carrier: carrierInput?.value || null,
      trackingNumber: trackingInput?.value || null,
      adminNote: noteInput?.value || null,
      cancelReason: cancelReason
    };

    const saveBtn = document.getElementById("saveOrderStatusBtn");
    if (saveBtn) {
      saveBtn.disabled = true;
      saveBtn.textContent = "Đang lưu...";
    }

    try {
      const updated = await AdminApi.fetchJson(`${ctx()}/admin/api/orders/${orderId}/status`, {
        method: "PUT",
        body: JSON.stringify(payload)
      });
      activeOrderDetail = updated;
      AdminToast.success("Đã cập nhật trạng thái đơn hàng #" + orderId);
      renderDrawerContent(updated);
      loadOrders(); // Refresh table in background
    } catch (err) {
      AdminToast.error(err.message || "Không thể cập nhật trạng thái đơn hàng.");
      if (saveBtn) {
        saveBtn.disabled = false;
        saveBtn.textContent = "Lưu cập nhật trạng thái";
      }
    }
  }

  function handlePrintInvoice() {
    if (!activeOrderDetail || !invoiceMount) {
      AdminToast.warn("Vui lòng mở một đơn hàng trước khi in.");
      return;
    }

    const d = activeOrderDetail;
    const itemsRows = (d.items || []).map((it, idx) => `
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
            <strong>Hình thức thanh toán:</strong> ${AdminApi.escapeHtml(d.paymentMethodLabel)}<br>
            <strong>Vận chuyển:</strong> ${AdminApi.escapeHtml(d.shippingMethodLabel)}<br>
            <strong>Đơn vị vận chuyển:</strong> ${AdminApi.escapeHtml(d.carrier || 'Chưa gán')} - ${AdminApi.escapeHtml(d.trackingNumber || '')}
          </div>
        </div>

        <table class="invoice-table" style="width:100%; border-collapse:collapse; margin-bottom:20px; font-size:13px;">
          <thead>
            <tr style="background:#f0f0f0;">
              <th style="border:1px solid #ddd; padding:8px; width:40px;">STT</th>
              <th style="border:1px solid #ddd; padding:8px; text-align:left;">Sản phẩm</th>
              <th style="border:1px solid #ddd; padding:8px; text-align:right;">Đơn giá</th>
              <th style="border:1px solid #ddd; padding:8px; width:60px;">SL</th>
              <th style="border:1px solid #ddd; padding:8px; text-align:right;">Thành tiền</th>
            </tr>
          </thead>
          <tbody>
            ${itemsRows}
          </tbody>
        </table>

        <div style="display:flex; justify-content:flex-end; font-size:14px; line-height:1.8;">
          <div style="min-width:260px;">
            <div style="display:flex; justify-content:space-between;"><span>Tạm tính:</span> <span>${AdminApi.currency(d.subtotal)}</span></div>
            <div style="display:flex; justify-content:space-between;"><span>Phí vận chuyển:</span> <span>${AdminApi.currency(d.shippingCost)}</span></div>
            ${d.discount > 0 ? `<div style="display:flex; justify-content:space-between; color:red;"><span>Giảm giá:</span> <span>-${AdminApi.currency(d.discount)}</span></div>` : ''}
            <div style="display:flex; justify-content:space-between; font-size:16px; font-weight:bold; border-top:1px solid #000; padding-top:6px; margin-top:6px;">
              <span>Tổng thanh toán:</span> <span>${AdminApi.currency(d.total)}</span>
            </div>
          </div>
        </div>

        <div style="margin-top:40px; display:flex; justify-content:space-between; text-align:center; font-size:13px;">
          <div>
            <strong>Người nhận hàng</strong><br>
            <span style="font-size:11px; color:#888;">(Ký và ghi rõ họ tên)</span>
          </div>
          <div>
            <strong>Nhân viên giao nhận</strong><br>
            <span style="font-size:11px; color:#888;">(Ký và ghi rõ họ tên)</span>
          </div>
        </div>
      </div>
    `;

    window.print();
  }

  // Event Listeners
  filterTabs.forEach((tab) => {
    tab.addEventListener("click", () => {
      filterTabs.forEach((t) => t.classList.remove("is-active"));
      tab.classList.add("is-active");
      activeStatusFilter = tab.dataset.status;
      renderRows();
    });
  });

  searchInput?.addEventListener("input", renderRows);
  closeDrawerBtn?.addEventListener("click", () => AdminDrawer.close("orderDetailDrawer"));
  printOrderBtn?.addEventListener("click", handlePrintInvoice);

  // Initial load
  initTableTools();

  const exportOrdersBtn = document.getElementById("exportOrdersXlsxBtn");
  const exportOrdersLabel = document.getElementById("exportOrdersXlsxLabel");

  function getSelectedOrderIds() {
    return Array.from(document.querySelectorAll("#orderTableBody input.av2-row-checkbox:checked"))
      .map(cb => cb.closest("tr")?.dataset.id || cb.closest("tr")?.dataset.orderId)
      .filter(Boolean);
  }

  function refreshOrdersExportLabel() {
    if (!exportOrdersLabel) return;
    const count = getSelectedOrderIds().length;
    exportOrdersLabel.textContent = count > 0 ? `Xuất Excel (${count})` : "Xuất Excel (.xlsx)";
  }

  document.getElementById("orderTable")?.addEventListener("change", (e) => {
    if (e.target && e.target.type === "checkbox") {
      refreshOrdersExportLabel();
    }
  });

  exportOrdersBtn?.addEventListener("click", async () => {
    const params = new URLSearchParams();
    const selectedIds = getSelectedOrderIds();
    if (selectedIds.length > 0) {
      params.set("ids", selectedIds.join(","));
    } else {
      if (activeStatusFilter && activeStatusFilter !== "ALL") params.set("status", activeStatusFilter);
      const q = (searchInput?.value || "").trim();
      if (q) params.set("q", q);
    }

    const prevText = exportOrdersLabel ? exportOrdersLabel.textContent : "";
    exportOrdersBtn.disabled = true;
    if (exportOrdersLabel) exportOrdersLabel.textContent = "Đang xuất...";
    try {
      const res = await fetch(`${ctx()}/admin/api/export/orders.xlsx?${params.toString()}`, {
        method: "GET",
        credentials: "same-origin"
      });
      if (!res.ok) {
        let errMsg = `Lỗi xuất Excel (${res.status})`;
        try { const j = await res.json(); if (j.message) errMsg = j.message; } catch (_) {}
        throw new Error(errMsg);
      }
      const blob = await res.blob();
      const cd = res.headers.get("Content-Disposition") || "";
      const match = /filename="([^"]+)"/.exec(cd);
      const filename = match ? match[1] : "nike-direct-orders.xlsx";
      const url = URL.createObjectURL(blob);
      const a = document.createElement("a");
      a.href = url;
      a.download = filename;
      document.body.appendChild(a);
      a.click();
      document.body.removeChild(a);
      URL.revokeObjectURL(url);
      AdminToast.success(`Đã xuất tệp Excel "${filename}".`);
    } catch (err) {
      console.error("Orders Excel export failed:", err);
      AdminToast.error(err.message || "Không thể xuất tệp Excel đơn hàng.");
    } finally {
      exportOrdersBtn.disabled = false;
      if (exportOrdersLabel) exportOrdersLabel.textContent = prevText || "Xuất Excel (.xlsx)";
      refreshOrdersExportLabel();
    }
  });

  loadOrders();
})();
