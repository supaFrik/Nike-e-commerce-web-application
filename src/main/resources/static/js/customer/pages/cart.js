/**
 * Nike E-commerce Cart Page - Interactive Client Logic & Dynamics
 * Handles AJAX quantity updates, item removal, Free Shipping gamification,
 * Accordion promo code, Wishlist integration, and synchronized rendering.
 */

const cartUpdateInFlight = new Set();
let isApplyingCoupon = false;
let appliedCouponCode = null;
const FREE_SHIPPING_THRESHOLD = 5000000; // 5.000.000₫

/* =========================================================================
   1. Notification Toast (Fallback when NikeToast not loaded)
   ========================================================================= */
function showToast(message) {
  if (window.NikeToast && typeof window.NikeToast.show === "function") {
    window.NikeToast.show({
      type: "info",
      title: "Thông báo",
      name: message
    });
    return;
  }

  let toast = document.getElementById("toast");
  if (!toast) {
    toast = document.createElement("div");
    toast.id = "toast";
    toast.className = "toast";
    toast.setAttribute("role", "status");
    toast.setAttribute("aria-live", "polite");
    toast.innerHTML = `
      <i class="fas fa-info-circle" aria-hidden="true"></i>
      <p class="toast-text"></p>
      <button class="toast-close" id="close-toast" aria-label="Đóng">&times;</button>
    `;
    document.body.appendChild(toast);

    if (!document.getElementById("toast-style")) {
      const style = document.createElement("style");
      style.id = "toast-style";
      style.textContent = `
        .toast {
          position: fixed;
          bottom: 1.5rem;
          right: 1.5rem;
          background: #111;
          color: #fff;
          padding: 0.9rem 1.25rem;
          border-radius: 9999px;
          box-shadow: 0 8px 30px rgba(0,0,0,.25);
          font-size: .9rem;
          z-index: 1000;
          opacity: 0;
          visibility: hidden;
          transform: translateY(15px);
          transition: all .3s cubic-bezier(.16,1,.3,1);
          display: flex;
          align-items: center;
          gap: 10px;
        }
        .toast.active {
          opacity: 1;
          visibility: visible;
          transform: translateY(0);
        }
        .toast .toast-text { margin: 0; color: #fff; }
        .toast .toast-close { background: transparent; border: none; color: #999; cursor: pointer; font-size: 18px; margin-left: 6px; }
      `;
      document.head.appendChild(style);
    }

    const closeBtn = toast.querySelector("#close-toast");
    if (closeBtn) {
      closeBtn.addEventListener("click", function () {
        toast.classList.remove("active");
      });
    }
  }

  toast.querySelector(".toast-text").textContent = message;
  toast.classList.add("active");
  setTimeout(function () {
    toast.classList.remove("active");
  }, 4000);
}

/* =========================================================================
   2. Helpers & Utilities
   ========================================================================= */
function cartHeaders() {
  const headers = {
    Accept: "application/json",
    "Content-Type": "application/json"
  };

  const csrfToken = document.querySelector('meta[name="_csrf"]')?.getAttribute("content");
  const csrfHeader = document.querySelector('meta[name="_csrf_header"]')?.getAttribute("content");

  if (csrfToken && csrfHeader) {
    headers[csrfHeader] = csrfToken;
  }

  return headers;
}

function cartPageEnv() {
  return (window.APP_CTX || "").replace(/\/$/, "");
}

function resolveCartImageUrl(imageUrl) {
  if (!imageUrl) return "";
  const normalized = String(imageUrl).trim();
  if (!normalized) return "";
  if (/^\/https?:\/\//i.test(normalized)) return normalized.slice(1);
  if (/^https?:\/\//i.test(normalized)) return normalized;
  return normalized.startsWith("/") ? `${cartPageEnv()}${normalized}` : `${cartPageEnv()}/${normalized}`;
}

function formatCurrency(value) {
  const n = Math.round(Number(value || 0));
  return n.toLocaleString("vi-VN") + "₫";
}

function escapeHtml(value) {
  return String(value ?? "")
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;")
    .replace(/'/g, "&#39;");
}

function updateItemCountDisplay(count) {
  const countEl = document.getElementById("cartTotalCount");
  if (countEl) {
    countEl.textContent = `${count} sản phẩm`;
  }
}

function syncCartBadge(count) {
  document.querySelectorAll(".cart-count").forEach(function (badge) {
    badge.textContent = count;
    badge.style.display = count > 0 ? "inline-flex" : "none";
  });
}

/* =========================================================================
   3. Free Shipping Progress Bar (Nike Minimalist Style)
   ========================================================================= */
function updateFreeShippingProgress(subtotal) {
  const fillEl = document.getElementById("freeShippingFill");
  const msgEl = document.getElementById("freeShippingMessage");
  if (!fillEl || !msgEl) return;

  const amount = Number(subtotal || 0);
  if (amount >= FREE_SHIPPING_THRESHOLD) {
    fillEl.style.width = "100%";
    msgEl.textContent = "Bạn đã đủ điều kiện nhận giao hàng miễn phí!";
  } else {
    const remaining = FREE_SHIPPING_THRESHOLD - amount;
    const percent = Math.min(100, Math.max(0, (amount / FREE_SHIPPING_THRESHOLD) * 100));
    fillEl.style.width = `${percent}%`;
    msgEl.textContent = `Thêm ${formatCurrency(remaining)} để nhận giao hàng miễn phí!`;
  }
}

/* =========================================================================
   4. Cart Summary State Application
   ========================================================================= */
function applyCartSummary(summary) {
  const count = summary.itemCount || 0;
  updateItemCountDisplay(count);
  syncCartBadge(count);

  const subtotalEl = document.getElementById("subtotalAmount");
  if (subtotalEl) {
    subtotalEl.textContent = formatCurrency(summary.subtotal);
  }

  const discountEl = document.getElementById("discountAmount");
  if (discountEl) {
    discountEl.textContent = "-" + formatCurrency(summary.discount);
  }

  const discountRow = document.getElementById("discountRow");
  if (discountRow) {
    discountRow.style.display = Number(summary.discount || 0) > 0 ? "flex" : "none";
  }

  const totalEl = document.getElementById("totalAmount");
  if (totalEl) {
    totalEl.textContent = formatCurrency(summary.total);
  }

  const checkoutBtn = document.getElementById("checkoutBtn");
  const hasUnavailableItems = summary.items && summary.items.some(function(item) {
    return !item.active || (item.stock != null && item.stock <= 0) || item.productStatus === 'OUT_OF_STOCK' || item.productStatus === 'DISCONTINUED' || item.productStatus === 'DRAFT';
  });
  if (checkoutBtn) {
    checkoutBtn.disabled = count === 0 || hasUnavailableItems;
    if (hasUnavailableItems) {
      checkoutBtn.title = "Vui lòng xóa các sản phẩm hết hàng hoặc ngừng mở bán để tiếp tục thanh toán.";
    } else {
      checkoutBtn.removeAttribute("title");
    }
  }

  // Update Free shipping progress
  updateFreeShippingProgress(summary.subtotal || 0);
}

function renderEmptyState() {
  const emptyCart = document.getElementById("emptyCart");
  const cartLayout = document.getElementById("cartLayout");

  if (emptyCart) emptyCart.style.display = "block";
  if (cartLayout) cartLayout.style.display = "none";
}

function renderFilledState() {
  const emptyCart = document.getElementById("emptyCart");
  const cartLayout = document.getElementById("cartLayout");

  if (emptyCart) emptyCart.style.display = "none";
  if (cartLayout) cartLayout.style.display = "grid";
}

/* =========================================================================
   5. Dynamic Synchronized Cart Item Rendering (Matching Nike UI)
   ========================================================================= */
function renderCartItems(items) {
  const list = document.getElementById("cartItemsList");
  if (!list) return;

  if (!items || items.length === 0) {
    list.innerHTML = "";
    renderEmptyState();
    return;
  }

  renderFilledState();

  list.innerHTML = items
    .map(function (item) {
      const imageUrl = resolveCartImageUrl(item.imageUrl);
      const isUnavailable = !item.active || (item.stock != null && item.stock <= 0) || item.productStatus === 'OUT_OF_STOCK' || item.productStatus === 'DISCONTINUED' || item.productStatus === 'DRAFT';
      const unavailableMsg = item.productStatus === 'DISCONTINUED'
        ? 'Sản phẩm đã ngừng mở bán'
        : item.productStatus === 'DRAFT'
          ? 'Sản phẩm chưa mở bán'
          : 'Sản phẩm hiện đã hết hàng';
      const warningHtml = isUnavailable ? `<div class="cart-item-alert" style="color: #dc2626; font-size: 13px; font-weight: 500; margin-top: 6px; display: flex; align-items: center; gap: 4px;"><i class="fas fa-exclamation-circle"></i> ${unavailableMsg}. Vui lòng xóa món này khỏi giỏ.</div>` : '';
      const minusDisabled = (item.quantity <= 1 || isUnavailable) ? "disabled" : "";
      const plusDisabled = (!item.active || isUnavailable || item.quantity >= (item.stock || 0)) ? "disabled" : "";

      return `
        <div class="cart-item${isUnavailable ? ' is-unavailable' : ''}" data-cart-item-id="${item.cartItemId}">
          <div class="item-image" data-view-product="${item.productId}">
            <img src="${escapeHtml(imageUrl)}" alt="${escapeHtml(item.productName)}">
          </div>
          <div class="item-details">
            <div class="item-header">
              <div class="item-info">
                <h3 class="item-title">${escapeHtml(item.productName)}</h3>
                <p class="item-category">${escapeHtml(item.categoryName)}</p>
                <p class="item-color">${escapeHtml(item.colorName)}</p>
                <p class="item-size">Kích cỡ: ${escapeHtml(item.size)}</p>
                ${warningHtml}
              </div>
              <div class="item-price">${formatCurrency(item.lineTotal)}</div>
            </div>

            <div class="item-actions">
              <button
                type="button"
                class="action-icon-btn remove-btn"
                title="Xóa sản phẩm"
                data-remove-cart-item="${item.cartItemId}">
                <i class="far fa-trash-alt"></i>
              </button>

              <div class="quantity-controls">
                <button
                  type="button"
                  class="quantity-btn"
                  data-change-quantity="${item.cartItemId}"
                  data-quantity-delta="-1"
                  ${minusDisabled}>
                  <i class="fas fa-minus"></i>
                </button>
                <span class="quantity-value" id="qty-${item.cartItemId}">${item.quantity}</span>
                <button
                  type="button"
                  class="quantity-btn"
                  data-change-quantity="${item.cartItemId}"
                  data-quantity-delta="1"
                  ${plusDisabled}>
                  <i class="fas fa-plus"></i>
                </button>
              </div>

              <button
                type="button"
                class="action-icon-btn wishlist-btn"
                title="Lưu vào yêu thích"
                data-product-id="${item.productId}"
                data-product-name="${escapeHtml(item.productName)}"
                data-product-category="${escapeHtml(item.categoryName)}"
                data-product-size="${escapeHtml(item.size)}"
                data-product-price="${item.unitPrice}"
                data-product-img="${escapeHtml(imageUrl)}">
                <i class="far fa-heart"></i>
              </button>
            </div>

            <div class="item-shipping-info">
              <div class="shipping-line">
                <span class="shipping-label">Vận chuyển:</span>
                <span class="shipping-value">Dự kiến giao hàng trong 2 - 4 ngày làm việc</span>
              </div>
              <div class="pickup-line">
                <span class="pickup-label">Nhận tại cửa hàng:</span>
                <a href="javascript:void(0)" class="pickup-link">Tìm cửa hàng gần nhất</a>
              </div>
            </div>
          </div>
        </div>
      `;
    })
    .join("");
}

function applyCartState(summary) {
  renderCartItems(summary.items || []);
  applyCartSummary(summary);
}

/* =========================================================================
   6. AJAX Cart Updates & Removal
   ========================================================================= */
async function updateCartItem(cartItemId, quantity) {
  if (cartUpdateInFlight.has(cartItemId)) return;

  cartUpdateInFlight.add(cartItemId);
  toggleRowLoading(cartItemId, true);

  try {
    const response = await fetch(`/api/cart/items/${cartItemId}`, {
      method: "PATCH",
      headers: cartHeaders(),
      body: JSON.stringify({ quantity }),
      credentials: "same-origin"
    });

    const data = await response.json();
    if (!response.ok) {
      throw new Error(data.message || "Không thể cập nhật số lượng");
    }

    applyCartState(data);
  } catch (error) {
    showToast(error.message || "Không thể cập nhật giỏ hàng");
  } finally {
    cartUpdateInFlight.delete(cartItemId);
    toggleRowLoading(cartItemId, false);
  }
}

async function removeCartItem(cartItemId) {
  if (cartUpdateInFlight.has(cartItemId)) return;

  const row = document.querySelector(`[data-cart-item-id="${cartItemId}"]`);
  if (row) {
    row.classList.add("removing");
  }

  cartUpdateInFlight.add(cartItemId);
  toggleRowLoading(cartItemId, true);

  try {
    const response = await fetch(`/api/cart/items/${cartItemId}`, {
      method: "DELETE",
      headers: cartHeaders(),
      credentials: "same-origin"
    });

    const data = await response.json();
    if (!response.ok) {
      throw new Error(data.message || "Không thể xóa sản phẩm");
    }

    applyCartState(data);
    showToast("Đã xóa sản phẩm khỏi giỏ hàng");
  } catch (error) {
    if (row) row.classList.remove("removing");
    showToast(error.message || "Không thể xóa sản phẩm");
  } finally {
    cartUpdateInFlight.delete(cartItemId);
    toggleRowLoading(cartItemId, false);
  }
}

function changeQuantity(cartItemId, delta) {
  const qtyEl = document.getElementById(`qty-${cartItemId}`);
  let current = parseInt(qtyEl?.textContent, 10);

  if (Number.isNaN(current) || current < 1) {
    current = 1;
  }

  const next = current + delta;
  if (next < 1 || next === current) {
    return;
  }

  updateCartItem(cartItemId, next);
}

function toggleRowLoading(cartItemId, isLoading) {
  const row = document.querySelector(`[data-cart-item-id="${cartItemId}"]`);
  if (!row) return;

  row.classList.toggle("updating", isLoading);
  row.querySelectorAll(".quantity-btn").forEach(function (button) {
    if (isLoading) {
      button.dataset.wasDisabled = button.disabled ? "true" : "false";
      button.disabled = true;
      return;
    }
    button.disabled = button.dataset.wasDisabled === "true";
    delete button.dataset.wasDisabled;
  });

  const removeBtn = row.querySelector(".remove-btn");
  if (removeBtn) {
    removeBtn.style.pointerEvents = isLoading ? "none" : "auto";
  }
}

function viewProduct(productId) {
  window.location.href = `${cartPageEnv()}/product-detail?id=${productId}`;
}

/* =========================================================================
   7. Promo Code & Coupon Logic
   ========================================================================= */
async function applyCouponCode() {
  const promoInput = document.getElementById("promoCode");
  const code = promoInput ? promoInput.value.trim().toUpperCase() : "";

  if (!code) {
    showToast("Vui lòng nhập mã giảm giá");
    return;
  }

  if (isApplyingCoupon) {
    showToast("Hệ thống đang xử lý, vui lòng chờ trong giây lát...");
    return;
  }

  if (appliedCouponCode === code) {
    showToast(`Mã ${code} đã được áp dụng`);
    return;
  }

  isApplyingCoupon = true;
  const applyBtn = document.getElementById("applyPromoBtn");
  if (applyBtn) {
    applyBtn.disabled = true;
    applyBtn.textContent = "Đang xử lý...";
  }

  try {
    const subtotalText = document.getElementById("subtotalAmount")?.textContent || "0";
    const orderAmount = parseFloat(subtotalText.replace(/[^0-9]/g, "")) || 0;

    const response = await fetch("/api/coupons/apply", {
      method: "POST",
      headers: cartHeaders(),
      body: JSON.stringify({ code, orderAmount })
    });

    const data = await response.json();
    if (!response.ok) {
      throw new Error(data.message || "Mã giảm giá không hợp lệ");
    }

    appliedCouponCode = code;
    sessionStorage.setItem("appliedCouponCode", code);

    const discountEl = document.getElementById("discountAmount");
    if (discountEl) discountEl.textContent = "-" + formatCurrency(data.discountAmount);

    const discountRow = document.getElementById("discountRow");
    if (discountRow) discountRow.style.display = "flex";

    const totalEl = document.getElementById("totalAmount");
    if (totalEl) totalEl.textContent = formatCurrency(data.finalAmount);

    showToast("Áp dụng mã giảm giá thành công! 🎉");
  } catch (error) {
    showToast(error.message || "Không thể áp dụng mã giảm giá");
  } finally {
    isApplyingCoupon = false;
    if (applyBtn) {
      applyBtn.disabled = false;
      applyBtn.textContent = "Áp dụng";
    }
  }
}

/* =========================================================================
   8. Wishlist & Favorites Integration
   ========================================================================= */
function handleWishlistClick(button) {
  const productId = button.dataset.productId;
  const productName = button.dataset.productName;
  const categoryName = button.dataset.productCategory;
  const size = button.dataset.productSize;
  const price = button.dataset.productPrice;
  const img = button.dataset.productImg;

  if (window.NikeFavouritesManager && typeof window.NikeFavouritesManager.addItem === "function") {
    window.NikeFavouritesManager.addItem({
      id: productId,
      name: productName,
      subtitle: categoryName,
      size: size,
      price: price,
      img: img
    });

    button.classList.add("active");

    if (window.NikeToast && typeof window.NikeToast.show === "function") {
      window.NikeToast.show({
        type: "favourite",
        name: productName,
        subtitle: categoryName,
        size: size,
        price: formatCurrency(price),
        img: img
      });
    } else {
      showToast(`Đã thêm "${productName}" vào mục Yêu thích ❤️`);
    }

    renderFavoritesSection();
  } else {
    button.classList.toggle("active");
    showToast(`Đã lưu "${productName}" vào mục Yêu thích!`);
  }
}

function renderFavoritesSection() {
  const gridEl = document.getElementById("favoritesGrid");
  const emptyText = document.getElementById("favoritesEmptyText");
  if (!gridEl || !emptyText) return;

  if (window.NikeFavouritesManager && typeof window.NikeFavouritesManager.getItems === "function") {
    const items = window.NikeFavouritesManager.getItems() || [];
    if (items.length > 0) {
      emptyText.style.display = "none";
      gridEl.style.display = "grid";
      gridEl.innerHTML = items
        .slice(0, 4)
        .map(function (item) {
          return `
            <div class="fav-card" data-view-product="${item.id}">
              <img src="${escapeHtml(item.img)}" alt="${escapeHtml(item.name)}">
              <div class="fav-card-title">${escapeHtml(item.name)}</div>
              <div class="fav-card-price">${formatCurrency(item.price)}</div>
              <button type="button" class="fav-add-btn" data-view-product="${item.id}">Xem sản phẩm</button>
            </div>
          `;
        })
        .join("");
    } else {
      emptyText.style.display = "block";
      gridEl.style.display = "none";
    }
  }
}

/* =========================================================================
   9. Promo Code Accordion Toggle
   ========================================================================= */
function initPromoAccordion() {
  const toggleBtn = document.getElementById("promoToggleBtn");
  const content = document.getElementById("promoContent");
  if (!toggleBtn || !content) return;

  toggleBtn.addEventListener("click", function () {
    const isExpanded = toggleBtn.getAttribute("aria-expanded") === "true";
    toggleBtn.setAttribute("aria-expanded", String(!isExpanded));
    content.style.display = isExpanded ? "none" : "block";
  });
}

/* =========================================================================
   10. Event Delegation & Initialization
   ========================================================================= */
function bindCartActions() {
  document.addEventListener("click", function (event) {
    const productLink = event.target.closest("[data-view-product]");
    if (productLink && !event.target.closest(".action-icon-btn") && !event.target.closest(".quantity-controls")) {
      viewProduct(productLink.dataset.viewProduct);
      return;
    }

    const quantityButton = event.target.closest("[data-change-quantity]");
    if (quantityButton) {
      changeQuantity(Number(quantityButton.dataset.changeQuantity), Number(quantityButton.dataset.quantityDelta));
      return;
    }

    const removeButton = event.target.closest("[data-remove-cart-item]");
    if (removeButton) {
      removeCartItem(Number(removeButton.dataset.removeCartItem));
      return;
    }

    const wishlistButton = event.target.closest(".wishlist-btn");
    if (wishlistButton) {
      handleWishlistClick(wishlistButton);
      return;
    }

    if (event.target.closest("#applyPromoBtn")) {
      applyCouponCode();
    }
  });

  initPromoAccordion();

  // Initialize Free shipping bar with current rendered subtotal
  const subtotalText = document.getElementById("subtotalAmount")?.textContent || "0";
  const initialSubtotal = parseFloat(subtotalText.replace(/[^0-9]/g, "")) || 0;
  updateFreeShippingProgress(initialSubtotal);

  // Initialize Favorites section
  renderFavoritesSection();

  // Initialize Recommendations Carousel (Ref 1)
  const track = document.getElementById("recommendationsTrack");
  const prevBtn = document.getElementById("recomPrevBtn");
  const nextBtn = document.getElementById("recomNextBtn");
  const skipBtn = document.getElementById("skipRecommendationsBtn");
  const recSection = document.getElementById("cartRecommendationsSection");

  prevBtn?.addEventListener("click", function () {
    track?.scrollBy({ left: -340, behavior: "smooth" });
  });

  nextBtn?.addEventListener("click", function () {
    track?.scrollBy({ left: 340, behavior: "smooth" });
  });

  skipBtn?.addEventListener("click", function () {
    if (recSection) recSection.style.display = "none";
  });
}

if (document.readyState === "loading") {
  document.addEventListener("DOMContentLoaded", bindCartActions);
} else {
  bindCartActions();
}
