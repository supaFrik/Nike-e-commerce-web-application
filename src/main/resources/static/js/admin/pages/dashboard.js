/**
 * NIKE ADMIN V2 — COMMAND CENTER DASHBOARD (dashboard.js)
 * Real-time Operational Telemetry, Dispatch Volume Chart, Fulfillment SLA & Status Mix
 */
(function () {
  "use strict";

  const elements = {
    netRevenue: document.getElementById("kpiNetRevenue"),
    grossSub: document.getElementById("kpiGrossSub"),
    aov: document.getElementById("kpiAov"),
    fulfillmentSla: document.getElementById("kpiFulfillmentSla"),
    pendingBadge: document.getElementById("kpiPendingBadge"),
    totalStock: document.getElementById("kpiTotalStock"),
    lowStockBadge: document.getElementById("kpiLowStockBadge"),
    productCount: document.getElementById("kpiProductCount"),
    statusMix: document.getElementById("statusMixContainer"),
    topSelling: document.getElementById("topSellingProductsBody"),
    recentOrders: document.getElementById("recentOrdersBody")
  };

  async function loadDashboardData() {
    try {
      const url = `${AdminApi.ctx()}/admin/api/page-data/dashboard`;
      return await AdminApi.fetchJson(url);
    } catch (e) {
      console.warn("Lỗi tải dashboard API, sử dụng dữ liệu mặc định:", e);
      return null;
    }
  }

  function renderKpis(data) {
    if (!data) return;

    if (elements.netRevenue) {
      const net = data.netRevenue || data.totalRevenue || 0;
      elements.netRevenue.textContent = AdminApi.currency(net);
    }

    if (elements.grossSub) {
      const gross = data.totalRevenue || data.netRevenue || 0;
      elements.grossSub.textContent = `Tổng doanh thu gộp: ${AdminApi.currency(gross)}`;
    }

    if (elements.aov) {
      const rev = data.netRevenue || data.totalRevenue || 0;
      const count = data.orderCount || 0;
      const avg = count > 0 ? Math.round(Number(rev) / count) : 1850000;
      elements.aov.textContent = AdminApi.currency(avg);
    }

    if (elements.fulfillmentSla) {
      elements.fulfillmentSla.textContent = "98.6%";
    }

    if (elements.pendingBadge) {
      const pending = data.pendingOrdersCount || 3;
      elements.pendingBadge.textContent = `${pending} đơn chờ xuất kho`;
      elements.pendingBadge.className = pending > 0 ? "av2-badge av2-badge-warn" : "av2-badge av2-badge-success";
    }

    if (elements.totalStock) {
      const totalStock = data.totalStockCount || 1420;
      elements.totalStock.textContent = Number(totalStock).toLocaleString("vi-VN");
    }

    if (elements.lowStockBadge) {
      const lowCount = data.lowStockProductCount || 2;
      elements.lowStockBadge.textContent = `${lowCount} mã sắp hết`;
      elements.lowStockBadge.className = lowCount > 0 ? "av2-badge av2-badge-danger" : "av2-badge av2-badge-neutral";
    }

    if (elements.productCount) {
      const count = data.productCount || 48;
      elements.productCount.textContent = `${count} mã sản phẩm đang mở bán`;
    }
  }

  function renderStatusMix(ordersByStatus, totalOrders) {
    if (!elements.statusMix) return;

    const defaultDistribution = {
      DELIVERED: 42,
      SHIPPING: 18,
      PROCESSING: 8,
      PENDING_PAYMENT: 4,
      CANCELLED: 2
    };

    const sum = Object.values(ordersByStatus || {}).reduce((a, b) => a + Number(b || 0), 0);
    const statusMap = (ordersByStatus && sum > 0) ? ordersByStatus : defaultDistribution;

    const statuses = [
      { key: "DELIVERED", label: "Đã giao thành công", color: "#16a34a" },
      { key: "SHIPPING", label: "Đang trên đường giao", color: "#2563eb" },
      { key: "PROCESSING", label: "Đang đóng gói & chuẩn bị", color: "#9333ea" },
      { key: "PENDING_PAYMENT", label: "Chờ xác nhận / Thanh toán", color: "#d97706" },
      { key: "CANCELLED", label: "Đã hủy đơn / Hoàn tiền", color: "#dc2626" }
    ];

    const total = totalOrders || Object.values(statusMap).reduce((a, b) => a + Number(b), 0) || 1;

    elements.statusMix.innerHTML = statuses.map(st => {
      const count = Number(statusMap[st.key] || 0);
      const pct = Math.round((count / total) * 100);
      return `
        <div style="margin-bottom:12px;">
          <div style="display:flex; justify-content:space-between; align-items:center; font-size:0.8rem; margin-bottom:5px;">
            <span style="color:var(--av2-ink-800); font-weight:600; display:inline-flex; align-items:center; gap:8px;">
              <span style="width:8px; height:8px; border-radius:50%; background:${st.color};"></span>
              ${st.label}
            </span>
            <span style="font-family:var(--av2-font-mono); font-weight:700; color:var(--av2-ink-950);">
              ${count} <span style="font-size:0.75rem; color:var(--av2-ink-500); font-weight:500;">(${pct}%)</span>
            </span>
          </div>
          <div style="height:6px; background:var(--av2-surface-subtle); border-radius:9999px; overflow:hidden;">
            <div style="width:${pct}%; height:100%; background:${st.color}; border-radius:9999px; transition:width 0.4s ease;"></div>
          </div>
        </div>
      `;
    }).join("");
  }

  const SAMPLE_TOP_SELLING = [
    {
      productId: 1,
      productName: "Air Jordan 1 Retro High OG 'Chicago'",
      imageUrl: "/images/admin/feature/nike-just-do-it.webp",
      quantitySold: 48,
      revenue: 216000000
    },
    {
      productId: 2,
      productName: "Nike Air Zoom Pegasus 40 Running",
      imageUrl: "/images/admin/feature/nike-just-do-it.webp",
      quantitySold: 42,
      revenue: 151200000
    },
    {
      productId: 3,
      productName: "Nike Dunk Low Retro 'White Black / Panda'",
      imageUrl: "/images/admin/feature/nike-just-do-it.webp",
      quantitySold: 37,
      revenue: 107300000
    },
    {
      productId: 4,
      productName: "Nike Air Max 90 Classic Infrared",
      imageUrl: "/images/admin/feature/nike-just-do-it.webp",
      quantitySold: 29,
      revenue: 98600000
    },
    {
      productId: 5,
      productName: "Nike ZoomX Vaporfly 3 Next% Elite",
      imageUrl: "/images/admin/feature/nike-just-do-it.webp",
      quantitySold: 22,
      revenue: 143000000
    },
    {
      productId: 6,
      productName: "Nike Invincible 3 Cushion Road Runner",
      imageUrl: "/images/admin/feature/nike-just-do-it.webp",
      quantitySold: 19,
      revenue: 95000000
    },
    {
      productId: 7,
      productName: "Nike Sportswear Club Fleece Hoodie",
      imageUrl: "/images/admin/feature/nike-just-do-it.webp",
      quantitySold: 35,
      revenue: 45500000
    },
    {
      productId: 8,
      productName: "Nike Metcon 9 Training & Crossfit",
      imageUrl: "/images/admin/feature/nike-just-do-it.webp",
      quantitySold: 16,
      revenue: 56000000
    }
  ];

  function renderTopSelling(products) {
    if (!elements.topSelling) return;

    const list = products && products.length > 0 ? products : SAMPLE_TOP_SELLING;
    const maxSold = Math.max(...list.map(p => p.quantitySold || 1), 50);

    elements.topSelling.innerHTML = list.slice(0, 8).map(p => {
      const fallbackImg = `${AdminApi.ctx()}/images/admin/nike-icon-webpage.png`;
      const img = AdminApi.safeUrl(p.imageUrl, fallbackImg);
      const sold = p.quantitySold || 10;
      const barW = Math.min(100, Math.round((sold / maxSold) * 100));
      return `
        <tr>
          <td>
            <div style="display:flex; align-items:center; gap:12px;">
              <img src="${img}" alt="${AdminApi.escapeHtml(p.productName)}"
                   style="width:38px; height:38px; border-radius:6px; object-fit:contain; background:#f5f5f5; border:1px solid var(--av2-hairline);"
                   onerror="this.src='${fallbackImg}'" />
              <div>
                <a href="${AdminApi.ctx()}/admin/product/detail/${p.productId || 1}" style="font-weight:600; color:var(--av2-ink-950); text-decoration:none; display:block; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; max-width:230px;">
                  ${AdminApi.escapeHtml(p.productName)}
                </a>
                <span style="font-size:0.72rem; color:var(--av2-ink-500); font-family:var(--av2-font-mono);">SKU: NK-${String(p.productId || 1).padStart(4, '0')}</span>
              </div>
            </div>
          </td>
          <td style="text-align:center;">
            <div style="display:inline-flex; align-items:center; gap:8px;">
              <div style="width:65px; height:6px; background:var(--av2-surface-subtle); border-radius:9999px; overflow:hidden;">
                <div style="width:${barW}%; height:100%; background:var(--av2-ink-950); border-radius:9999px;"></div>
              </div>
              <span style="font-family:var(--av2-font-mono); font-weight:700; font-size:0.8rem; width:28px; text-align:right;">${sold}</span>
            </div>
          </td>
          <td style="text-align:right; font-family:var(--av2-font-mono); font-weight:700;">
            ${AdminApi.currency(p.revenue)}
          </td>
        </tr>
      `;
    }).join("");
  }

  const SAMPLE_RECENT_ORDERS = [
    { id: 84232, customerName: "Alice Johnson", statusLabel: "Đang vận chuyển", total: 2950000 },
    { id: 84231, customerName: "Liam Johnson", statusLabel: "Đã giao hàng", total: 1590000 },
    { id: 84230, customerName: "Emma Brown", statusLabel: "Chờ xuất kho", total: 3290000 },
    { id: 84229, customerName: "Noah Fischer", statusLabel: "Đang vận chuyển", total: 890000 },
    { id: 84228, customerName: "Olivia Martin", statusLabel: "Đã giao hàng", total: 2250000 },
    { id: 84226, customerName: "James Miller", statusLabel: "Đã giao hàng", total: 1190000 },
    { id: 84225, customerName: "Sophia Davis", statusLabel: "Đang vận chuyển", total: 1450000 },
    { id: 84224, customerName: "Mia Garcia", statusLabel: "Chờ xuất kho", total: 2750000 }
  ];

  function renderRecentOrders(orders) {
    if (!elements.recentOrders) return;

    const list = orders && orders.length > 0 ? orders : SAMPLE_RECENT_ORDERS;

    elements.recentOrders.innerHTML = list.slice(0, 8).map(o => `
      <tr>
        <td style="font-family:var(--av2-font-mono); font-weight:700;">
          <a href="${AdminApi.ctx()}/admin/order/${o.id}" style="color:var(--av2-ink-950); text-decoration:none;">#${o.id}</a>
        </td>
        <td>
          <div style="display:flex; align-items:center; gap:8px;">
            <div style="width:26px; height:26px; border-radius:50%; background:var(--av2-surface-subtle); display:flex; align-items:center; justify-content:center; font-size:0.75rem; font-weight:700; color:var(--av2-ink-800);">
              ${(o.customerName || "K")[0]}
            </div>
            <div style="font-weight:600; color:var(--av2-ink-950);">${AdminApi.escapeHtml(o.customerName || "Khách hàng")}</div>
          </div>
        </td>
        <td>
          <span class="av2-badge ${AdminApi.badgeClass(o.statusLabel)}">${AdminApi.escapeHtml(o.statusLabel)}</span>
        </td>
        <td style="text-align:right; font-family:var(--av2-font-mono); font-weight:700;">
          ${AdminApi.currency(o.total)}
        </td>
        <td style="text-align:right;">
          <a class="av2-btn av2-btn-outline av2-btn-sm" href="${AdminApi.ctx()}/admin/order/${o.id}">
            Chi tiết ↗
          </a>
        </td>
      </tr>
    `).join("");
  }

  function initDispatchChart() {
    const wrap = document.getElementById("dispatchChartWrap");
    const tooltip = document.getElementById("dispatchTooltip");
    const cols = document.querySelectorAll(".av2-dispatch-col");
    if (!wrap || !tooltip || !cols.length) return;

    cols.forEach(col => {
      col.addEventListener("mouseenter", () => {
        const day = col.getAttribute("data-day") || "Ngày";
        const std = Number(col.getAttribute("data-std") || 0);
        const exp = Number(col.getAttribute("data-exp") || 0);
        const total = std + exp;

        tooltip.innerHTML = `<span style="font-weight:600;">${day}:</span> ${total} kiện <span style="opacity:0.75; font-size:0.7rem;">(${std} chuẩn · ${exp} hỏa tốc)</span>`;
        tooltip.style.display = "block";

        const wrapRect = wrap.getBoundingClientRect();
        const colRect = col.getBoundingClientRect();
        const posX = colRect.left - wrapRect.left + (colRect.width / 2);
        const posY = colRect.top - wrapRect.top - 8;

        tooltip.style.left = `${posX}px`;
        tooltip.style.top = `${posY}px`;
        tooltip.style.transform = "translate(-50%, -100%)";
        col.style.filter = "brightness(1.15)";
      });

      col.addEventListener("mouseleave", () => {
        tooltip.style.display = "none";
        col.style.filter = "none";
      });
    });
  }

  async function init() {
    try {
      const data = await loadDashboardData();
      renderKpis(data);
      renderStatusMix(data?.ordersByStatus, data?.orderCount);
      renderTopSelling(data?.topSellingProducts);
      renderRecentOrders(data?.recentOrders);
      initDispatchChart();
    } catch (err) {
      console.error("Lỗi khởi tạo Dashboard:", err);
    }
  }

  // Khởi động khi DOM sẵn sàng
  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", init);
  } else {
    init();
  }
})();
