(function () {
  function escapeHtml(value) {
    return window.NikeRuntime.escapeHtml(value);
  }

  function resolveImagePath(path) {
    return window.NikeRuntime.resolveImagePath(path);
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
    imageCountLabel.textContent = total + " ảnh";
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

  const viewSwitch = document.querySelector(".gallery-switch");

  const gallery = viewSwitch?.parentElement;
  const canvas = gallery?.querySelector(".gallery-model");
  const status = gallery?.querySelector(".gallery-status");

  function showImages() {
    if (!gallery) return;
    gallery.classList.remove("show-model");
    canvas.hidden = true;
    status.textContent = "";
    viewSwitch.children[0].setAttribute("aria-pressed", "true");
    viewSwitch.children[1].setAttribute("aria-pressed", "false");
  }

  if (viewSwitch) {
    const [images, model] = viewSwitch.querySelectorAll("button");
    const customModelUrl = (viewSwitch.dataset.modelUrl || payload.model3dUrl || "").trim();
    let viewer;
    images.addEventListener("click", showImages);
    model.addEventListener("click", async () => {
      gallery.classList.add("show-model");
      canvas.hidden = false;
      images.setAttribute("aria-pressed", "false");
      model.setAttribute("aria-pressed", "true");
      if (viewer) return;
      status.textContent = "Loading model…";
      try {
        viewer = customModelUrl
          ? import("../product3d/viewer.js").then((module) => module.mount(canvas, customModelUrl))
          : import("../phantom6/viewer.js").then((module) => module.mount(canvas));
        await viewer;
        status.textContent = "";
      } catch (error) {
        viewer = null;
        console.error("3D viewer failed to load", error);
        if (!canvas.hidden) {
          showImages();
          status.textContent = "3D model unavailable";
        }
      }
    });
  }

  function setActiveImage(index) {
    showImages();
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

        showImages();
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
    showImages();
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
      sizeOptions.innerHTML = '<div class="no-sizes-message" role="status">No sizes available.</div>';
      return;
    }

    const productStatus = window.productDetailState.productStatus;
    const productUnavailable = productStatus === "OUT_OF_STOCK" || productStatus === "DISCONTINUED" || productStatus === "DRAFT";
    sizeOptions.innerHTML = variants.map((variant) => {
      const disabled = productUnavailable || variant.stock <= 0 || !variant.active;
      let stockLabel;
      if (productStatus === "DISCONTINUED") {
        stockLabel = "Ngừng mở bán";
      } else if (productStatus === "DRAFT") {
        stockLabel = "Sắp ra mắt";
      } else if (disabled) {
        stockLabel = "Hết hàng";
      } else {
        stockLabel = variant.stock <= 3 ? "Còn ít" : "Còn hàng";
      }
      return `<button type="button" class="size-btn size-option ${disabled ? "disabled out-of-stock" : ""}" data-variant-id="${variant.id}" data-size="${escapeHtml(variant.size)}" data-stock="${variant.stock}" role="radio" aria-checked="false"${disabled ? ' disabled="disabled"' : ""}><span class="size-label">${escapeHtml(variant.size)}</span><span class="size-stock">${stockLabel}</span></button>`;
    }).join("");

    bindVariantEvents();
  }

  function updateAddToCartButton() {
    const button = document.getElementById("add-to-cart-button");
    if (!button) {
      return;
    }
    const productStatus = window.productDetailState.productStatus;
    const color = window.productDetailState.colors[window.productDetailState.selectedColorIndex];
    const colorSoldOut = Boolean(color && color.soldOut);
    const isDiscontinued = productStatus === "DISCONTINUED";
    const isDraft = productStatus === "DRAFT";
    const isOutOfStock = productStatus === "OUT_OF_STOCK" || colorSoldOut;

    if (isDiscontinued) {
      button.disabled = true;
      button.textContent = "Ngừng mở bán";
      return;
    }
    if (isDraft) {
      button.disabled = true;
      button.textContent = "Sắp ra mắt";
      return;
    }
    if (isOutOfStock) {
      button.disabled = true;
      button.textContent = "Hết hàng";
      return;
    }

    button.disabled = false;
    button.textContent = "Thêm vào giỏ hàng";

    const stickyBtn = document.getElementById("mobile-sticky-add-to-cart");
    if (stickyBtn) {
      stickyBtn.disabled = false;
      stickyBtn.textContent = "Thêm vào giỏ hàng";
    }
  }

  window.updateAddToCartButton = updateAddToCartButton;

  function renderColor(index) {
    const color = window.productDetailState.colors[index];
    if (!color) {
      return;
    }

    window.productDetailState.selectedColorIndex = index;
    window.productDetailState.selectedVariantId = null;
    const productStatus = window.productDetailState.productStatus;
    const colorSoldOut = Boolean(color.soldOut) || productStatus === "OUT_OF_STOCK";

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

    if (viewSwitch) {
      const hasCustomModel = Boolean((viewSwitch.dataset.modelUrl || payload.model3dUrl || "").trim());
      viewSwitch.hidden = !hasCustomModel && String(color.id) !== viewSwitch.dataset.colorId;
    }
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

  document.addEventListener("DOMContentLoaded", () => {
    document.querySelectorAll(".color-option[data-color-index]").forEach((button) => {
      button.addEventListener("click", () => renderColor(Number(button.dataset.colorIndex)));
    });

    document.getElementById("add-to-cart-button")?.addEventListener("click", () => {
      if (typeof window.addToCart === "function") {
        window.addToCart();
      }
    });

    document.getElementById("mobile-sticky-add-to-cart")?.addEventListener("click", () => {
      if (typeof window.addToCart === "function") {
        window.addToCart();
      }
    });

    const inlineAddBtn = document.getElementById("add-to-cart-button");
    if (inlineAddBtn) {
      const updateStickyCtaVisibility = () => {
        if (window.innerWidth > 960) {
          document.body.classList.remove("pdp-sticky-cta-visible");
          return;
        }
        const rect = inlineAddBtn.getBoundingClientRect();
        // Nike.com pattern: show sticky CTA only while inline CTA is still below the viewport;
        // hide once the user reaches the inline CTA, reviews, recommendations, or footer.
        const shouldShow = rect.top > window.innerHeight;
        document.body.classList.toggle("pdp-sticky-cta-visible", shouldShow);
      };
      updateStickyCtaVisibility();
      window.addEventListener("scroll", updateStickyCtaVisibility, { passive: true });
      window.addEventListener("resize", updateStickyCtaVisibility, { passive: true });
    }

    document.getElementById("prev-image-button")?.addEventListener("click", () => {
      setActiveImage(window.productDetailState.selectedImageIndex - 1);
    });
    document.getElementById("next-image-button")?.addEventListener("click", () => {
      setActiveImage(window.productDetailState.selectedImageIndex + 1);
    });

    // Zoom modal
    const zoomModal = document.getElementById("pdp-zoom-modal");
    const zoomImg = document.getElementById("pdp-zoom-image");
    const openZoom = () => {
      const cur = document.getElementById("currentImage");
      if (!zoomModal || !zoomImg || !cur) return;
      zoomImg.src = cur.src;
      zoomImg.alt = cur.alt || defaultProductName;
      zoomModal.hidden = false;
    };
    document.getElementById("open-zoom-button")?.addEventListener("click", (e) => {
      e.stopPropagation();
      openZoom();
    });
    document.getElementById("currentImage")?.addEventListener("click", openZoom);
    document.getElementById("close-zoom-button")?.addEventListener("click", () => {
      if (zoomModal) zoomModal.hidden = true;
    });
    zoomModal?.addEventListener("click", (e) => {
      if (e.target === zoomModal) zoomModal.hidden = true;
    });

    // Size Guide modal
    const sizeGuideModal = document.getElementById("pdp-size-guide-modal");
    document.querySelectorAll(".size-guide-btn").forEach((btn) => {
      btn.addEventListener("click", () => {
        if (sizeGuideModal) sizeGuideModal.hidden = false;
      });
    });
    document.getElementById("close-size-guide-button")?.addEventListener("click", () => {
      if (sizeGuideModal) sizeGuideModal.hidden = true;
    });
    sizeGuideModal?.addEventListener("click", (e) => {
      if (e.target === sizeGuideModal) sizeGuideModal.hidden = true;
    });

    document.addEventListener("keydown", (e) => {
      if (e.key === "Escape") {
        if (zoomModal && !zoomModal.hidden) zoomModal.hidden = true;
        if (sizeGuideModal && !sizeGuideModal.hidden) sizeGuideModal.hidden = true;
      }
    });

    function bindAccordionToggle(toggleId, panelId) {
      const toggle = document.getElementById(toggleId);
      const panel = document.getElementById(panelId);
      if (!toggle || !panel) return;
      toggle.addEventListener("click", () => {
        const expanded = toggle.getAttribute("aria-expanded") === "true";
        toggle.setAttribute("aria-expanded", expanded ? "false" : "true");
        panel.hidden = expanded;
      });
    }

    bindAccordionToggle("delivery-returns-toggle", "delivery-returns-panel");
    bindAccordionToggle("reviews-toggle", "reviews-panel");
    bindAccordionToggle("tech-specs-toggle", "tech-specs-panel");

    function bindCarouselScroll(wrapperId, prevBtnId, nextBtnId) {
      const wrapper = document.getElementById(wrapperId);
      const prevBtn = document.getElementById(prevBtnId);
      const nextBtn = document.getElementById(nextBtnId);
      if (!wrapper) return;
      const step = () => Math.max(300, Math.round(wrapper.clientWidth * 0.75));
      prevBtn?.addEventListener("click", () => {
        wrapper.scrollBy({ left: -step(), behavior: "smooth" });
      });
      nextBtn?.addEventListener("click", () => {
        wrapper.scrollBy({ left: step(), behavior: "smooth" });
      });
    }

    bindCarouselScroll("wearingCarouselWrapper", "wearingPrevBtn", "wearingNextBtn");
    bindCarouselScroll("relatedCarouselWrapper", "relatedPrevBtn", "relatedNextBtn");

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
