/**
 * Nike E-commerce Add To Cart Component
 * Handles adding items to cart and triggering the header-attached notification panel.
 */
function resolveSelectedVariant() {
  if (typeof productDetailState !== 'undefined' && productDetailState.selectedVariantId) {
    const selectedColor = productDetailState.colors?.[productDetailState.selectedColorIndex];
    const selectedVariant = selectedColor?.variants?.find(function(variant) {
      return String(variant.id) === String(productDetailState.selectedVariantId);
    });

    if (selectedVariant) {
      return selectedVariant;
    }
  }

  const selectedSizeElem = document.querySelector('.size-option.selected');
  if (!selectedSizeElem) {
    return null;
  }

  return {
    id: selectedSizeElem.getAttribute('data-variant-id'),
    size: selectedSizeElem.getAttribute('data-size')
  };
}

function buildCartHeaders() {
  const headers = {
    'Content-Type': 'application/json'
  };

  const csrfTokenMeta = document.querySelector('meta[name="_csrf"]');
  const csrfHeaderMeta = document.querySelector('meta[name="_csrf_header"]');

  if (!csrfTokenMeta || !csrfHeaderMeta) {
    return headers;
  }

  const csrfToken = csrfTokenMeta.getAttribute('content');
  const csrfHeader = csrfHeaderMeta.getAttribute('content');
  if (csrfToken && csrfHeader) {
    headers[csrfHeader] = csrfToken;
  }

  return headers;
}

function addToCart() {
  const productStatus = typeof productDetailState !== 'undefined' ? productDetailState.productStatus : '';
  if (productStatus === 'OUT_OF_STOCK' || productStatus === 'DISCONTINUED' || productStatus === 'DRAFT') {
    const statusMessage = productStatus === 'DISCONTINUED'
      ? 'Sản phẩm này đã ngừng mở bán.'
      : productStatus === 'DRAFT'
        ? 'Sản phẩm này chưa mở bán.'
        : 'Sản phẩm này hiện đã hết hàng.';
    if (window.NikeToast && typeof window.NikeToast.show === 'function') {
      window.NikeToast.show({
        type: 'warning',
        title: 'Không thể thêm vào giỏ',
        name: statusMessage,
        subtitle: ''
      });
    }
    return;
  }

  const selectedVariant = resolveSelectedVariant();
  if (!selectedVariant || !selectedVariant.id) {
    const sizeSelection = document.querySelector('.size-selection');
    const sizeError = document.getElementById('sizeSelectionError');
    if (sizeError) {
      sizeError.style.display = 'block';
    }
    if (sizeSelection) {
      sizeSelection.scrollIntoView({ behavior: 'smooth', block: 'center' });
    }
    return;
  }

  if (selectedVariant.active === false || (selectedVariant.stock != null && Number(selectedVariant.stock) <= 0)) {
    if (window.NikeToast && typeof window.NikeToast.show === 'function') {
      window.NikeToast.show({
        type: 'warning',
        title: 'Hết hàng',
        name: 'Kích cỡ đã chọn hiện không còn hàng.',
        subtitle: ''
      });
    }
    return;
  }

  const requestData = {
    variantId: Number(selectedVariant.id),
    quantity: 1
  };

  const addToCartBtn = document.querySelector('.add-to-cart');
  const originalText = addToCartBtn ? addToCartBtn.textContent : '';
  if (addToCartBtn) {
    addToCartBtn.disabled = true;
    addToCartBtn.textContent = 'Đang thêm...';
  }

  fetch('/api/cart/items', {
    method: 'POST',
    headers: buildCartHeaders(),
    body: JSON.stringify(requestData),
    credentials: 'same-origin'
  })
    .then(function(res) {
      if (res.redirected || (res.url && res.url.includes('/login')) || res.status === 401) {
        return Promise.reject({ authRequired: true, message: 'Vui lòng đăng nhập để thêm sản phẩm vào giỏ hàng.' });
      }

      const contentType = res.headers.get('content-type') || '';

      if (!res.ok) {
        if (contentType.includes('application/json')) {
          return res.json().then(function(err) {
            return Promise.reject(err);
          });
        }

        if (res.status === 403) {
          return Promise.reject({ message: 'Không có quyền truy cập. Vui lòng thử lại.' });
        }
        if (res.status === 404) {
          return Promise.reject({ message: 'Không tìm thấy phiên bản sản phẩm đã chọn.' });
        }

        return Promise.reject({ message: 'Thêm vào giỏ hàng thất bại.' });
      }

      if (!contentType.includes('application/json')) {
        return Promise.reject({ authRequired: true, message: 'Vui lòng đăng nhập để thêm sản phẩm vào giỏ hàng.' });
      }

      return res.json();
    })
    .then(function(data) {
      if (!data.success) {
        alert(data.message || 'Thêm vào giỏ hàng thất bại.');
        return;
      }

      const badges = document.querySelectorAll('.cart-count');
      if (badges.length && data.itemCount != null) {
        badges.forEach(function(badge) {
          badge.innerText = data.itemCount;
          badge.style.display = data.itemCount > 0 ? 'inline-flex' : 'none';
        });
      }

      // Extract product details for the header-attached toast
      const productName = document.querySelector('.product-title')?.textContent?.trim() || 'Nike Product';
      const productSubtitle = document.querySelector('.product-subtitle')?.textContent?.trim() || '';
      const productPrice = document.querySelector('.sale-price, .regular-price')?.textContent?.trim() || '';
      const currentImg = document.getElementById('currentImage')?.src || '';
      const appCtx = (document.getElementById('appRuntime') && document.getElementById('appRuntime').dataset.appCtx) || '';

      if (window.NikeToast && typeof window.NikeToast.show === 'function') {
        window.NikeToast.show({
          type: 'bag',
          title: 'Đã thêm vào giỏ hàng',
          name: productName,
          subtitle: productSubtitle,
          size: selectedVariant.size,
          price: productPrice,
          img: currentImg,
          cartCount: data.itemCount,
          viewBagUrl: appCtx + '/cart',
          checkoutUrl: appCtx + '/checkout'
        });
      }

      if (addToCartBtn) {
        addToCartBtn.textContent = 'Đã thêm!';
        setTimeout(function() {
          addToCartBtn.textContent = originalText;
        }, 1800);
      }
    })
    .catch(function(err) {
      const message = err?.message || err?.error || 'Lỗi không xác định';
      console.error('Add to cart error:', message);
      if (err?.authRequired) {
        const redirectUrl = '/login?continue=' + encodeURIComponent(window.location.pathname + window.location.search);
        if (window.NikeToast && typeof window.NikeToast.show === 'function') {
          window.NikeToast.show({
            type: 'warning',
            title: 'Yêu cầu đăng nhập',
            name: 'Vui lòng đăng nhập',
            subtitle: 'Bạn cần đăng nhập tài khoản để thêm sản phẩm vào giỏ hàng.',
            viewBagUrl: redirectUrl
          });
        }
        setTimeout(function() {
          window.location.href = redirectUrl;
        }, 1200);
      } else {
        if (window.NikeToast && typeof window.NikeToast.show === 'function') {
          window.NikeToast.show({
            type: 'error',
            title: 'Lỗi',
            name: 'Không thể thêm vào giỏ',
            subtitle: message
          });
        }
      }
    })
    .finally(function() {
      if (addToCartBtn) {
        if (typeof window.updateAddToCartButton === 'function') {
          const showingAdded = addToCartBtn.textContent === 'Đã thêm!';
          window.updateAddToCartButton();
          if (showingAdded && !addToCartBtn.disabled) {
            addToCartBtn.textContent = 'Đã thêm!';
          }
        } else {
          const currentStatus = typeof productDetailState !== 'undefined' ? productDetailState.productStatus : '';
          addToCartBtn.disabled = currentStatus === 'OUT_OF_STOCK' || currentStatus === 'DISCONTINUED' || currentStatus === 'DRAFT';
          if (addToCartBtn.textContent === 'Đang thêm...') {
            addToCartBtn.textContent = originalText;
          }
        }
      }
    });
}
