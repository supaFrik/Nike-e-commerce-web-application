/**
 * NIKE DIRECT ADMIN V2 — LIVE OPERATIONAL DASHBOARD (dashboard.js)
 * 100% Real DB Metrics, Zero Hardcoded Demo Numbers, Single Accent Chart
 */
(function () {
  "use strict";

  const PAGE_SIZE = 5;
  const RANGE_META = {
    "7D": { key: "7D", label: "7 ngày gần nhất" },
    "30D": { key: "30D", label: "30 ngày gần nhất" },
    "12M": { key: "12M", label: "12 tháng gần nhất" }
  };
  const RANGE_ORDER = ["30D", "12M", "7D"];

  const el = {
    dateRangeBtn: document.getElementById("dateRangePickerBtn"),
    dateRangeLabel: document.getElementById("dateRangeLabel"),
    exportReportBtn: document.getElementById("exportDashboardReportBtn"),
    exportLocationBtn: document.getElementById("exportLocationSalesBtn"),

    netRevenue: document.getElementById("kpiNetRevenue"),
    grossSub: document.getElementById("kpiGrossSub"),
    aov: document.getElementById("kpiAov"),
    aovSub: document.getElementById("kpiAovSub"),
    activeOrders: document.getElementById("kpiActiveOrders"),
    pendingBadge: document.getElementById("kpiPendingBadge"),
    totalStock: document.getElementById("kpiTotalStock"),
    lowStockBadge: document.getElementById("kpiLowStockBadge"),

    tab7D: document.getElementById("chartTab7D"),
    tab30D: document.getElementById("chartTab30D"),
    tab12M: document.getElementById("chartTab12M"),
    revenueSeriesTotal: document.getElementById("revenueSeriesTotal"),
    revenueSeriesMeta: document.getElementById("revenueSeriesMeta"),
    revenueChartSkeleton: document.getElementById("revenueChartSkeleton"),
    splineCanvas: document.getElementById("revenueSplineCanvas"),
    splineSvg: document.getElementById("revenueChartSvg"),
    revAreaFill: document.getElementById("revAreaFill"),
    revSplineLine: document.getElementById("revSplineLine"),
    revHoverRule: document.getElementById("revHoverRule"),
    revHoverDot: document.getElementById("revHoverDot"),
    revTooltip: document.getElementById("revenueChartTooltip"),
    revYTick1: document.getElementById("revYTick1"),
    revYTick2: document.getElementById("revYTick2"),
    revYTick3: document.getElementById("revYTick3"),
    revYTick4: document.getElementById("revYTick4"),
    revXAxis: document.getElementById("revenueXAxis"),

    shareBar: document.getElementById("orderMixShareBar"),
    donutTotalOrders: document.getElementById("donutTotalOrders"),
    donutCenterCaption: document.getElementById("donutCenterCaption"),
    orderMixLegend: document.getElementById("orderMixLegend"),

    locationList: document.getElementById("salesByLocationList"),

    orderSearch: document.getElementById("dashOrderSearch"),
    orderStatusFilter: document.getElementById("dashOrderStatusFilter"),
    recentOrdersBody: document.getElementById("recentOrdersBody"),
    ordersPageInfo: document.getElementById("dashOrdersPageInfo"),
    ordersPrevBtn: document.getElementById("dashOrdersPrevBtn"),
    ordersNextBtn: document.getElementById("dashOrdersNextBtn"),

    productSearch: document.getElementById("dashProductSearch"),
    topSellingBody: document.getElementById("topSellingProductsBody"),
    productsPageInfo: document.getElementById("dashProductsPageInfo"),
    productsPrevBtn: document.getElementById("dashProductsPrevBtn"),
    productsNextBtn: document.getElementById("dashProductsNextBtn")
  };

  const state = {
    raw: null,
    activeRange: "30D",
    allOrders: [],
    filteredOrders: [],
    ordersPage: 1,
    allProducts: [],
    filteredProducts: [],
    productsPage: 1,
    locations: []
  };

  function ctx() {
    return (window.AdminApi && typeof AdminApi.ctx === "function") ? AdminApi.ctx() : "";
  }

  function escapeHtml(val) {
    if (window.AdminApi && typeof AdminApi.escapeHtml === "function") {
      return AdminApi.escapeHtml(String(val ?? ""));
    }
    return String(val ?? "")
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;")
      .replace(/"/g, "&quot;");
  }

  function formatVnd(amount) {
    if (window.AdminApi && typeof AdminApi.currency === "function") {
      return AdminApi.currency(amount);
    }
    return Math.round(Number(amount) || 0).toLocaleString("vi-VN") + "₫";
  }

  function formatAxisTick(num) {
    const n = Number(num) || 0;
    if (n === 0) return "0";
    if (n >= 1000000000) return (n / 1000000000).toFixed(1).replace(/\.0$/, "") + "B";
    if (n >= 1000000) return (n / 1000000).toFixed(1).replace(/\.0$/, "") + "M";
    if (n >= 1000) return Math.round(n / 1000) + "k";
    return String(Math.round(n));
  }

  async function loadDashboardData() {
    try {
      return await AdminApi.fetchJson(`${ctx()}/admin/api/page-data/dashboard`);
    } catch (err) {
      console.error("Không thể tải dữ liệu tổng quan:", err);
      if (window.AdminToast && typeof AdminToast.error === "function") {
        AdminToast.error("Không thể tải dữ liệu tổng quan từ máy chủ.");
      }
      return null;
    }
  }

  function renderKpis(data) {
    if (!data) return;

    const net = Number(data.netRevenue ?? data.totalRevenue ?? 0);
    const gross = Number(data.totalRevenue ?? data.netRevenue ?? 0);
    const count = Number(data.orderCount ?? 0);
    const pending = Number(data.pendingOrdersCount ?? 0);
    const totalStock = Number(data.totalStockCount ?? 0);
    const lowCount = Number(data.lowStockProductCount ?? 0);
    const productCount = Number(data.productCount ?? 0);

    if (el.netRevenue) el.netRevenue.textContent = formatVnd(net);
    if (el.grossSub) el.grossSub.textContent = `Tổng gộp ${formatVnd(gross)}`;

    if (el.aov) {
      const avg = count > 0 ? Math.round((net || gross) / count) : 0;
      el.aov.textContent = formatVnd(avg);
    }
    if (el.aovSub) {
      el.aovSub.textContent = count > 0 ? `Trung bình trên ${count.toLocaleString("vi-VN")} đơn` : "Chưa có đơn hàng";
    }

    if (el.activeOrders) el.activeOrders.textContent = count.toLocaleString("vi-VN");
    if (el.pendingBadge) {
      el.pendingBadge.textContent = pending > 0 ? `${pending.toLocaleString("vi-VN")} đơn cần xử lý` : "Không có đơn chờ";
      el.pendingBadge.style.color = pending > 0 ? "var(--av2-accent)" : "var(--av2-ink-500)";
    }

    if (el.totalStock) el.totalStock.textContent = totalStock.toLocaleString("vi-VN");
    if (el.lowStockBadge) {
      el.lowStockBadge.textContent = lowCount > 0
        ? `${lowCount.toLocaleString("vi-VN")} mẫu sắp hết · ${productCount.toLocaleString("vi-VN")} mẫu`
        : `${productCount.toLocaleString("vi-VN")} mẫu đang có sẵn`;
      el.lowStockBadge.style.color = lowCount > 0 ? "var(--av2-status-warn)" : "var(--av2-ink-500)";
    }
    if (window.AdminApi && typeof AdminApi.reveal === "function") {
      AdminApi.reveal(document.getElementById("dashboardKpiGrid"));
    }
  }

  function buildSmoothSpline(points, topLimit, bottomLimit) {
    if (!points || points.length === 0) return "";
    if (points.length === 1) return `M ${points[0].x},${points[0].y}`;

    let d = `M ${points[0].x.toFixed(1)},${points[0].y.toFixed(1)}`;
    for (let i = 0; i < points.length - 1; i++) {
      const p0 = points[i === 0 ? 0 : i - 1];
      const p1 = points[i];
      const p2 = points[i + 1];
      const p3 = points[i + 2 < points.length ? i + 2 : i + 1];

      const cp1x = p1.x + (p2.x - p0.x) / 6;
      const cp1y = Math.max(topLimit, Math.min(bottomLimit, p1.y + (p2.y - p0.y) / 6));
      const cp2x = p2.x - (p3.x - p1.x) / 6;
      const cp2y = Math.max(topLimit, Math.min(bottomLimit, p2.y - (p3.y - p1.y) / 6));

      d += ` C ${cp1x.toFixed(1)},${cp1y.toFixed(1)} ${cp2x.toFixed(1)},${cp2y.toFixed(1)} ${p2.x.toFixed(1)},${p2.y.toFixed(1)}`;
    }
    return d;
  }

  function resolveSeries(rangeKey) {
    const map = state.raw && state.raw.revenueSeries ? state.raw.revenueSeries : null;
    if (map && map[rangeKey] && Array.isArray(map[rangeKey].labels)) {
      return {
        labels: map[rangeKey].labels,
        revenues: (map[rangeKey].revenues || []).map((v) => Number(v) || 0),
        orderCount: Number(map[rangeKey].orderCount) || 0,
        totalRevenue: Number(map[rangeKey].totalRevenue) || 0
      };
    }
    const labels = (state.raw && Array.isArray(state.raw.chartLabels)) ? state.raw.chartLabels : [];
    const revenues = (state.raw && Array.isArray(state.raw.chartRevenues))
      ? state.raw.chartRevenues.map((v) => Number(v) || 0)
      : [];
    const total = revenues.reduce((a, b) => a + b, 0);
    return { labels, revenues, orderCount: Number(state.raw?.orderCount) || 0, totalRevenue: total };
  }

  function renderRevenueChart(rangeKey) {
    if (!el.splineSvg || !el.revSplineLine) return;
    if (el.revenueChartSkeleton) {
      el.revenueChartSkeleton.hidden = true;
      el.revenueChartSkeleton.style.display = "none";
    }

    const series = resolveSeries(rangeKey);
    const labels = series.labels;
    const values = series.revenues;
    const rangeMeta = RANGE_META[rangeKey] || RANGE_META["30D"];

    if (el.revenueSeriesTotal) {
      el.revenueSeriesTotal.textContent = formatVnd(series.totalRevenue);
    }
    if (el.revenueSeriesMeta) {
      el.revenueSeriesMeta.textContent = `${series.orderCount.toLocaleString("vi-VN")} đơn hợp lệ · ${rangeMeta.label}`;
    }

    if (!labels.length) {
      el.revSplineLine.setAttribute("d", "");
      if (el.revAreaFill) el.revAreaFill.setAttribute("d", "");
      if (el.revXAxis) el.revXAxis.innerHTML = "";
      return;
    }

    const maxDataVal = Math.max(...values, 0);
    const niceMax = maxDataVal > 0 ? Math.ceil((maxDataVal * 1.15) / 1000000) * 1000000 : 1000000;

    if (el.revYTick4) el.revYTick4.textContent = formatAxisTick(niceMax);
    if (el.revYTick3) el.revYTick3.textContent = formatAxisTick(niceMax * 0.66);
    if (el.revYTick2) el.revYTick2.textContent = formatAxisTick(niceMax * 0.33);
    if (el.revYTick1) el.revYTick1.textContent = "0";

    const viewW = 640;
    const topY = 16;
    const bottomY = 232;
    const plotH = bottomY - topY;
    const count = labels.length;

    const points = values.map((val, i) => {
      const x = count > 1 ? (i / (count - 1)) * viewW : viewW / 2;
      const y = bottomY - (Math.min(1, Math.max(0, val / niceMax)) * plotH);
      return { x, y, val, label: labels[i] };
    });

    const lineD = buildSmoothSpline(points, topY, bottomY);
    el.revSplineLine.setAttribute("d", lineD);
    if (el.revAreaFill) {
      el.revAreaFill.setAttribute("d", `${lineD} L ${viewW},${bottomY} L 0,${bottomY} Z`);
    }

    if (el.revXAxis) {
      const maxTicks = count > 10 ? 7 : count;
      const picked = [];
      if (count <= maxTicks) {
        for (let i = 0; i < count; i++) picked.push(i);
      } else {
        for (let t = 0; t < maxTicks; t++) {
          picked.push(Math.round((t / (maxTicks - 1)) * (count - 1)));
        }
      }
      el.revXAxis.innerHTML = picked.map((idx) => `<span>${escapeHtml(labels[idx])}</span>`).join("");
    }

    bindSplineHover(points, viewW, 240);
    if (window.AdminApi && typeof AdminApi.reveal === "function") {
      AdminApi.reveal(el.splineCanvas);
    }
  }

  function bindSplineHover(points, viewW, viewH) {
    if (!el.splineCanvas || !el.revTooltip || !el.revHoverRule) return;

    const handlePointer = (clientX) => {
      const rect = el.splineCanvas.getBoundingClientRect();
      if (rect.width <= 0 || !points.length) return;

      const relX = Math.max(0, Math.min(rect.width, clientX - rect.left));
      const svgX = (relX / rect.width) * viewW;

      let bestIdx = 0;
      let minDist = Infinity;
      points.forEach((pt, idx) => {
        const d = Math.abs(pt.x - svgX);
        if (d < minDist) {
          minDist = d;
          bestIdx = idx;
        }
      });

      const pt = points[bestIdx];
      if (!pt) return;

      el.revHoverRule.setAttribute("x1", pt.x.toFixed(1));
      el.revHoverRule.setAttribute("x2", pt.x.toFixed(1));
      el.revHoverRule.style.display = "block";

      if (el.revHoverDot) {
        el.revHoverDot.style.left = `${(pt.x / viewW) * 100}%`;
        el.revHoverDot.style.top = `${(pt.y / viewH) * 100}%`;
        el.revHoverDot.style.display = "block";
      }

      el.revTooltip.innerHTML = `
        <div style="color:var(--av2-ink-500); margin-bottom:2px; font-family:var(--av2-font-mono);">${escapeHtml(pt.label)}</div>
        <div style="font-weight:600; color:var(--av2-ink-950); font-family:var(--av2-font-mono);">${formatVnd(pt.val)}</div>
      `;
      el.revTooltip.style.display = "block";

      const tipW = el.revTooltip.offsetWidth || 140;
      const tipH = el.revTooltip.offsetHeight || 52;
      const pxX = (pt.x / viewW) * rect.width;
      const pxY = (pt.y / viewH) * rect.height;

      let tipLeft = pxX - tipW / 2;
      tipLeft = Math.max(4, Math.min(tipLeft, rect.width - tipW - 4));
      let tipTop = pxY - tipH - 12;
      if (tipTop < 4) tipTop = Math.min(rect.height - tipH - 4, pxY + 12);

      el.revTooltip.style.left = `${tipLeft}px`;
      el.revTooltip.style.top = `${tipTop}px`;
    };

    const hideAll = () => {
      el.revHoverRule.style.display = "none";
      if (el.revHoverDot) el.revHoverDot.style.display = "none";
      el.revTooltip.style.display = "none";
    };

    el.splineCanvas.onmousemove = (e) => handlePointer(e.clientX);
    el.splineCanvas.onmouseleave = hideAll;
  }

  function renderOrderMix(ordersByStatus) {
    if (!el.shareBar || !el.orderMixLegend) return;

    const raw = ordersByStatus || {};
    const segments = [
      { key: "PROCESSING", label: "Đang xử lý", color: "var(--av2-accent)", count: Number(raw.PROCESSING || raw.CONFIRMED || 0) },
      { key: "DELIVERED", label: "Đã giao", color: "var(--av2-status-success)", count: Number(raw.DELIVERED || raw.COMPLETED || 0) },
      { key: "SHIPPING", label: "Đang giao", color: "var(--av2-chart-secondary)", count: Number(raw.SHIPPING || raw.SHIPPED || raw.DELIVERING || 0) },
      { key: "PENDING_PAYMENT", label: "Chờ thanh toán", color: "var(--av2-status-warn)", count: Number(raw.PENDING_PAYMENT || raw.PENDING || 0) },
      { key: "CANCELLED", label: "Đã hủy", color: "var(--av2-status-danger)", count: Number(raw.CANCELLED || raw.CANCELED || 0) }
    ];

    const total = segments.reduce((sum, s) => sum + s.count, 0);
    if (el.donutTotalOrders) el.donutTotalOrders.textContent = total.toLocaleString("vi-VN");
    if (el.donutCenterCaption) el.donutCenterCaption.textContent = "đơn hàng";

    if (total === 0) {
      el.shareBar.innerHTML = "";
      el.orderMixLegend.innerHTML = `<div style="font-size:0.8125rem; color:var(--av2-ink-500); padding:12px 0;">Chưa có đơn hàng nào</div>`;
      return;
    }

    el.shareBar.innerHTML = segments
      .filter((s) => s.count > 0)
      .map((seg) => {
        const pct = ((seg.count / total) * 100).toFixed(2);
        return `<div class="av2-share-seg" data-status-key="${seg.key}" style="width:${pct}%; background:${seg.color};" title="${escapeHtml(seg.label)}: ${seg.count}"></div>`;
      })
      .join("");

    el.orderMixLegend.innerHTML = segments.map((seg) => {
      const pct = Math.round((seg.count / total) * 100);
      return `
        <div class="av2-donut-legend-row" data-status-key="${seg.key}" tabindex="0" role="button">
          <span style="display:inline-flex; align-items:center; gap:8px; color:var(--av2-ink-800); font-weight:400;">
            <span style="width:8px; height:8px; border-radius:2px; background:${seg.color}; flex-shrink:0;"></span>
            <span>${escapeHtml(seg.label)}</span>
          </span>
          <span style="color:var(--av2-ink-950); font-weight:500; font-family:var(--av2-font-mono); font-size:0.75rem;">
            ${seg.count.toLocaleString("vi-VN")} <span style="color:var(--av2-ink-500); font-weight:400;">(${pct}%)</span>
          </span>
        </div>
      `;
    }).join("");

    const segByKey = Object.fromEntries(segments.map((s) => [s.key, s]));
    const applyHighlight = (activeKey) => {
      el.shareBar.querySelectorAll(".av2-share-seg").forEach((bar) => {
        bar.classList.toggle("is-dimmed", Boolean(activeKey) && bar.getAttribute("data-status-key") !== activeKey);
      });
      el.orderMixLegend.querySelectorAll(".av2-donut-legend-row").forEach((row) => {
        row.classList.toggle("is-active", Boolean(activeKey) && row.getAttribute("data-status-key") === activeKey);
      });
      if (activeKey && segByKey[activeKey]) {
        if (el.donutTotalOrders) el.donutTotalOrders.textContent = segByKey[activeKey].count.toLocaleString("vi-VN");
        if (el.donutCenterCaption) el.donutCenterCaption.textContent = segByKey[activeKey].label.toLowerCase();
      } else {
        if (el.donutTotalOrders) el.donutTotalOrders.textContent = total.toLocaleString("vi-VN");
        if (el.donutCenterCaption) el.donutCenterCaption.textContent = "đơn hàng";
      }
    };

    [...el.shareBar.querySelectorAll(".av2-share-seg"), ...el.orderMixLegend.querySelectorAll(".av2-donut-legend-row")].forEach((node) => {
      const key = node.getAttribute("data-status-key");
      node.addEventListener("mouseenter", () => applyHighlight(key));
      node.addEventListener("focus", () => applyHighlight(key));
      node.addEventListener("mouseleave", () => applyHighlight(null));
      node.addEventListener("blur", () => applyHighlight(null));
    });
  }

  function renderSalesByLocation(locations) {
    if (!el.locationList) return;
    state.locations = Array.isArray(locations) ? locations : [];

    if (!state.locations.length) {
      el.locationList.innerHTML = `<div style="font-size:0.8125rem; color:var(--av2-ink-500); padding:12px 0;">Chưa có dữ liệu khu vực giao hàng</div>`;
      return;
    }

    const maxRev = Math.max(...state.locations.map((l) => Number(l.revenue) || 0), 1);
    el.locationList.innerHTML = state.locations.map((loc, idx) => {
      const rev = Number(loc.revenue) || 0;
      const fillPct = Math.max(4, Math.round((rev / maxRev) * 100));
      const barColor = idx === 0 ? "var(--av2-accent)" : "var(--av2-chart-secondary)";
      return `
        <div class="av2-loc-bar-row">
          <div class="av2-loc-row-head">
            <span class="av2-loc-name">${escapeHtml(loc.location)}</span>
            <span class="av2-loc-metrics">
              <span style="color:var(--av2-ink-950); font-weight:500;">${formatVnd(rev)}</span>
              <span>${Number(loc.orderCount || 0).toLocaleString("vi-VN")} đơn</span>
            </span>
          </div>
          <div class="av2-loc-track">
            <div class="av2-loc-bar-fill" style="width:${fillPct}%; background:${barColor};"></div>
          </div>
        </div>
      `;
    }).join("");
  }

  function normalizeOrderStatusKey(order) {
    if (order.statusKey) return order.statusKey;
    const raw = String(order.status || order.statusLabel || "").toUpperCase();
    if (raw.includes("DELIVERED") || raw.includes("COMPLETED") || raw.includes("ĐÃ GIAO")) return "DELIVERED";
    if (raw.includes("SHIPPING") || raw.includes("ĐANG GIAO")) return "SHIPPING";
    if (raw.includes("CANCEL") || raw.includes("HỦY")) return "CANCELLED";
    if (raw.includes("PENDING") || raw.includes("CHỜ")) return "PENDING_PAYMENT";
    return "PROCESSING";
  }

  function applyOrdersFilter() {
    const q = (el.orderSearch?.value || "").trim().toLowerCase();
    const statusFilter = el.orderStatusFilter?.value || "ALL";

    state.filteredOrders = state.allOrders.filter((o) => {
      const stKey = normalizeOrderStatusKey(o);
      if (statusFilter !== "ALL" && stKey !== statusFilter) return false;
      if (!q) return true;
      return `#${o.id}`.toLowerCase().includes(q)
        || String(o.customerName || "").toLowerCase().includes(q)
        || String(o.statusLabel || "").toLowerCase().includes(q);
    });

    state.ordersPage = 1;
    renderRecentOrdersPage();
  }

  function renderRecentOrdersPage() {
    if (!el.recentOrdersBody) return;

    const total = state.filteredOrders.length;
    const totalPages = Math.max(1, Math.ceil(total / PAGE_SIZE));
    if (state.ordersPage > totalPages) state.ordersPage = totalPages;

    const startIdx = (state.ordersPage - 1) * PAGE_SIZE;
    const pageItems = state.filteredOrders.slice(startIdx, startIdx + PAGE_SIZE);

    if (!pageItems.length) {
      el.recentOrdersBody.innerHTML = `
        <tr>
          <td colspan="6" style="text-align:center; padding:24px 12px; color:var(--av2-ink-500);">
            Chưa có đơn hàng phù hợp
          </td>
        </tr>
      `;
    } else {
      el.recentOrdersBody.innerHTML = pageItems.map((o) => {
        const name = o.customerName || "Khách hàng";
        const initial = name.trim().charAt(0).toUpperCase() || "K";
        const statusText = o.statusLabel || "Đang xử lý";
        const badgeCls = (window.AdminApi && typeof AdminApi.badgeClass === "function")
          ? AdminApi.badgeClass(statusText)
          : "av2-badge-neutral";
        const createdAt = o.createdAtLabel || o.createdDate || "—";
        const orderHref = `${ctx()}/admin/order/${encodeURIComponent(o.id)}`;

        return `
          <tr>
            <td style="font-family:var(--av2-font-mono); font-weight:500;">
              <a href="${orderHref}" style="color:var(--av2-ink-950); text-decoration:none;">#${escapeHtml(o.id)}</a>
            </td>
            <td style="font-family:var(--av2-font-mono); font-size:0.75rem; color:var(--av2-ink-500); white-space:nowrap;">
              ${escapeHtml(createdAt)}
            </td>
            <td>
              <div style="display:flex; align-items:center; gap:8px; min-width:0;">
                <span class="av2-avatar-sm" aria-hidden="true">${escapeHtml(initial)}</span>
                <span style="font-weight:500; color:var(--av2-ink-950); overflow:hidden; text-overflow:ellipsis; white-space:nowrap;">
                  ${escapeHtml(name)}
                </span>
              </div>
            </td>
            <td>
              <span class="av2-badge ${badgeCls}">${escapeHtml(statusText)}</span>
            </td>
            <td style="text-align:right; font-family:var(--av2-font-mono); font-weight:500; color:var(--av2-ink-950); white-space:nowrap;">
              ${formatVnd(o.total)}
            </td>
            <td style="text-align:right;">
              <a class="av2-btn av2-btn-ghost av2-btn-sm" href="${orderHref}">Chi tiết</a>
            </td>
          </tr>
        `;
      }).join("");
    }

    if (el.ordersPageInfo) {
      if (total === 0) {
        el.ordersPageInfo.textContent = "0 đơn hàng";
      } else {
        const endNum = Math.min(startIdx + PAGE_SIZE, total);
        el.ordersPageInfo.textContent = `${startIdx + 1}–${endNum} / ${total.toLocaleString("vi-VN")} đơn hàng`;
      }
    }

    if (el.ordersPrevBtn) el.ordersPrevBtn.disabled = state.ordersPage <= 1;
    if (el.ordersNextBtn) el.ordersNextBtn.disabled = state.ordersPage >= totalPages;
    if (window.AdminApi && typeof AdminApi.reveal === "function") {
      AdminApi.reveal(el.recentOrdersBody);
    }
  }

  function applyProductsFilter() {
    const q = (el.productSearch?.value || "").trim().toLowerCase();

    state.filteredProducts = state.allProducts.filter((p) => {
      if (!q) return true;
      const nameStr = String(p.productName || "").toLowerCase();
      const skuStr = `nk-${String(p.productId || 1).padStart(4, "0")}`;
      return nameStr.includes(q) || skuStr.includes(q);
    });

    state.productsPage = 1;
    renderTopSellingPage();
  }

  function renderTopSellingPage() {
    if (!el.topSellingBody) return;

    const total = state.filteredProducts.length;
    const totalPages = Math.max(1, Math.ceil(total / PAGE_SIZE));
    if (state.productsPage > totalPages) state.productsPage = totalPages;

    const startIdx = (state.productsPage - 1) * PAGE_SIZE;
    const pageItems = state.filteredProducts.slice(startIdx, startIdx + PAGE_SIZE);
    const maxSold = Math.max(...state.allProducts.map((p) => Number(p.quantitySold) || 0), 1);
    const fallbackImg = `${ctx()}/images/admin/nike-icon-webpage.png`;

    if (!pageItems.length) {
      el.topSellingBody.innerHTML = `
        <tr>
          <td colspan="3" style="text-align:center; padding:24px 12px; color:var(--av2-ink-500);">
            Chưa có dữ liệu sản phẩm bán ra
          </td>
        </tr>
      `;
    } else {
      el.topSellingBody.innerHTML = pageItems.map((p) => {
        const pid = p.productId || 1;
        const cleanImg = (window.AdminApi && typeof AdminApi.safeUrl === "function")
          ? (AdminApi.safeUrl(p.imageUrl) || fallbackImg)
          : fallbackImg;
        const sold = Number(p.quantitySold) || 0;
        const revenue = Number(p.revenue) || 0;
        const barW = Math.min(100, Math.max(6, Math.round((sold / maxSold) * 100)));
        const sku = `NK-${String(pid).padStart(4, "0")}`;
        const editHref = `${ctx()}/admin/product/edit/${encodeURIComponent(pid)}`;

        return `
          <tr>
            <td>
              <div style="display:flex; align-items:center; gap:12px; min-width:0;">
                <img src="${cleanImg}" alt="${escapeHtml(p.productName)}"
                     class="av2-thumb-sq"
                     onerror="this.onerror=null;this.src='${fallbackImg}';" />
                <div style="min-width:0;">
                  <a href="${editHref}" style="font-weight:500; color:var(--av2-ink-950); text-decoration:none; display:block; overflow:hidden; text-overflow:ellipsis; white-space:nowrap;">
                    ${escapeHtml(p.productName)}
                  </a>
                  <span style="font-size:0.75rem; color:var(--av2-ink-500); font-family:var(--av2-font-mono);">${sku}</span>
                </div>
              </div>
            </td>
            <td style="white-space:nowrap;">
              <div style="display:inline-flex; align-items:center; gap:8px;">
                <div class="av2-sold-track">
                  <div class="av2-sold-fill" style="width:${barW}%;"></div>
                </div>
                <span style="font-family:var(--av2-font-mono); font-weight:500; font-size:0.75rem; color:var(--av2-ink-900); min-width:24px; text-align:right;">${sold.toLocaleString("vi-VN")}</span>
              </div>
            </td>
            <td style="text-align:right; font-family:var(--av2-font-mono); font-weight:500; color:var(--av2-ink-950); white-space:nowrap;">
              ${formatVnd(revenue)}
            </td>
          </tr>
        `;
      }).join("");
    }

    if (el.productsPageInfo) {
      if (total === 0) {
        el.productsPageInfo.textContent = "0 sản phẩm";
      } else {
        const endNum = Math.min(startIdx + PAGE_SIZE, total);
        el.productsPageInfo.textContent = `${startIdx + 1}–${endNum} / ${total.toLocaleString("vi-VN")} sản phẩm`;
      }
    }

    if (el.productsPrevBtn) el.productsPrevBtn.disabled = state.productsPage <= 1;
    if (el.productsNextBtn) el.productsNextBtn.disabled = state.productsPage >= totalPages;
    if (window.AdminApi && typeof AdminApi.reveal === "function") {
      AdminApi.reveal(el.topSellingBody);
    }
  }

  function setActiveRange(rangeKey, notifyToast) {
    const meta = RANGE_META[rangeKey] || RANGE_META["30D"];
    state.activeRange = meta.key;

    if (el.dateRangeLabel) el.dateRangeLabel.textContent = meta.label;

    const tabMap = { "7D": el.tab7D, "30D": el.tab30D, "12M": el.tab12M };
    Object.entries(tabMap).forEach(([key, btn]) => {
      if (!btn) return;
      const active = key === meta.key;
      btn.classList.toggle("is-active", active);
      btn.setAttribute("aria-selected", active ? "true" : "false");
    });

    renderRevenueChart(meta.key);

    if (notifyToast && window.AdminToast && typeof AdminToast.info === "function") {
      AdminToast.info(`Đã chuyển chu kỳ: ${meta.label}`);
    }
  }

  function csvCell(val) {
    return `"${String(val ?? "").replace(/"/g, '""')}"`;
  }

  function downloadCsvFile(filename, rows) {
    const csvContent = "\uFEFF" + rows.map((r) => r.map(csvCell).join(",")).join("\r\n");
    const blob = new Blob([csvContent], { type: "text/csv;charset=utf-8;" });
    const url = URL.createObjectURL(blob);
    const link = document.createElement("a");
    link.href = url;
    link.download = filename;
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);
    setTimeout(() => URL.revokeObjectURL(url), 1000);
  }

  function exportFullDashboardCsv() {
    const meta = RANGE_META[state.activeRange] || RANGE_META["30D"];
    const rows = [
      ["NIKE DIRECT VIETNAM - BÁO CÁO TỔNG QUAN VẬN HÀNH"],
      ["Chu kỳ", meta.label],
      [],
      ["CHỈ SỐ", "GIÁ TRỊ"],
      ["Doanh thu thuần", el.netRevenue?.textContent || "0₫"],
      ["Giá trị đơn trung bình", el.aov?.textContent || "0₫"],
      ["Tổng đơn hàng", el.activeOrders?.textContent || "0"],
      ["Tổng tồn kho", el.totalStock?.textContent || "0"],
      [],
      ["KHU VỰC", "SỐ ĐƠN", "DOANH THU (VND)"],
      ...state.locations.map((l) => [l.location, l.orderCount, l.revenue]),
      [],
      ["ĐƠN HÀNG GẦN ĐÂY", "KHÁCH HÀNG", "TRẠNG THÁI", "TỔNG TIỀN (VND)"],
      ...state.filteredOrders.map((o) => [`#${o.id}`, o.customerName || "", o.statusLabel || "", o.total || 0])
    ];

    downloadCsvFile(`nike-direct-dashboard-${state.activeRange.toLowerCase()}.csv`, rows);
    if (window.AdminToast && typeof AdminToast.success === "function") {
      AdminToast.success("Đã xuất tệp CSV báo cáo tổng quan.");
    }
  }

  function exportLocationCsv() {
    const rows = [
      ["KHU VỰC", "SỐ ĐƠN", "DOANH THU (VND)"],
      ...state.locations.map((l) => [l.location, l.orderCount, l.revenue])
    ];
    downloadCsvFile("nike-direct-doanh-thu-khu-vuc.csv", rows);
    if (window.AdminToast && typeof AdminToast.success === "function") {
      AdminToast.success("Đã xuất báo cáo doanh thu theo khu vực.");
    }
  }

  function bindEvents() {
    el.dateRangeBtn?.addEventListener("click", () => {
      const idx = RANGE_ORDER.indexOf(state.activeRange);
      setActiveRange(RANGE_ORDER[(idx + 1) % RANGE_ORDER.length], true);
    });

    const exportDropdownBtn = document.getElementById("exportDashboardDropdownBtn");
    const exportMenu = document.getElementById("exportDashboardMenu");
    const exportXlsxBtn = document.getElementById("exportDashboardXlsxBtn");

    function closeExportMenu() {
      if (exportMenu) exportMenu.hidden = true;
      if (exportDropdownBtn) exportDropdownBtn.setAttribute("aria-expanded", "false");
    }

    if (exportDropdownBtn && exportMenu) {
      exportDropdownBtn.addEventListener("click", (e) => {
        e.stopPropagation();
        const willOpen = exportMenu.hidden;
        exportMenu.hidden = !willOpen;
        exportDropdownBtn.setAttribute("aria-expanded", String(willOpen));
      });
      document.addEventListener("click", (e) => {
        if (!exportMenu.hidden && !exportMenu.contains(e.target) && !exportDropdownBtn.contains(e.target)) {
          closeExportMenu();
        }
      });
    }

    exportXlsxBtn?.addEventListener("click", async () => {
      closeExportMenu();
      const rangeParam = (state.activeRange || "30D").toLowerCase();
      if (exportDropdownBtn) exportDropdownBtn.disabled = true;
      try {
        const res = await fetch(`${ctx()}/admin/api/export/dashboard.xlsx?range=${encodeURIComponent(rangeParam)}`, {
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
        const filename = match ? match[1] : `nike-direct-dashboard-${rangeParam}.xlsx`;
        const url = URL.createObjectURL(blob);
        const a = document.createElement("a");
        a.href = url;
        a.download = filename;
        document.body.appendChild(a);
        a.click();
        document.body.removeChild(a);
        URL.revokeObjectURL(url);
        if (window.AdminToast && typeof AdminToast.success === "function") {
          AdminToast.success(`Đã xuất báo cáo Excel "${filename}".`);
        }
      } catch (err) {
        console.error("Dashboard Excel export failed:", err);
        if (window.AdminToast && typeof AdminToast.error === "function") {
          AdminToast.error(err.message || "Không thể xuất báo cáo Excel.");
        }
      } finally {
        if (exportDropdownBtn) exportDropdownBtn.disabled = false;
      }
    });

    el.exportReportBtn?.addEventListener("click", () => {
      closeExportMenu();
      exportFullDashboardCsv();
    });

    el.exportLocationBtn?.addEventListener("click", exportLocationCsv);
    el.tab7D?.addEventListener("click", () => setActiveRange("7D", false));
    el.tab30D?.addEventListener("click", () => setActiveRange("30D", false));
    el.tab12M?.addEventListener("click", () => setActiveRange("12M", false));

    el.orderSearch?.addEventListener("input", applyOrdersFilter);
    el.orderStatusFilter?.addEventListener("change", applyOrdersFilter);
    el.ordersPrevBtn?.addEventListener("click", () => {
      if (state.ordersPage > 1) {
        state.ordersPage -= 1;
        renderRecentOrdersPage();
      }
    });
    el.ordersNextBtn?.addEventListener("click", () => {
      const totalPages = Math.max(1, Math.ceil(state.filteredOrders.length / PAGE_SIZE));
      if (state.ordersPage < totalPages) {
        state.ordersPage += 1;
        renderRecentOrdersPage();
      }
    });

    el.productSearch?.addEventListener("input", applyProductsFilter);
    el.productsPrevBtn?.addEventListener("click", () => {
      if (state.productsPage > 1) {
        state.productsPage -= 1;
        renderTopSellingPage();
      }
    });
    el.productsNextBtn?.addEventListener("click", () => {
      const totalPages = Math.max(1, Math.ceil(state.filteredProducts.length / PAGE_SIZE));
      if (state.productsPage < totalPages) {
        state.productsPage += 1;
        renderTopSellingPage();
      }
    });
  }

  async function init() {
    bindEvents();

    const liveData = await loadDashboardData();
    if (liveData) {
      state.raw = liveData;
      renderKpis(liveData);
      renderOrderMix(liveData.ordersByStatus);
      renderSalesByLocation(liveData.locationSales);

      state.allOrders = Array.isArray(liveData.recentOrders) ? liveData.recentOrders : [];
      applyOrdersFilter();

      state.allProducts = Array.isArray(liveData.topSellingProducts) ? liveData.topSellingProducts : [];
      applyProductsFilter();
    } else {
      if (el.netRevenue) el.netRevenue.textContent = "0₫";
      if (el.grossSub) el.grossSub.textContent = "Không thể tải dữ liệu";
      if (el.aov) el.aov.textContent = "0₫";
      if (el.aovSub) el.aovSub.textContent = "—";
      if (el.activeOrders) el.activeOrders.textContent = "0";
      if (el.pendingBadge) el.pendingBadge.textContent = "—";
      if (el.totalStock) el.totalStock.textContent = "0";
      if (el.lowStockBadge) el.lowStockBadge.textContent = "—";
      renderOrderMix(null);
      renderSalesByLocation([]);
      renderRecentOrdersPage();
      renderTopSellingPage();
    }

    setActiveRange("30D", false);
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", init);
  } else {
    init();
  }
})();
