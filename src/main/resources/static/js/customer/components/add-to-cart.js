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

  const requestData = {
    variantId: Number(selectedVariant.id),
    quantity: 1
  };

  const addToCartBtn = document.querySelector('.add-to-cart');
  const originalText = addToCartBtn ? addToCartBtn.textContent : '';
  if (addToCartBtn) {
    addToCartBtn.disabled = true;
    addToCartBtn.textContent = 'Adding...';
  }

  fetch('/api/cart/items', {
    method: 'POST',
    headers: buildCartHeaders(),
    body: JSON.stringify(requestData),
    credentials: 'same-origin'
  })
    .then(function(res) {
      const contentType = res.headers.get('content-type') || '';

      if (!res.ok) {
        if (contentType.includes('application/json')) {
          return res.json().then(function(err) {
            return Promise.reject(err);
          });
        }

        if (res.status === 401) {
          return Promise.reject({ message: 'Please log in to add items to cart.' });
        }
        if (res.status === 403) {
          return Promise.reject({ message: 'Access denied. Please try again.' });
        }
        if (res.status === 404) {
          return Promise.reject({ message: 'Selected variant was not found.' });
        }

        return Promise.reject({ message: 'Add to cart failed.' });
      }

      if (!contentType.includes('application/json')) {
        return Promise.reject({ message: 'Server returned unexpected response format.' });
      }

      return res.json();
    })
    .then(function(data) {
      if (!data.success) {
        alert(data.message || 'Add to cart failed.');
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
          title: 'Added to Bag',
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
        addToCartBtn.textContent = 'Added!';
        setTimeout(function() {
          addToCartBtn.textContent = originalText;
        }, 1800);
      }
    })
    .catch(function(err) {
      const message = err?.message || err?.error || 'Unknown error';
      console.error('Add to cart error:', message);
    })
    .finally(function() {
      if (addToCartBtn) {
        addToCartBtn.disabled = false;
        if (addToCartBtn.textContent === 'Adding...') {
          addToCartBtn.textContent = originalText;
        }
      }
    });
}
