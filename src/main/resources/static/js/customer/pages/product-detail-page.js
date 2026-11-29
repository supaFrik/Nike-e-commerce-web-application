(function () {
  function escapeHtml(value) {
    return String(value || "")
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;")
      .replace(/"/g, "&quot;")
      .replace(/'/g, "&#39;");
  }

  function resolveImagePath(path) {
    const normalized = String(path || "").trim();
    if (!normalized) {
      return normalized;
    }
    if (/^\/https?:\/\//i.test(normalized)) {
      return normalized.slice(1);
    }
    return normalized;
  }

  function resolveInitialImage(images) {
    if (!images || images.length === 0) {
      return null;
    }
    return images.find((image) => image.isMainForColor) || images[0];
  }

  function updateImageCount(images) {
    const imageCountLabel = document.getElementById("image-count-label");
    if (!imageCountLabel) {
      return;
    }
    const total = images && images.length ? images.length : 1;
    imageCountLabel.textContent = total + (total === 1 ? " view" : " views");
  }

  function loadPayload() {
    const payload = document.getElementById("productDetailPayload");
    if (!payload) {
      throw new Error("Missing product detail payload");
    }
    return JSON.parse(payload.innerHTML.trim());
  }

  const payload = loadPayload();
  const defaultProductImage = payload.defaultProductImage;
  const defaultProductName = payload.defaultProductName;
  window.productDetailState = {
    productStatus: payload.productStatus || "",
    colors: payload.colors || [],
    selectedColorIndex: 0,
    selectedVariantId: null,
    selectedImageIndex: 0
  };

  function setActiveImage(index) {
    const color = window.productDetailState.colors[window.productDetailState.selectedColorIndex];
    if (!color || !color.images || color.images.length === 0) {
      return;
    }

    const boundedIndex = ((index % color.images.length) + color.images.length) % color.images.length;
    const image = color.images[boundedIndex];
    const currentImage = document.getElementById("currentImage");
    if (!currentImage) {
      return;
    }

    window.productDetailState.selectedImageIndex = boundedIndex;
    currentImage.src = resolveImagePath(image.path);
    currentImage.alt = image.altText || image.title || defaultProductName;

    document.querySelectorAll(".thumbnail-item").forEach((item, itemIndex) => {
      const isActive = itemIndex === boundedIndex;
      item.classList.toggle("active", isActive);
      item.setAttribute("aria-selected", isActive ? "true" : "false");
    });
  }

  function bindThumbnailEvents() {
    const currentImage = document.getElementById("currentImage");
    if (!currentImage) {
      return;
    }

    const thumbnails = Array.from(document.querySelectorAll(".thumbnail-item"));
    thumbnails.forEach((button, index) => {
      button.setAttribute("aria-selected", button.classList.contains("active") ? "true" : "false");

      button.addEventListener("click", () => {
        const imageIndex = Number(button.dataset.thumbnailIndex);
        if (!Number.isNaN(imageIndex)) {
          setActiveImage(imageIndex);
          return;
        }

        document.querySelectorAll(".thumbnail-item").forEach((item) => {
          item.classList.remove("active");
          item.setAttribute("aria-selected", "false");
        });
        button.classList.add("active");
        button.setAttribute("aria-selected", "true");
        currentImage.src = resolveImagePath(button.dataset.imagePath);
        currentImage.alt = button.dataset.altText || defaultProductName;
      });

      button.addEventListener("keydown", (event) => {
        if (event.key !== "ArrowLeft" && event.key !== "ArrowRight") {
          return;
        }

        const direction = event.key === "ArrowRight" ? 1 : -1;
        const nextIndex = (index + direction + thumbnails.length) % thumbnails.length;
        event.preventDefault();
        thumbnails[nextIndex].focus();
        setActiveImage(nextIndex);
      });
    });
  }

  function bindVariantEvents() {
    document.querySelectorAll(".size-option:not(.disabled)").forEach((button) => {
      button.addEventListener("click", () => {
        document.querySelectorAll(".size-option").forEach((item) => {
          item.classList.remove("selected");
          item.setAttribute("aria-checked", "false");
        });

        button.classList.add("selected");
        button.setAttribute("aria-checked", "true");
        window.productDetailState.selectedVariantId = button.dataset.variantId;
        updateAddToCartButton();
      });
    });
  }

  function renderImages(images) {
    const thumbnailNav = document.getElementById("thumbnail-nav");
    const currentImage = document.getElementById("currentImage");
    if (!thumbnailNav || !currentImage) {
      return;
    }

    updateImageCount(images);
    if (!images || images.length === 0) {
      thumbnailNav.innerHTML = "";
      currentImage.src = defaultProductImage;
      currentImage.alt = defaultProductName;
      return;
    }

    const initialImage = resolveInitialImage(images);
    const initialIndex = images.findIndex((image) => initialImage && image.id === initialImage.id);
    window.productDetailState.selectedImageIndex = initialIndex >= 0 ? initialIndex : 0;
    currentImage.src = resolveImagePath(initialImage.path);
    currentImage.alt = initialImage.altText || initialImage.title || defaultProductName;

    const hasMainImage = images.some((image) => image.isMainForColor);
    thumbnailNav.innerHTML = images.map((image, index) => {
      const isActive = image.isMainForColor || (!hasMainImage && index === 0);
      const altText = image.altText || image.title || "Product image";
      const imagePath = resolveImagePath(image.path);
      return `<button type="button" class="thumbnail-item ${isActive ? "active" : ""}" data-thumbnail-index="${index}" data-image-path="${escapeHtml(imagePath)}" data-alt-text="${escapeHtml(altText)}" aria-label="View image ${index + 1}"><img src="${escapeHtml(imagePath)}" alt="${escapeHtml(altText)}"></button>`;
    }).join("");

    bindThumbnailEvents();
  }

  function renderVariants(variants) {
    const sizeOptions = document.getElementById("size-options");
    if (!sizeOptions) {
      return;
    }

    if (!variants || variants.length === 0) {
      sizeOptions.innerHTML = '<div class="no-sizes-message" role="status">Không có kích cỡ khả dụng.</div>';
      return;
    }

    sizeOptions.innerHTML = variants.map((variant) => {
      const disabled = variant.stock <= 0 || !variant.active;
      const stockLabel = disabled ? "Hết hàng" : (variant.stock <= 3 ? "Còn ít" : "Còn hàng");
      return `<button type="button" class="size-btn size-option ${disabled ? "disabled out-of-stock" : ""}" data-variant-id="${variant.id}" data-size="${escapeHtml(variant.size)}" data-stock="${variant.stock}" role="radio" aria-checked="false"${disabled ? ' disabled="disabled"' : ""}><span class="size-label">${escapeHtml(variant.size)}</span><span class="size-stock">${stockLabel}</span></button>`;
    }).join("");

    bindVariantEvents();
  }

  function updateAddToCartButton() {
    const button = document.getElementById("add-to-cart-button");
    if (!button) {
      return;
    }
    const color = window.productDetailState.colors[window.productDetailState.selectedColorIndex];
    const colorSoldOut = Boolean(color && color.soldOut);
    const productStatus = window.productDetailState.productStatus || "";
    const isDiscontinued = productStatus === "DISCONTINUED";
    const isOutOfStock = productStatus === "OUT_OF_STOCK" || colorSoldOut;

    if (isDiscontinued) {
      button.disabled = true;
      button.textContent = "Ngừng mở bán";
    } else if (isOutOfStock) {
      button.disabled = true;
      button.textContent = "Hết hàng";
    } else if (!window.productDetailState.selectedVariantId) {
      button.disabled = true;
      button.textContent = "Thêm vào giỏ hàng";
    } else {
      button.disabled = false;
      button.textContent = "Thêm vào giỏ hàng";
    }
  }

  function renderColor(index) {
    const color = window.productDetailState.colors[index];
    if (!color) {
      return;
    }

    window.productDetailState.selectedColorIndex = index;
    window.productDetailState.selectedVariantId = null;
    const colorSoldOut = Boolean(color.soldOut);

    const selectedColorLabel = document.getElementById("selected-color-label");
    if (selectedColorLabel) {
      selectedColorLabel.textContent = color.colorName;
    }

    const selectedColorDetail = document.getElementById("selected-color-detail");
    if (selectedColorDetail) {
      selectedColorDetail.textContent = color.colorName;
    }

    document.querySelectorAll(".color-option").forEach((button, buttonIndex) => {
      const isSelected = buttonIndex === index;
      button.classList.toggle("active", isSelected);
      button.classList.toggle("selected", isSelected);
      button.setAttribute("aria-pressed", isSelected ? "true" : "false");
    });

    renderImages(color.images);
    renderVariants(color.variants);

    const soldOutAlert = document.getElementById("sold-out-colour-alert");
    if (soldOutAlert) {
      soldOutAlert.hidden = !colorSoldOut;
    }

    const mainImage = document.querySelector(".main-image");
    if (mainImage) {
      mainImage.classList.toggle("is-color-sold-out", colorSoldOut);
    }

    updateAddToCartButton();
  }

  
  function initWearingCarousel() {
    const wrapper = document.getElementById("wearingCarouselWrapper");
    const prevBtn = document.getElementById("wearingPrevBtn");
    const nextBtn = document.getElementById("wearingNextBtn");
    if (!wrapper || !prevBtn || !nextBtn) return;

    const updateButtons = () => {
      const tolerance = 6;
      const maxScroll = wrapper.scrollWidth - wrapper.clientWidth;
      prevBtn.disabled = wrapper.scrollLeft <= tolerance;
      nextBtn.disabled = wrapper.scrollLeft >= maxScroll - tolerance;
    };

    const getScrollAmount = () => {
      const firstCard = wrapper.querySelector(".wearing-card");
      return firstCard ? firstCard.offsetWidth + 16 : 316;
    };

    prevBtn.addEventListener("click", () => {
      wrapper.scrollBy({ left: -getScrollAmount(), behavior: "smooth" });
    });

    nextBtn.addEventListener("click", () => {
      wrapper.scrollBy({ left: getScrollAmount(), behavior: "smooth" });
    });

    wrapper.addEventListener("scroll", updateButtons, { passive: true });
    window.addEventListener("resize", updateButtons, { passive: true });
    updateButtons();
  }

  document.addEventListener("DOMContentLoaded", () => {
    initWearingCarousel();
    document.querySelectorAll(".color-option[data-color-index]").forEach((button) => {
      button.addEventListener("click", () => renderColor(Number(button.dataset.colorIndex)));
    });

    document.getElementById("add-to-cart-button")?.addEventListener("click", () => {
      if (typeof window.addToCart === "function") {
        window.addToCart();
      }
    });

    document.getElementById("prev-image-button")?.addEventListener("click", () => {
      setActiveImage(window.productDetailState.selectedImageIndex - 1);
    });
    document.getElementById("next-image-button")?.addEventListener("click", () => {
      setActiveImage(window.productDetailState.selectedImageIndex + 1);
    });

    const deliveryToggle = document.getElementById("delivery-returns-toggle");
    const deliveryPanel = document.getElementById("delivery-returns-panel");
    if (deliveryToggle && deliveryPanel) {
      deliveryToggle.addEventListener("click", () => {
        const expanded = deliveryToggle.getAttribute("aria-expanded") === "true";
        deliveryToggle.setAttribute("aria-expanded", expanded ? "false" : "true");
        deliveryPanel.hidden = expanded;
      });
    }

    bindThumbnailEvents();
    bindVariantEvents();
    updateImageCount(window.productDetailState.colors[0] ? window.productDetailState.colors[0].images : []);
    if (window.productDetailState.colors.length > 0) {
      renderColor(0);
    } else {
      updateAddToCartButton();
    }

    const revealPage = () => document.body.classList.remove("is-loading");
    if (document.readyState === "complete") {
      revealPage();
    } else {
      window.addEventListener("load", revealPage, { once: true });
      window.setTimeout(revealPage, 900);
    }
  });
})();
