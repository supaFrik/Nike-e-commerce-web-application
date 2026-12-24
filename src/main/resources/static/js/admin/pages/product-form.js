(function () {
  const formType = document.body.dataset.formType || "add";
  const productId = document.body.dataset.productId || "";
  const state = {
    categories: [],
    colors: []
  };
  const sliderIndexByColor = {};
  const selectionState = {
    sizeColor: "",
    uploadColor: ""
  };
  const dragState = {
    colorName: "",
    fromIndex: -1
  };

  const colorList = document.getElementById("colorList");
  const sizeContainer = document.getElementById("sizeMap");
  const uploadPreview = document.getElementById("uploadPreview");
  const uploadColor = document.getElementById("uploadColor");
  const uploadDropzone = document.getElementById("uploadDropzone");
  const uploadDropzoneCopy = document.getElementById("uploadDropzoneCopy");
  const productImageInput = document.getElementById("productImageInput");
  const stockContainer = document.getElementById("variantStock");
  const colorInput = document.getElementById("colorInput");
  const addColorButton = document.getElementById("addColorButton");
  const sizeInput = document.getElementById("sizeInput");
  const sizeColor = document.getElementById("sizeColor");
  const addSizeButton = document.getElementById("addSizeButton");
  const saveLabel = document.getElementById("saveLabel");
  const saveButtons = Array.from(document.querySelectorAll("[data-save-mode]"));
  const formTitle = document.getElementById("formTitle");
  const formCopy = document.getElementById("formCopy");
  const imageFrame = document.getElementById("mainProductImage");
  const previewProductName = document.getElementById("previewProductName");
  const previewDescription = document.getElementById("previewDescription");
  const summaryCategory = document.getElementById("summaryCategory");
  const summaryPrice = document.getElementById("summaryPrice");
  const summaryColors = document.getElementById("summaryColors");
  const summaryVariants = document.getElementById("summaryVariants");
  const readinessPill = document.getElementById("readinessPill");
  const launchStatusBadge = document.getElementById("launchStatusBadge");
  const mobileReadinessText = document.getElementById("mobileReadinessText");
  const mobilePreviewState = document.getElementById("mobilePreviewState");
  const checklist = document.getElementById("launchChecklist");
  const stepMeter = document.getElementById("stepMeter");
  const productNameInput = document.getElementById("productName");
  const productDescriptionInput = document.getElementById("productDescription");
  const productSkuInput = document.getElementById("productSku");
  const productTypeInput = document.getElementById("productType");
  const productCategoryInput = document.getElementById("productCategory");
  const regularPriceInput = document.getElementById("regularPrice");
  const salePriceInput = document.getElementById("salePrice");
  const productStatusInput = document.getElementById("productStatus");
  const editStatusBadge = document.getElementById("editStatusBadge");
  const productModel3dUrlInput = document.getElementById("productModel3dUrl");
  const previewModel3dUrlLink = document.getElementById("previewModel3dUrlLink");
  const clearModel3dUrlButton = document.getElementById("clearModel3dUrlButton");
  const productModel3dHint = document.getElementById("productModel3dHint");

  const DEFAULT_MODEL_3D_HINT = "Chấp nhận URL http/https công khai kết thúc bằng .glb hoặc .gltf (hỗ trợ query string). Bỏ trống nếu sản phẩm không có mô hình 3D.";

  function isValidModel3dUrl(value) {
    const trimmed = String(value || "").trim();
    if (!trimmed) {
      return true;
    }
    if (trimmed.length > 1024) {
      return false;
    }
    try {
      const parsed = new URL(trimmed);
      if (parsed.protocol !== "http:" && parsed.protocol !== "https:") {
        return false;
      }
      if (!parsed.hostname) {
        return false;
      }
      const lowerPath = (parsed.pathname || "").toLowerCase();
      return lowerPath.endsWith(".glb") || lowerPath.endsWith(".gltf");
    } catch (error) {
      return false;
    }
  }

  function syncModel3dControls() {
    if (!productModel3dUrlInput) {
      return;
    }
    const raw = productModel3dUrlInput.value.trim();
    const valid = isValidModel3dUrl(raw);
    if (clearModel3dUrlButton) {
      clearModel3dUrlButton.hidden = !raw;
    }
    if (previewModel3dUrlLink) {
      previewModel3dUrlLink.hidden = !(raw && valid);
      previewModel3dUrlLink.href = raw && valid ? raw : "#";
    }
    productModel3dUrlInput.setAttribute("aria-invalid", raw && !valid ? "true" : "false");
    if (productModel3dHint) {
      productModel3dHint.textContent = raw && !valid
        ? "URL không hợp lệ: chỉ chấp nhận liên kết http/https công khai kết thúc bằng .glb hoặc .gltf."
        : DEFAULT_MODEL_3D_HINT;
      productModel3dHint.style.color = raw && !valid ? "var(--av2-status-danger)" : "var(--av2-ink-500)";
    }
  }

  function ctx() {
    if (window.AdminApi && typeof window.AdminApi.ctx === "function") {
      return window.AdminApi.ctx();
    }
    return (window.APP_CTX || "").replace(/\/$/, "");
  }

  function resolveImagePath(path) {
    if (!path) {
      return "";
    }
    if (window.NikeRuntime && typeof window.NikeRuntime.resolveImagePath === "function") {
      return window.NikeRuntime.resolveImagePath(path);
    }
    if (/^\/https?:/.test(path)) {
      return path.slice(1);
    }
    if (/^(blob:|data:|https?:)/.test(path)) {
      return path;
    }
    const base = ctx();
    return String(path).startsWith("/") ? `${base}${path}` : `${base}/${path}`;
  }

  function escapeHtml(val) {
    if (window.AdminApi && typeof window.AdminApi.escapeHtml === "function") {
      return window.AdminApi.escapeHtml(val);
    }
    return String(val ?? "")
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;")
      .replace(/"/g, "&quot;")
      .replace(/'/g, "&#39;");
  }

  function normalizeSlug(value) {
    return String(value || "")
      .trim()
      .toLowerCase()
      .replace(/[^a-z0-9]+/g, "-")
      .replace(/^-+|-+$/g, "");
  }

  function buildVariantSku(baseSku, color, size, index) {
    const skuRoot = (baseSku || productNameInput?.value || "nike-product")
      .trim()
      .toUpperCase()
      .replace(/[^A-Z0-9]+/g, "-");
    const safeColor = normalizeSlug(color).toUpperCase() || `COLOR${index + 1}`;
    const safeSize = String(size).trim().replace(/[^0-9A-Za-z]+/g, "");
    return `${skuRoot}-${safeColor}-${safeSize}`;
  }

  function buildClientKey(color, index) {
    const safeColor = normalizeSlug(color) || "color";
    return `${safeColor}-${Date.now()}-${index}-${Math.random().toString(36).slice(2, 8)}`;
  }

  function buildCsrfHeaders() {
    if (window.AdminApi && typeof window.AdminApi.csrfHeaders === "function") {
      return window.AdminApi.csrfHeaders();
    }
    const token = window.APP_CSRF?.token;
    const headerName = window.APP_CSRF?.headerName;
    return token && headerName ? { [headerName]: token } : {};
  }

  async function fetchJson(url) {
    const response = await fetch(url, { headers: { Accept: "application/json", ...buildCsrfHeaders() } });
    if (!response.ok) {
      throw new Error(`Request failed with status ${response.status}`);
    }
    return response.json();
  }

  function idleLabel(mode) {
    if (mode === "draft") {
      return "Lưu bản nháp";
    }
    return formType === "edit" ? "Cập nhật sản phẩm" : "Lưu sản phẩm";
  }

  function savingLabel(mode) {
    if (mode === "draft") {
      return "Đang lưu nháp...";
    }
    return formType === "edit" ? "Đang cập nhật..." : "Đang lưu...";
  }

  function syncActionLabels() {
    saveButtons.forEach((button) => {
      if (!button) {
        return;
      }
      const mode = button.dataset.saveMode || "publish";
      button.dataset.idleLabel = idleLabel(mode);
      button.textContent = button.dataset.idleLabel;
    });
  }

  function setSavingState(isSaving, activeButton = null) {
    document.body.classList.toggle("is-saving-product", isSaving);
    document.body.setAttribute("aria-busy", String(isSaving));
    saveButtons.forEach((button) => {
      if (!button) {
        return;
      }
      button.disabled = isSaving;
      button.classList.toggle("is-loading", isSaving && button === activeButton);
      button.setAttribute("aria-busy", String(isSaving && button === activeButton));
      const mode = button.dataset.saveMode || "publish";
      button.textContent = isSaving && button === activeButton
        ? savingLabel(mode)
        : (button.dataset.idleLabel || idleLabel(mode));
    });
  }

  function getColorState(colorName) {
    return state.colors.find((item) => item.colorName === colorName);
  }

  function colorNames() {
    return state.colors.map((color) => color.colorName);
  }

  function resolveSelectedColor(preferredValue) {
    const colors = colorNames();
    if (!colors.length) {
      return "";
    }
    if (preferredValue && colors.includes(preferredValue)) {
      return preferredValue;
    }
    return colors[0];
  }

  function setSelectedColors(sizeValue, uploadValue) {
    selectionState.sizeColor = resolveSelectedColor(sizeValue);
    selectionState.uploadColor = resolveSelectedColor(uploadValue);

    if (sizeColor) {
      sizeColor.value = selectionState.sizeColor;
    }
    if (uploadColor) {
      uploadColor.value = selectionState.uploadColor;
    }
  }

  function activeUploadColor() {
    if (selectionState.uploadColor && getColorState(selectionState.uploadColor)) {
      return selectionState.uploadColor;
    }
    if (uploadColor?.value && getColorState(uploadColor.value)) {
      return uploadColor.value;
    }
    return state.colors[0]?.colorName || "";
  }

  function normalizeImageOrder(color) {
    if (!color) {
      return;
    }
    color.images.forEach((image, index) => {
      image.orderIndex = index;
    });
  }

  function reorderColorImages(colorName, fromIndex, toIndex) {
    const color = getColorState(colorName);
    if (!color || fromIndex === toIndex) {
      return;
    }
    if (fromIndex < 0 || fromIndex >= color.images.length || toIndex < 0 || toIndex >= color.images.length) {
      return;
    }

    const [movedImage] = color.images.splice(fromIndex, 1);
    color.images.splice(toIndex, 0, movedImage);
    normalizeImageOrder(color);
    sliderIndexByColor[colorName] = toIndex;
  }

  function sortVariants(variants) {
    variants.sort((left, right) => {
      const leftValue = Number(left.size);
      const rightValue = Number(right.size);
      if (Number.isFinite(leftValue) && Number.isFinite(rightValue)) {
        return leftValue - rightValue;
      }
      return String(left.size).localeCompare(String(right.size));
    });
  }

  function totalVariantPairs() {
    return state.colors.reduce((sum, color) => sum + color.variants.length, 0);
  }

  function ensureMainImage(color) {
    if (!color || !color.images.length) {
      return;
    }
    if (!color.images.some((image) => image.isMainForColor)) {
      color.images[0].isMainForColor = true;
    }
  }

  function populateCategoryOptions(selectedCategoryId) {
    if (!productCategoryInput) {
      return;
    }

    productCategoryInput.innerHTML = state.categories
      .map((category) => {
        const selected = String(category.id) === String(selectedCategoryId ?? "");
        return `<option value="${escapeHtml(category.id)}" ${selected ? "selected" : ""}>${escapeHtml(category.name)}</option>`;
      })
      .join("");
  }

  function defaultImage() {
    return "";
  }

  function activeMainImage() {
    const activeColor = getColorState(activeUploadColor()) || state.colors[0];
    if (!activeColor || !activeColor.images.length) {
      return "";
    }
    return activeColor.images.find((image) => image.isMainForColor)?.path || activeColor.images[0].path;
  }

  function syncSelects() {
    const previousSizeColor = selectionState.sizeColor || sizeColor?.value;
    const previousUploadColor = selectionState.uploadColor || uploadColor?.value;

    if (sizeColor) {
      sizeColor.innerHTML = state.colors
        .map((color) => `<option value="${escapeHtml(color.colorName)}">${escapeHtml(color.colorName)}</option>`)
        .join("");
    }

    if (uploadColor) {
      uploadColor.innerHTML = state.colors
        .map((color) => `<option value="${escapeHtml(color.colorName)}">${escapeHtml(color.colorName)}</option>`)
        .join("");
    }

    setSelectedColors(previousSizeColor, previousUploadColor);
  }

  function setPreviewImage(imagePath, altText) {
    if (!imageFrame) {
      return;
    }
    const resolvedImage = resolveImagePath(imagePath || defaultImage());
    if (!resolvedImage) {
      imageFrame.removeAttribute("src");
      imageFrame.alt = altText || "Chưa có ảnh sản phẩm";
      imageFrame.classList.add("is-empty");
      return;
    }

    imageFrame.classList.remove("is-empty");
    imageFrame.src = resolvedImage;
    imageFrame.alt = altText || "Ảnh xem trước sản phẩm";
  }

  function updatePreview() {
    if (formTitle && formType === "edit" && productNameInput?.value.trim()) {
      formTitle.textContent = productNameInput.value.trim();
    }

    if (previewProductName) {
      previewProductName.textContent = productNameInput?.value.trim() || "Sản phẩm chưa có tên";
    }
    if (previewDescription) {
      previewDescription.textContent = productDescriptionInput?.value.trim() || "Chưa có mô tả sản phẩm.";
    }
    if (summaryCategory) {
      const selected = productCategoryInput?.selectedOptions?.[0]?.textContent;
      summaryCategory.textContent = selected || "Chưa chọn";
    }
    if (summaryPrice) {
      const formatMoney = window.AdminApi?.currency || window.NikeRuntime?.formatVnd || ((n) => `${n}₫`);
      summaryPrice.textContent = regularPriceInput?.value.trim()
        ? formatMoney(Number(regularPriceInput.value))
        : "Chưa nhập";
    }
    if (summaryColors) {
      summaryColors.textContent = `${state.colors.length} màu`;
    }
    if (summaryVariants) {
      const variants = totalVariantPairs();
      summaryVariants.textContent = `${variants} biến thể`;
    }

    const statusText = productStatusInput?.selectedOptions?.[0]?.textContent || "Nháp";
    const statusCode = productStatusInput?.value || statusText;
    const statusBadgeCls = window.AdminApi ? window.AdminApi.badgeClass(statusCode) : "av2-badge-neutral";
    if (launchStatusBadge) {
      launchStatusBadge.textContent = statusText;
      launchStatusBadge.className = `av2-badge ${statusBadgeCls}`;
    }
    if (mobilePreviewState) {
      mobilePreviewState.textContent = statusText;
    }
    if (editStatusBadge) {
      editStatusBadge.textContent = statusText;
      editStatusBadge.className = `av2-badge ${statusBadgeCls}`;
    }
  }

  function updateReadiness() {
    const checks = [
      Boolean(productNameInput?.value.trim() && productDescriptionInput?.value.trim()),
      Boolean(regularPriceInput?.value.trim()),
      state.colors.length > 0 && totalVariantPairs() > 0,
      Boolean(productCategoryInput?.value && productStatusInput?.value)
    ];

    if (checklist) {
      checklist.querySelectorAll(".checklist-item").forEach((item, index) => {
        const indicator = item.querySelector(".check-indicator");
        if (!indicator) {
          return;
        }
        indicator.classList.toggle("is-done", checks[index]);
      });
    }

    if (stepMeter) {
      stepMeter.querySelectorAll(".step-card").forEach((item, index) => {
        item.classList.toggle("is-ready", checks[index]);
      });
    }

    const readyCount = checks.filter(Boolean).length;
    if (readinessPill) {
      readinessPill.textContent = `${readyCount} / 4 sẵn sàng`;
      readinessPill.className = readyCount === 4 ? "av2-badge av2-badge-success" : "av2-badge av2-badge-neutral";
    }
    if (mobileReadinessText) {
      mobileReadinessText.textContent = `${readyCount} / 4 sẵn sàng`;
    }
  }

  function renderColors() {
    if (!colorList) {
      return;
    }

    colorList.innerHTML = state.colors.length
      ? state.colors.map((color) => `
          <span class="swatch av2-badge no-dot" style="padding:4px 8px; gap:6px; background:var(--av2-surface-subtle);">
            <span class="swatch-dot" style="display:inline-block; width:12px; height:12px; border-radius:50%; background-color:${escapeHtml(color.hexCode || '#111111')}; border:1px solid var(--av2-hairline-strong); flex-shrink:0;"></span>
            <span>${escapeHtml(color.colorName)}</span>
            <button class="swatch-remove" type="button" data-remove-color="${escapeHtml(color.colorName)}" aria-label="Remove ${escapeHtml(color.colorName)} colorway" style="border:none; background:transparent; color:var(--av2-ink-500); cursor:pointer; font-size:0.95rem; line-height:1; padding:0 2px;">&times;</button>
          </span>
        `).join("")
      : `<div style="font-size:0.78rem; color:var(--av2-ink-500);">Chưa có màu sắc nào.</div>`;
  }

  function renderSizes() {
    if (!sizeContainer) {
      return;
    }

    sizeContainer.innerHTML = state.colors.length
      ? `<div style="display:flex; flex-direction:column; gap:8px;">` + state.colors.map((color) => `
          <div class="inventory-item" style="display:flex; align-items:center; justify-content:space-between; flex-wrap:wrap; gap:8px; padding:10px 12px; border-radius:var(--av2-radius-control); border:1px solid var(--av2-hairline); background:var(--av2-surface-bezel);">
            <div style="display:flex; flex-direction:column; gap:2px;">
              <strong style="font-size:0.8125rem; color:var(--av2-ink-950);">${escapeHtml(color.colorName)}</strong>
              <span style="font-size:0.72rem; color:var(--av2-ink-500);">${color.variants.length} kích cỡ</span>
            </div>
            <div class="chip-row" style="display:flex; flex-wrap:wrap; gap:6px;">
              ${color.variants.length ? color.variants.map((variant) => `
                <span class="chip chip-with-action av2-badge no-dot" style="padding:3px 8px; gap:5px;">
                  <span>${escapeHtml(variant.size)}</span>
                  <button class="chip-remove" type="button" data-remove-size data-color="${escapeHtml(color.colorName)}" data-size="${escapeHtml(variant.size)}" aria-label="Remove size ${escapeHtml(variant.size)} from ${escapeHtml(color.colorName)}" style="border:none; background:transparent; color:var(--av2-ink-500); cursor:pointer; font-size:0.9rem; line-height:1; padding:0;">&times;</button>
                </span>
              `).join("") : `<span style="font-size:0.75rem; color:var(--av2-ink-500);">Chưa có size</span>`}
            </div>
          </div>
        `).join("") + `</div>`
      : `<div style="font-size:0.78rem; color:var(--av2-ink-500);">Thêm kích cỡ để tạo biến thể tồn kho.</div>`;
  }

  function renderUploads() {
    if (!uploadPreview) {
      return;
    }

    const color = getColorState(activeUploadColor());
    if (!color) {
      uploadPreview.innerHTML = `<div style="font-size:0.78rem; color:var(--av2-ink-500); padding:10px 12px; border-radius:var(--av2-radius-control); background:var(--av2-surface-subtle);">Hãy thêm màu sắc trước rồi mới tải ảnh lên.</div>`;
      return;
    }

    const images = color.images;
    if (!images.length) {
      uploadPreview.innerHTML = `
        <div class="media-card" style="padding:12px 14px; border-radius:var(--av2-radius-control); border:1px solid var(--av2-hairline); background:var(--av2-surface-bezel);">
          <div style="font-weight:600; font-size:0.8125rem; color:var(--av2-ink-950);">${escapeHtml(color.colorName)}</div>
          <div style="font-size:0.75rem; color:var(--av2-ink-500); margin-top:2px;">Màu này chưa có ảnh nào.</div>
        </div>
      `;
      return;
    }

    const activeIndex = Math.min(sliderIndexByColor[color.colorName] || 0, images.length - 1);
    const activeImage = images[activeIndex];
    const mainIndex = Math.max(images.findIndex((image) => image.isMainForColor), 0);

    uploadPreview.innerHTML = `
      <div class="media-card" style="padding:14px; border-radius:var(--av2-radius-card); border:1px solid var(--av2-hairline); background:var(--av2-surface-bezel); display:flex; flex-direction:column; gap:12px;">
        <div style="display:flex; align-items:center; justify-content:space-between; flex-wrap:wrap; gap:8px;">
          <div>
            <div style="font-weight:600; font-size:0.845rem; color:var(--av2-ink-950);">${escapeHtml(color.colorName)}</div>
            <div style="font-size:0.75rem; color:var(--av2-ink-500);">${images.length} ảnh đang gắn với màu này</div>
          </div>
          <div style="display:flex; align-items:center; flex-wrap:wrap; gap:6px;">
            <span class="av2-badge av2-badge-success">Ảnh chính #${mainIndex + 1}</span>
            <button class="av2-btn av2-btn-outline av2-btn-sm" type="button" data-set-main data-color="${escapeHtml(color.colorName)}" data-index="${activeIndex}">Đặt làm ảnh chính</button>
          </div>
        </div>

        <div class="upload-stage" style="position:relative; border-radius:var(--av2-radius-control); border:1px solid var(--av2-hairline); background:var(--av2-surface-core); height:220px; display:flex; align-items:center; justify-content:center; overflow:hidden;">
          <img src="${resolveImagePath(activeImage.path)}" alt="${escapeHtml(color.colorName)} preview" style="max-width:100%; max-height:100%; object-fit:contain;">
          <div class="upload-stage-actions" style="position:absolute; inset:0; display:flex; align-items:center; justify-content:space-between; padding:0 8px; pointer-events:none;">
            <button class="av2-btn av2-btn-outline av2-btn-sm" style="pointer-events:auto; width:28px; padding:0;" type="button" data-slider-action="prev" data-color="${escapeHtml(color.colorName)}" ${images.length <= 1 ? "disabled" : ""} aria-label="Ảnh trước">&#8249;</button>
            <button class="av2-btn av2-btn-outline av2-btn-sm" style="pointer-events:auto; width:28px; padding:0;" type="button" data-slider-action="next" data-color="${escapeHtml(color.colorName)}" ${images.length <= 1 ? "disabled" : ""} aria-label="Ảnh sau">&#8250;</button>
          </div>
        </div>

        <div class="upload-thumbs" style="display:flex; flex-wrap:wrap; gap:8px;">
          ${images.map((image, index) => `
            <div class="upload-thumb-card ${index === activeIndex ? "is-active" : ""}" draggable="true" data-drag-image data-color="${escapeHtml(color.colorName)}" data-index="${index}" style="position:relative; width:64px; height:64px; border-radius:var(--av2-radius-md); border:${index === activeIndex ? '2px solid var(--av2-primary)' : '1px solid var(--av2-hairline-strong)'}; background:var(--av2-surface-core); overflow:hidden;">
              <button class="upload-thumb ${index === activeIndex ? "is-active" : ""}" type="button" data-thumb-index="${index}" data-color="${escapeHtml(color.colorName)}" aria-label="${escapeHtml(color.colorName)} image ${index + 1}" style="width:100%; height:100%; padding:0; border:none; background:transparent; cursor:pointer;">
                <img src="${resolveImagePath(image.path)}" alt="${escapeHtml(color.colorName)} ${index + 1}" style="width:100%; height:100%; object-fit:cover;">
              </button>
              <button class="upload-thumb-remove" type="button" data-remove-image data-color="${escapeHtml(color.colorName)}" data-index="${index}" aria-label="Remove ${escapeHtml(color.colorName)} image ${index + 1}" style="position:absolute; top:2px; right:2px; width:18px; height:18px; border-radius:50%; border:none; background:var(--av2-primary); color:var(--av2-primary-fg); font-size:0.75rem; line-height:1; cursor:pointer; display:flex; align-items:center; justify-content:center;">&times;</button>
            </div>
          `).join("")}
        </div>
      </div>
    `;

    if (uploadDropzoneCopy) {
      uploadDropzoneCopy.textContent = `${images.length} ảnh cho màu ${color.colorName}. Ảnh chính: #${mainIndex + 1}.`;
    }
  }

  function renderStock() {
    if (!stockContainer) {
      return;
    }

    const rows = state.colors.flatMap((color) => color.variants.map((variant, index) => `
      <div class="inventory-item" style="display:flex; align-items:center; justify-content:space-between; flex-wrap:wrap; gap:10px; padding:10px 12px; border-radius:var(--av2-radius-control); border:1px solid var(--av2-hairline); background:var(--av2-surface-bezel);">
        <div style="min-width:0; flex:1 1 150px;">
          <div style="font-weight:600; font-size:0.8125rem; color:var(--av2-ink-950);">${escapeHtml(color.colorName)} / Size ${escapeHtml(variant.size)}</div>
          <div style="font-size:0.72rem; color:var(--av2-ink-500); font-family:var(--av2-font-mono); overflow:hidden; text-overflow:ellipsis; white-space:nowrap;">${escapeHtml(variant.sku || buildVariantSku(productSkuInput?.value, color.colorName, variant.size, index))}</div>
        </div>
        <div class="inventory-actions" style="display:flex; align-items:center; gap:8px;">
          <input
            class="av2-input"
            type="number"
            min="0"
            value="${variant.stock ?? 0}"
            data-stock-input
            data-color="${escapeHtml(color.colorName)}"
            data-size="${escapeHtml(variant.size)}"
            style="width:92px; font-family:var(--av2-font-mono);"
          >
          <button class="av2-btn av2-btn-outline av2-btn-sm" type="button" data-remove-size data-color="${escapeHtml(color.colorName)}" data-size="${escapeHtml(variant.size)}" style="color:var(--av2-status-danger);">Xóa</button>
        </div>
      </div>
    `));

    stockContainer.innerHTML = rows.length
      ? `<div style="display:flex; flex-direction:column; gap:8px;">${rows.join("")}</div>`
      : `<div style="font-size:0.78rem; color:var(--av2-ink-500);">Tồn kho biến thể sẽ xuất hiện khi đã có màu và kích cỡ.</div>`;
  }

  function refreshAll() {
    syncSelects();
    renderColors();
    renderSizes();
    renderUploads();
    renderStock();
    setPreviewImage(activeMainImage(), `${activeUploadColor() || "product"} main preview`);
    updatePreview();
    updateReadiness();
  }

  function handleUploadedFiles(fileList) {
    const color = getColorState(activeUploadColor());
    if (!color || !fileList?.length) {
      return;
    }

    const uploaded = Array.from(fileList)
      .filter((file) => file.type.startsWith("image/"))
      .map((file, index) => ({
        kind: "new",
        existingImageId: null,
        clientKey: buildClientKey(color.colorName, index),
        path: URL.createObjectURL(file),
        file,
        title: `${productNameInput?.value.trim() || "Product"} ${color.colorName} image ${color.images.length + index + 1}`,
        altText: `${productNameInput?.value.trim() || "Product"} ${color.colorName}`,
        orderIndex: color.images.length + index,
        isMainForColor: color.images.length === 0 && index === 0
      }));

    if (!uploaded.length) {
      return;
    }

    color.images.push(...uploaded);
    normalizeImageOrder(color);
    sliderIndexByColor[color.colorName] = color.images.length - uploaded.length;
    refreshAll();
    if (productImageInput) {
      productImageInput.value = "";
    }
  }

  function removeColor(colorName) {
    if (!window.confirm(`Xóa màu "${colorName}" cùng toàn bộ size, ảnh và tồn kho của màu này?`)) {
      return;
    }
    const currentSizeColor = sizeColor?.value || selectionState.sizeColor;
    const currentUploadColor = uploadColor?.value || selectionState.uploadColor;
    state.colors = state.colors.filter((color) => color.colorName !== colorName);
    delete sliderIndexByColor[colorName];
    selectionState.sizeColor = currentSizeColor === colorName ? "" : currentSizeColor;
    selectionState.uploadColor = currentUploadColor === colorName ? "" : currentUploadColor;
    refreshAll();
  }

  function removeSize(colorName, size) {
    if (!window.confirm(`Xóa size "${size}" khỏi màu "${colorName}"?`)) {
      return;
    }
    const color = getColorState(colorName);
    if (!color) {
      return;
    }
    color.variants = color.variants.filter((variant) => variant.size !== size);
    refreshAll();
  }

  function removeImage(colorName, index) {
    const color = getColorState(colorName);
    if (!color || index < 0 || index >= color.images.length) {
      return;
    }
    color.images.splice(index, 1);
    normalizeImageOrder(color);
    ensureMainImage(color);
    if ((sliderIndexByColor[colorName] || 0) >= color.images.length) {
      sliderIndexByColor[colorName] = Math.max(color.images.length - 1, 0);
    }
    refreshAll();
  }

  function buildProductRequest() {
    return {
      name: productNameInput?.value.trim() || "",
      description: productDescriptionInput?.value.trim() || "",
      type: productTypeInput?.value || "UNISEX",
      categoryId: Number(productCategoryInput?.value),
      productStatus: productStatusInput?.value || "ACTIVE",
      price: Number.parseFloat(regularPriceInput?.value.trim() || ""),
      salePrice: salePriceInput?.value.trim() ? Number.parseFloat(salePriceInput.value.trim()) : null,
      model3dUrl: productModel3dUrlInput?.value.trim() || null,
      colors: state.colors.map((color, colorIndex) => ({
        colorName: color.colorName,
        hexCode: color.hexCode || null,
        displayOrder: colorIndex,
        images: color.images.map((image, imageIndex) => ({
          existingImageId: image.kind === "existing" ? image.existingImageId : null,
          clientKey: image.kind === "new" ? image.clientKey : null,
          title: image.title || `${productNameInput?.value.trim() || "Product"} ${color.colorName} image ${imageIndex + 1}`,
          altText: image.altText || `${productNameInput?.value.trim() || "Product"} ${color.colorName}`,
          orderIndex: imageIndex,
          isMainForColor: Boolean(image.isMainForColor)
        })),
        variants: color.variants.map((variant, variantIndex) => ({
          sku: variant.sku || buildVariantSku(productSkuInput?.value, color.colorName, variant.size, variantIndex),
          size: variant.size,
          stock: Number(variant.stock) || 0,
          active: variant.active !== false
        }))
      }))
    };
  }

  function validateBeforeSubmit() {
    if (!productNameInput?.value.trim()) {
      throw new Error("Tên sản phẩm là bắt buộc.");
    }
    if (!productDescriptionInput?.value.trim()) {
      throw new Error("Mô tả sản phẩm là bắt buộc.");
    }
    if (!regularPriceInput?.value.trim()) {
      throw new Error("Giá gốc là bắt buộc.");
    }
    if (!productCategoryInput?.value) {
      throw new Error("Hãy chọn danh mục hợp lệ trước khi lưu.");
    }
    if (productModel3dUrlInput && !isValidModel3dUrl(productModel3dUrlInput.value)) {
      throw new Error("URL mô hình 3D phải là liên kết http/https công khai kết thúc bằng .glb hoặc .gltf.");
    }
    if (state.colors.length === 0) {
      throw new Error("Hãy thêm ít nhất một màu trước khi lưu.");
    }

    state.colors.forEach((color) => {
      if (!color.images.length) {
        throw new Error(`Màu ${color.colorName} phải có ít nhất một ảnh.`);
      }
      if (!color.variants.length) {
        throw new Error(`Màu ${color.colorName} phải có ít nhất một kích cỡ.`);
      }
      if (!color.images.some((image) => image.isMainForColor)) {
        throw new Error(`Hãy chọn một ảnh chính cho màu ${color.colorName}.`);
      }
    });
  }

  async function submitProduct(saveMode, activeButton = null) {
    const previousStatus = productStatusInput?.value;
    if (saveMode === "draft" && productStatusInput) {
      productStatusInput.value = "DRAFT";
      refreshAll();
    }
    validateBeforeSubmit();

    const formData = new FormData();
    formData.append("productData", new Blob([JSON.stringify(buildProductRequest())], { type: "application/json" }));

    state.colors.forEach((color) => {
      color.images
        .filter((image) => image.kind === "new" && image.file)
        .forEach((image) => {
          formData.append("files", image.file, image.file.name);
          formData.append("fileClientKeys", image.clientKey);
        });
    });

    const url = formType === "edit"
      ? `${ctx()}/admin/api/products/${productId}`
      : `${ctx()}/admin/api/products`;
    const method = formType === "edit" ? "PUT" : "POST";

    setSavingState(true, activeButton);
    try {
      const response = await fetch(url, {
        method,
        headers: buildCsrfHeaders(),
        body: formData
      });

      if (!response.ok) {
        let message = formType === "edit"
          ? "Không thể cập nhật sản phẩm."
          : "Không thể lưu sản phẩm.";
        try {
          const errorBody = await response.json();
          message = errorBody.message || errorBody.error || message;
        } catch (error) {
          // Keep generic fallback error.
        }
        throw new Error(message);
      }

      await response.json();
      window.location.href = `${ctx()}/admin/product/list`;
    } catch (error) {
      if (saveMode === "draft" && productStatusInput && previousStatus) {
        productStatusInput.value = previousStatus;
        refreshAll();
      }
      throw error;
    } finally {
      setSavingState(false, activeButton);
    }
  }

  function deriveBaseSku(product) {
    const firstColor = (product.colors || [])[0];
    const firstVariant = firstColor && (firstColor.variants || [])[0];
    const rawSku = firstVariant?.sku ? String(firstVariant.sku).trim() : "";
    if (!rawSku) return "";
    const safeColor = normalizeSlug(firstColor.colorName).toUpperCase();
    const safeSize = String(firstVariant.size || "").trim().replace(/[^0-9A-Za-z]+/g, "");
    const suffix = `-${safeColor}-${safeSize}`;
    if (safeColor && safeSize && rawSku.toUpperCase().endsWith(suffix.toUpperCase()) && rawSku.length > suffix.length) {
      return rawSku.slice(0, rawSku.length - suffix.length);
    }
    const sizeSuffix = `-${safeSize}`;
    if (safeSize && rawSku.toUpperCase().endsWith(sizeSuffix.toUpperCase()) && rawSku.length > sizeSuffix.length) {
      return rawSku.slice(0, rawSku.length - sizeSuffix.length);
    }
    return rawSku;
  }

  function hydrateForm(product) {
    if (productNameInput) {
      productNameInput.value = product.name || "";
    }
    if (productDescriptionInput) {
      productDescriptionInput.value = product.description || "";
    }
    if (productSkuInput) {
      productSkuInput.value = deriveBaseSku(product);
    }
    if (productTypeInput) {
      const targetType = product.type || "UNISEX";
      const hasOption = Array.from(productTypeInput.options).some((opt) => opt.value === targetType);
      if (targetType && !hasOption) {
        const dynamicOpt = document.createElement("option");
        dynamicOpt.value = targetType;
        dynamicOpt.textContent = targetType;
        productTypeInput.appendChild(dynamicOpt);
      }
      productTypeInput.value = targetType;
    }
    if (productStatusInput) {
      productStatusInput.value = product.productStatus || "ACTIVE";
    }
    if (regularPriceInput) {
      regularPriceInput.value = product.price ?? "";
    }
    if (salePriceInput) {
      salePriceInput.value = product.salePrice ?? "";
    }
    if (productModel3dUrlInput) {
      productModel3dUrlInput.value = product.model3dUrl || "";
      syncModel3dControls();
    }

    populateCategoryOptions(product.categoryId);
    state.colors = (product.colors || []).map((color) => ({
      colorName: color.colorName,
      hexCode: color.hexCode,
      displayOrder: color.displayOrder,
      images: (color.images || []).map((image) => ({
        kind: "existing",
        existingImageId: image.existingImageId,
        clientKey: null,
        path: image.path,
        file: null,
        title: image.title,
        altText: image.altText,
        orderIndex: image.orderIndex,
        isMainForColor: Boolean(image.isMainForColor)
      })).sort((left, right) => (left.orderIndex ?? 0) - (right.orderIndex ?? 0)),
      variants: (color.variants || []).map((variant) => ({
        sku: variant.sku,
        size: variant.size,
        stock: variant.stock ?? 0,
        active: variant.active !== false
      }))
    }));

    state.colors.forEach((color) => {
      sortVariants(color.variants);
      normalizeImageOrder(color);
      sliderIndexByColor[color.colorName] = 0;
    });

    if (formTitle) {
      formTitle.textContent = product.name || "Chỉnh sửa sản phẩm";
    }
    if (formCopy) {
      formCopy.textContent = "Xem dữ liệu hiện có, điều chỉnh tồn kho biến thể và lưu lại toàn bộ thay đổi.";
    }
  }

  async function bootstrap() {
    state.categories = await fetchJson(`${ctx()}/admin/api/products/form-options`);
    populateCategoryOptions();

    if (formType === "edit") {
      if (!productId) {
        throw new Error("Thiếu product id cho chế độ chỉnh sửa.");
      }
      const product = await fetchJson(`${ctx()}/admin/api/products/${productId}`);
      hydrateForm(product);
    } else {
      if (formCopy) {
        formCopy.textContent = "Nhập dữ liệu thật cho sản phẩm mới và thiết lập tồn kho theo từng biến thể.";
      }
      setPreviewImage(defaultImage(), "Ảnh xem trước sản phẩm");
    }

    refreshAll();
  }

  [productNameInput, productDescriptionInput, regularPriceInput, salePriceInput]
    .filter(Boolean)
    .forEach((field) => field.addEventListener("input", () => {
      if (formType === "add" && field === productNameInput && !(productSkuInput?.value || "").trim()) {
        state.colors.forEach((color) => {
          color.variants.forEach((variant, index) => {
            variant.sku = buildVariantSku("", color.colorName, variant.size, index);
          });
        });
      }
      refreshAll();
    }));

  if (productSkuInput) {
    productSkuInput.addEventListener("input", () => {
      const base = productSkuInput.value.trim();
      if (base || formType === "add") {
        state.colors.forEach((color) => {
          color.variants.forEach((variant, index) => {
            variant.sku = buildVariantSku(base, color.colorName, variant.size, index);
          });
        });
      }
      refreshAll();
    });
  }

  [productCategoryInput, productStatusInput, productTypeInput]
    .filter(Boolean)
    .forEach((field) => field.addEventListener("change", refreshAll));

  productModel3dUrlInput?.addEventListener("input", syncModel3dControls);
  clearModel3dUrlButton?.addEventListener("click", () => {
    if (!productModel3dUrlInput) {
      return;
    }
    productModel3dUrlInput.value = "";
    syncModel3dControls();
    productModel3dUrlInput.focus();
  });
  syncModel3dControls();

  saveButtons.forEach((button) => {
    button?.addEventListener("click", async (event) => {
      event.preventDefault();
      try {
        await submitProduct(button.dataset.saveMode || "publish", button);
      } catch (error) {
        if (window.AdminToast) {
          window.AdminToast.error(error.message || "Không thể lưu sản phẩm.");
        } else {
          alert(error.message || "Không thể lưu sản phẩm.");
        }
      }
    });
  });

  addColorButton?.addEventListener("click", () => {
    const value = colorInput?.value.trim();
    if (!value || getColorState(value)) {
      return;
    }
    state.colors.push({
      colorName: value,
      hexCode: document.getElementById("colorHexInput")?.value || "#111111",
      displayOrder: state.colors.length,
      images: [],
      variants: []
    });
    sliderIndexByColor[value] = 0;
    if (colorInput) {
      colorInput.value = "";
    }
    selectionState.sizeColor = value;
    selectionState.uploadColor = value;
    refreshAll();
  });

  colorList?.addEventListener("click", (event) => {
    const removeButton = event.target.closest("[data-remove-color]");
    if (!removeButton) {
      return;
    }
    removeColor(removeButton.dataset.removeColor);
  });

  addSizeButton?.addEventListener("click", () => {
    const color = getColorState(sizeColor?.value);
    const size = sizeInput?.value.trim();
    if (!color || !size) {
      return;
    }
    if (!color.variants.some((variant) => variant.size === size)) {
      color.variants.push({
        sku: buildVariantSku(productSkuInput?.value, color.colorName, size, color.variants.length),
        size,
        stock: 0,
        active: true
      });
      sortVariants(color.variants);
    }
    if (sizeInput) {
      sizeInput.value = "";
    }
    selectionState.sizeColor = color.colorName;
    refreshAll();
  });

  sizeContainer?.addEventListener("click", (event) => {
    const removeButton = event.target.closest("[data-remove-size]");
    if (!removeButton) {
      return;
    }
    removeSize(removeButton.dataset.color, removeButton.dataset.size);
  });

  sizeColor?.addEventListener("change", () => {
    selectionState.sizeColor = sizeColor.value;
  });

  uploadColor?.addEventListener("change", () => {
    selectionState.uploadColor = uploadColor.value;
    refreshAll();
  });

  uploadPreview?.addEventListener("click", (event) => {
    const thumb = event.target.closest("[data-thumb-index]");
    if (thumb) {
      sliderIndexByColor[thumb.dataset.color] = Number(thumb.dataset.thumbIndex);
      renderUploads();
      return;
    }

    const sliderButton = event.target.closest("[data-slider-action]");
    if (sliderButton) {
      const color = getColorState(sliderButton.dataset.color);
      if (!color) {
        return;
      }
      const current = sliderIndexByColor[color.colorName] || 0;
      sliderIndexByColor[color.colorName] = sliderButton.dataset.sliderAction === "next"
        ? (current + 1) % color.images.length
        : (current - 1 + color.images.length) % color.images.length;
      renderUploads();
      return;
    }

    const mainButton = event.target.closest("[data-set-main]");
    if (mainButton) {
      const color = getColorState(mainButton.dataset.color);
      if (!color) {
        return;
      }
      const index = Number(mainButton.dataset.index);
      color.images.forEach((image, imageIndex) => {
        image.isMainForColor = imageIndex === index;
      });
      refreshAll();
      return;
    }

    const removeButton = event.target.closest("[data-remove-image]");
    if (removeButton) {
      removeImage(removeButton.dataset.color, Number(removeButton.dataset.index));
    }
  });

  uploadPreview?.addEventListener("dragstart", (event) => {
    const thumbCard = event.target.closest("[data-drag-image]");
    if (!thumbCard) {
      return;
    }
    dragState.colorName = thumbCard.dataset.color || "";
    dragState.fromIndex = Number(thumbCard.dataset.index);
    if (event.dataTransfer) {
      event.dataTransfer.effectAllowed = "move";
      event.dataTransfer.setData("text/plain", `${dragState.colorName}:${dragState.fromIndex}`);
    }
    thumbCard.classList.add("is-dragging");
  });

  uploadPreview?.addEventListener("dragover", (event) => {
    const thumbCard = event.target.closest("[data-drag-image]");
    if (!thumbCard || dragState.fromIndex < 0 || thumbCard.dataset.color !== dragState.colorName) {
      return;
    }
    event.preventDefault();
    if (event.dataTransfer) {
      event.dataTransfer.dropEffect = "move";
    }
    const activeDrop = uploadPreview.querySelector(".upload-thumb-card.is-drop-target");
    if (activeDrop && activeDrop !== thumbCard) {
      activeDrop.classList.remove("is-drop-target");
    }
    thumbCard.classList.add("is-drop-target");
  });

  uploadPreview?.addEventListener("drop", (event) => {
    const thumbCard = event.target.closest("[data-drag-image]");
    if (!thumbCard || dragState.fromIndex < 0 || thumbCard.dataset.color !== dragState.colorName) {
      return;
    }
    event.preventDefault();
    const toIndex = Number(thumbCard.dataset.index);
    reorderColorImages(dragState.colorName, dragState.fromIndex, toIndex);
    dragState.colorName = "";
    dragState.fromIndex = -1;
    refreshAll();
  });

  uploadPreview?.addEventListener("dragend", () => {
    dragState.colorName = "";
    dragState.fromIndex = -1;
    uploadPreview.querySelectorAll(".upload-thumb-card").forEach((card) => {
      card.classList.remove("is-dragging", "is-drop-target");
    });
  });

  stockContainer?.addEventListener("input", (event) => {
    const input = event.target.closest("[data-stock-input]");
    if (!input) {
      return;
    }
    const color = getColorState(input.dataset.color);
    if (!color) {
      return;
    }
    const variant = color.variants.find((item) => item.size === input.dataset.size);
    if (variant) {
      variant.stock = Math.max(0, Number(input.value) || 0);
    }
  });

  stockContainer?.addEventListener("click", (event) => {
    const removeButton = event.target.closest("[data-remove-size]");
    if (!removeButton) {
      return;
    }
    removeSize(removeButton.dataset.color, removeButton.dataset.size);
  });

  if (uploadDropzone && productImageInput) {
    uploadDropzone.addEventListener("click", () => {
      if (activeUploadColor()) {
        productImageInput.click();
      }
    });
    uploadDropzone.addEventListener("keydown", (event) => {
      if ((event.key === "Enter" || event.key === " ") && activeUploadColor()) {
        event.preventDefault();
        productImageInput.click();
      }
    });
    ["dragenter", "dragover"].forEach((eventName) => {
      uploadDropzone.addEventListener(eventName, (event) => {
        event.preventDefault();
        if (activeUploadColor()) {
          uploadDropzone.classList.add("is-dragover");
        }
      });
    });
    ["dragleave", "dragend", "drop"].forEach((eventName) => {
      uploadDropzone.addEventListener(eventName, (event) => {
        event.preventDefault();
        uploadDropzone.classList.remove("is-dragover");
      });
    });
    uploadDropzone.addEventListener("drop", (event) => {
      if (activeUploadColor()) {
        handleUploadedFiles(event.dataTransfer.files);
      }
    });
    productImageInput.addEventListener("change", (event) => {
      handleUploadedFiles(event.target.files);
    });
  }

  if (saveLabel) {
    saveLabel.textContent = formType === "edit" ? "Cập nhật sản phẩm" : "Lưu sản phẩm";
  }

  syncActionLabels();

  bootstrap().catch((error) => {
    console.error("Failed to bootstrap product form", error);
    const isNotFound = /status 404/i.test(error?.message || "");
    if (editStatusBadge) {
      editStatusBadge.className = "av2-badge av2-badge-danger";
      editStatusBadge.textContent = isNotFound ? "Không tìm thấy" : "Lỗi tải dữ liệu";
    }
    if (formTitle && isNotFound) {
      formTitle.textContent = `Không tìm thấy sản phẩm #${productId}`;
    }
    if (formCopy) {
      formCopy.textContent = isNotFound
        ? "Sản phẩm không tồn tại hoặc đã bị xóa khỏi hệ thống."
        : (error.message || "Không thể tải dữ liệu sản phẩm.");
    }
    saveButtons.forEach((button) => {
      if (button) button.disabled = true;
    });
    if (window.AdminToast) {
      window.AdminToast.error(isNotFound ? `Sản phẩm #${productId} không tồn tại hoặc đã bị xóa.` : (error.message || "Không thể tải form sản phẩm."));
    }
  });
})();
