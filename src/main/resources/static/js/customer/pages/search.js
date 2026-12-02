(() => {
  const baseEnv = window.APP_CTX ?? "";
  const toggleBtn = document.getElementById("sortToggleBtn");
  const menu = document.getElementById("sortMenu");
  const hiddenInput = document.getElementById("sortHiddenInput");
  const searchInput = document.getElementById("liveSearchInput");
  const productGrid = document.getElementById("productGrid");
  const resultsCount = document.getElementById("resultsCount");
  const paginationContainer = document.getElementById("paginationContainer");
  const statusEl = document.getElementById("liveSearchStatus");
  const categoryLinks = Array.from(document.querySelectorAll(".category-link"));

  const initialParams = new URLSearchParams(window.location.search);
  let currentPage = Math.max(1, Number.parseInt(initialParams.get("page") ?? "1", 10) || 1);
  let currentSort = hiddenInput?.value || initialParams.get("sort") || "newest";
  let currentCategory = initialParams.get("category") ?? "";
  let abortCtrl = null;
  let debounceTimer = null;

  /**
   * Formats a numeric VND price with comma thousands separators.
   * @param {number|string|null|undefined} value
   * @returns {string}
   */
  const formatPrice = (value) => {
    if (value == null) return "";
    const numeric = Number(value);
    return Number.isFinite(numeric)
      ? numeric.toLocaleString("en-US", { maximumFractionDigits: 0 })
      : String(value);
  };

  /** @param {string} message */
  const setStatus = (message) => {
    if (statusEl) statusEl.textContent = message;
  };

  const clearStatus = () => setStatus("");

  /** @param {string|null|undefined} value */
  const escapeHtml = (value) =>
    String(value ?? "").replace(/[&<>"']/g, (char) => ({
      "&": "&amp;",
      "<": "&lt;",
      ">": "&gt;",
      '"': "&quot;",
      "'": "&#39;"
    })[char]);

  /** @param {string|null|undefined} imageUrl */
  const resolveImageUrl = (imageUrl) => {
    if (!imageUrl) return `${baseEnv}/images/products/default-product.avif`;
    if (imageUrl.startsWith("/http://") || imageUrl.startsWith("/https://")) return imageUrl.slice(1);
    if (imageUrl.startsWith("http://") || imageUrl.startsWith("https://")) return imageUrl;
    if (imageUrl.startsWith("uploads/products/")) return `${baseEnv}/${imageUrl}`;
    if (imageUrl.startsWith("/")) return `${baseEnv}${imageUrl}`;
    return `${baseEnv}/uploads/products/${imageUrl}`;
  };

  /**
   * Builds a compact windowed page token sequence (max ~7 numeric buttons + ellipses).
   * @param {number} page
   * @param {number} totalPages
   * @returns {(number|"...")[]}
   */
  const buildPageTokens = (page, totalPages) => {
    if (totalPages <= 7) {
      return Array.from({ length: totalPages }, (_, index) => index + 1);
    }
    const tokens = [1];
    const windowStart = Math.max(2, page - 1);
    const windowEnd = Math.min(totalPages - 1, page + 1);

    if (windowStart > 2) tokens.push("...");
    for (let i = windowStart; i <= windowEnd; i += 1) {
      tokens.push(i);
    }
    if (windowEnd < totalPages - 1) tokens.push("...");
    tokens.push(totalPages);
    return tokens;
  };

  /**
   * Builds a shareable /search URL for the given filter state.
   * @param {{ query: string, category: string, sort: string, page?: number }} state
   * @returns {string}
   */
  const buildSearchPageUrl = ({ query, category, sort, page }) => {
    const params = new URLSearchParams();
    if (query) params.set("q", query);
    if (category) params.set("category", category);
    if (sort && sort !== "newest") params.set("sort", sort);
    if (page && page > 1) params.set("page", String(page));
    const qs = params.toString();
    return `${baseEnv}/search${qs ? `?${qs}` : ""}`;
  };

  const syncCategoryLinks = (query) => {
    for (const link of categoryLinks) {
      const cat = link.dataset.category ?? "";
      link.classList.toggle("active", cat === currentCategory);
      link.setAttribute("href", buildSearchPageUrl({ query, category: cat, sort: currentSort }));
    }
  };

  const syncSortOptions = () => {
    if (!menu) return;
    for (const option of menu.querySelectorAll(".sort-option")) {
      option.classList.toggle("active", (option.dataset.sort ?? "newest") === currentSort);
    }
  };

  const buildSkeletonCard = () => `
    <div class="product-card skeleton-card" aria-hidden="true">
      <div class="product-image-wrapper"><div class="skeleton skeleton-media"></div></div>
      <div class="product-info">
        <div class="skeleton skeleton-text skeleton-badge"></div>
        <div class="skeleton skeleton-text skeleton-title"></div>
        <div class="skeleton skeleton-text skeleton-subtitle"></div>
        <div class="skeleton skeleton-text skeleton-price"></div>
      </div>
    </div>`;

  const renderSkeletonGrid = (count) => {
    if (!productGrid) return;
    const safeCount = Math.max(4, Math.min(count ?? 12, 24));
    productGrid.innerHTML = Array.from({ length: safeCount }, buildSkeletonCard).join("");
  };

  const buildProductCard = (product) => {
    const hasSale =
      Boolean(product?.hasSale) &&
      product.salePrice != null &&
      product.price != null &&
      Number(product.salePrice) > 0 &&
      Number(product.salePrice) < Number(product.price);
    const imageUrl = escapeHtml(resolveImageUrl(product?.imageUrl));
    const safeName = escapeHtml(product?.name ?? "Product");
    const safeCategory = escapeHtml(product?.categoryName ?? "");
    const priceHtml = hasSale
      ? `<span class="sale-price">${formatPrice(product.salePrice)}₫</span> <span class="old-price">${formatPrice(product.price)}₫</span>`
      : `${formatPrice(product?.price)}₫`;

    return `
      <a class="product-card" data-id="${escapeHtml(product?.id)}" href="${baseEnv}/product-detail?id=${encodeURIComponent(product?.id ?? "")}">
        <div class="product-image-wrapper">
          <img src="${imageUrl}" alt="${safeName}" class="product-image" loading="lazy" />
        </div>
        <div class="product-info">
          ${hasSale ? '<p class="product-badge">Giảm giá</p>' : ""}
          <h3 class="product-name">${safeName}</h3>
          <p class="product-category">${safeCategory}</p>
          <p class="product-price">${priceHtml}</p>
        </div>
      </a>`;
  };

  const renderPagination = (totalPages, page, query) => {
    if (!paginationContainer) return;
    if (totalPages <= 1) {
      paginationContainer.innerHTML = "";
      paginationContainer.style.display = "none";
      return;
    }

    const tokens = buildPageTokens(page, totalPages);
    const prevDisabled = page <= 1;
    const nextDisabled = page >= totalPages;

    const parts = [
      `<a href="${escapeHtml(buildSearchPageUrl({ query, category: currentCategory, sort: currentSort, page: Math.max(1, page - 1) }))}" data-page="${Math.max(1, page - 1)}" class="page-link page-nav${prevDisabled ? " is-disabled" : ""}" aria-label="Trang trước"${prevDisabled ? ' aria-disabled="true" tabindex="-1"' : ""}>&lsaquo;</a>`
    ];

    for (const token of tokens) {
      if (token === "...") {
        parts.push('<span class="page-ellipsis" aria-hidden="true">&hellip;</span>');
      } else {
        const href = escapeHtml(buildSearchPageUrl({ query, category: currentCategory, sort: currentSort, page: token }));
        const activeClass = token === page ? " active" : "";
        const ariaCurrent = token === page ? ' aria-current="page"' : "";
        parts.push(`<a href="${href}" data-page="${token}" class="page-link${activeClass}"${ariaCurrent}>${token}</a>`);
      }
    }

    parts.push(
      `<a href="${escapeHtml(buildSearchPageUrl({ query, category: currentCategory, sort: currentSort, page: Math.min(totalPages, page + 1) }))}" data-page="${Math.min(totalPages, page + 1)}" class="page-link page-nav${nextDisabled ? " is-disabled" : ""}" aria-label="Trang sau"${nextDisabled ? ' aria-disabled="true" tabindex="-1"' : ""}>&rsaquo;</a>`
    );

    paginationContainer.style.display = "flex";
    paginationContainer.innerHTML = parts.join("");
  };

  const updateUrl = (query) => {
    const nextUrl = buildSearchPageUrl({
      query,
      category: currentCategory,
      sort: currentSort,
      page: currentPage
    });
    window.history.replaceState(null, "", nextUrl);
  };

  /**
   * Executes a live product search via /api/v1/products/search with AbortController cancellation.
   * @returns {Promise<void>}
   */
  const performSearch = async () => {
    const query = searchInput?.value?.trim() ?? "";

    abortCtrl?.abort();
    const controller = new AbortController();
    abortCtrl = controller;

    setStatus("Đang tìm kiếm...");
    if (productGrid) {
      productGrid.classList.add("loading");
      productGrid.setAttribute("aria-busy", "true");
      renderSkeletonGrid(12);
    }
    if (paginationContainer) {
      paginationContainer.style.display = "none";
    }

    const params = new URLSearchParams();
    if (query) params.append("q", query);
    if (currentCategory) params.append("category", currentCategory);
    if (currentSort) params.append("sort", currentSort);
    params.append("page", String(currentPage));
    params.append("pageSize", "24");

    try {
      const response = await fetch(`${baseEnv}/api/v1/products/search?${params.toString()}`, {
        signal: controller.signal
      });
      if (!response.ok) {
        throw new Error(`HTTP ${response.status}`);
      }
      const data = await response.json();
      if (controller.signal.aborted) return;

      clearStatus();
      const items = Array.isArray(data?.items) ? data.items : [];
      const total = Number(data?.total ?? items.length);
      if (resultsCount) {
        resultsCount.textContent = total === 0 ? "Không có kết quả" : `Hiển thị ${total} kết quả`;
      }

      if (productGrid) {
        productGrid.innerHTML =
          items.length === 0
            ? '<div class="no-products">Không tìm thấy sản phẩm phù hợp với tìm kiếm của bạn.</div>'
            : items.map(buildProductCard).join("");
        productGrid.classList.remove("loading");
        productGrid.removeAttribute("aria-busy");
      }

      renderPagination(Number(data?.totalPages ?? 1), Number(data?.page ?? currentPage), query);
      syncCategoryLinks(query);
      syncSortOptions();
      updateUrl(query);
    } catch (error) {
      if (error?.name === "AbortError") return;
      setStatus("Không thể tải kết quả tìm kiếm. Vui lòng thử lại.");
      if (productGrid) {
        productGrid.classList.remove("loading");
        productGrid.removeAttribute("aria-busy");
      }
    }
  };

  const scheduleDebouncedSearch = () => {
    clearTimeout(debounceTimer);
    debounceTimer = window.setTimeout(() => {
      currentPage = 1;
      void performSearch();
    }, 350);
  };

  if (searchInput) {
    searchInput.addEventListener("input", scheduleDebouncedSearch);
    searchInput.addEventListener("keydown", (event) => {
      if (event.key === "Enter") {
        event.preventDefault();
        clearTimeout(debounceTimer);
        currentPage = 1;
        void performSearch();
      }
    });
    if (!searchInput.value.trim()) {
      searchInput.focus();
    }
  }

  paginationContainer?.addEventListener("click", (event) => {
    const link = event.target.closest("a.page-link");
    if (!link) return;
    event.preventDefault();
    if (link.getAttribute("aria-disabled") === "true") return;
    const pageValue = Number.parseInt(link.dataset.page ?? "", 10);
    if (!Number.isInteger(pageValue) || pageValue === currentPage) return;
    currentPage = pageValue;
    void performSearch();
    window.scrollTo({ top: 0, behavior: "smooth" });
  });

  for (const link of categoryLinks) {
    link.addEventListener("click", (event) => {
      event.preventDefault();
      const nextCategory = link.dataset.category ?? "";
      currentCategory = nextCategory;
      currentPage = 1;
      syncCategoryLinks(searchInput?.value?.trim() ?? "");
      void performSearch();
    });
  }

  const applySort = (value) => {
    currentSort = value || "newest";
    currentPage = 1;
    if (hiddenInput) {
      hiddenInput.value = currentSort;
    }
    syncSortOptions();
    void performSearch();
  };

  document.getElementById("closeSearchBtn")?.addEventListener("click", () => {
    const currentUrl = window.location.href.split("#")[0];
    const referrer = document.referrer;
    if (referrer && referrer.startsWith(window.location.origin) && !referrer.includes(currentUrl.split("?")[0])) {
      window.history.back();
    } else {
      window.location.href = `${baseEnv}/`;
    }
  });

  if (toggleBtn && menu) {
    const closeMenu = () => {
      menu.classList.remove("show");
      toggleBtn.setAttribute("aria-expanded", "false");
      toggleBtn.classList.remove("active");
    };

    const openMenu = () => {
      menu.classList.add("show");
      toggleBtn.setAttribute("aria-expanded", "true");
      toggleBtn.classList.add("active");
    };

    toggleBtn.addEventListener("click", (event) => {
      event.stopPropagation();
      if (menu.classList.contains("show")) closeMenu();
      else openMenu();
    });

    document.addEventListener("click", (event) => {
      if (!menu.contains(event.target) && !toggleBtn.contains(event.target)) {
        closeMenu();
      }
    });

    document.addEventListener("keydown", (event) => {
      if (event.key === "Escape") closeMenu();
    });

    for (const option of menu.querySelectorAll(".sort-option")) {
      option.addEventListener("click", () => {
        applySort(option.dataset.sort);
        closeMenu();
      });
    }
  }

  syncCategoryLinks(searchInput?.value?.trim() ?? "");
  syncSortOptions();
})();
