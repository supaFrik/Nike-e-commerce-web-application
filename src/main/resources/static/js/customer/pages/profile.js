(function () {
  "use strict";

  const body = document.body;
  if (!body || !body.classList.contains("nike-profile-page")) return;

  const userId = body.dataset.userId || "guest";
  const env = body.dataset.env || "";
  const INTERESTS_KEY = "nike_member_interests_" + userId;
  const READ_INBOX_KEY = "nike_member_inbox_read_" + userId;

  const INTEREST_CATALOG = [
    { id: "running", name: "Chạy bộ", cat: "sports", catLabel: "Thể thao" },
    { id: "football", name: "Bóng đá", cat: "sports", catLabel: "Thể thao" },
    { id: "basketball", name: "Bóng rổ", cat: "sports", catLabel: "Thể thao" },
    { id: "training", name: "Gym & Training", cat: "sports", catLabel: "Thể thao" },
    { id: "af1", name: "Air Force 1", cat: "products", catLabel: "Sản phẩm" },
    { id: "jordan", name: "Air Jordan", cat: "products", catLabel: "Sản phẩm" },
    { id: "pegasus", name: "Nike Pegasus", cat: "products", catLabel: "Sản phẩm" },
    { id: "dunk", name: "Nike Dunk", cat: "products", catLabel: "Sản phẩm" },
    { id: "lakers", name: "LA Lakers", cat: "teams", catLabel: "Đội tuyển" },
    { id: "barca", name: "FC Barcelona", cat: "teams", catLabel: "Đội tuyển" },
    { id: "lebron", name: "LeBron James", cat: "athletes", catLabel: "Vận động viên" },
    { id: "mbappe", name: "Kylian Mbappé", cat: "athletes", catLabel: "Vận động viên" },
    { id: "hcm", name: "TP. Hồ Chí Minh", cat: "cities", catLabel: "Thành phố" },
    { id: "hanoi", name: "Hà Nội", cat: "cities", catLabel: "Thành phố" },
  ];

  // ---------------------------------------------------------------------------
  // 1. Sub-nav Tab Switching (URL-synced)
  // ---------------------------------------------------------------------------
  function activateTab(tabName, pushUrl) {
    document.querySelectorAll("[data-profile-tab]").forEach((el) => {
      const isMatch = el.dataset.profileTab === tabName;
      if (el.classList.contains("profile-subnav__link")) {
        el.classList.toggle("is-active", isMatch);
        el.setAttribute("aria-current", isMatch ? "page" : "false");
      }
    });
    document.querySelectorAll("[data-tab-panel]").forEach((panel) => {
      panel.classList.toggle("is-active", panel.dataset.tabPanel === tabName);
    });
    if (pushUrl && window.history && window.history.replaceState) {
      const url = new URL(window.location.href);
      url.searchParams.set("tab", tabName);
      window.history.replaceState({}, "", url.toString());
    }
  }

  document.querySelectorAll("[data-profile-tab]").forEach((link) => {
    link.addEventListener("click", (e) => {
      e.preventDefault();
      activateTab(link.dataset.profileTab, true);
    });
  });

  // ---------------------------------------------------------------------------
  // 2. Interests (Category Filter + Edit Modal persisted in localStorage)
  // ---------------------------------------------------------------------------
  function loadInterests() {
    try {
      const raw = localStorage.getItem(INTERESTS_KEY);
      if (raw) {
        const parsed = JSON.parse(raw);
        if (Array.isArray(parsed)) return parsed;
      }
    } catch (_) {}
    return ["running", "af1"];
  }

  let selectedInterests = loadInterests();
  let activeInterestCat = "all";

  function renderInterests() {
    const grid = document.getElementById("interestsGrid");
    if (!grid) return;

    const chosen = INTEREST_CATALOG.filter(
      (item) =>
        selectedInterests.includes(item.id) &&
        (activeInterestCat === "all" || item.cat === activeInterestCat)
    );

    const cardsHtml = chosen
      .map(
        (item) => `
      <div class="interest-card">
        <span class="interest-card__cat">${item.catLabel}</span>
        <span class="interest-card__name">${item.name}</span>
      </div>`
      )
      .join("");

    grid.innerHTML =
      cardsHtml +
      `<button type="button" class="interest-card interest-card--add" id="addInterestTileBtn">
        <span class="interest-card__plus" aria-hidden="true">+</span>
        <span class="interest-card__add-label">Thêm sở thích</span>
      </button>`;

    const addBtn = document.getElementById("addInterestTileBtn");
    if (addBtn) addBtn.addEventListener("click", openInterestsModal);
  }

  document.querySelectorAll("[data-interest-cat]").forEach((btn) => {
    btn.addEventListener("click", () => {
      activeInterestCat = btn.dataset.interestCat || "all";
      document.querySelectorAll("[data-interest-cat]").forEach((b) => {
        const active = b === btn;
        b.classList.toggle("is-active", active);
        b.setAttribute("aria-selected", active ? "true" : "false");
      });
      renderInterests();
    });
  });

  // Interests Modal
  const modal = document.getElementById("interestsModal");
  const modalOptions = document.getElementById("interestsModalOptions");
  let draftInterests = [];

  function openInterestsModal() {
    if (!modal || !modalOptions) return;
    draftInterests = [...selectedInterests];
    modalOptions.innerHTML = INTEREST_CATALOG.map((item) => {
      const sel = draftInterests.includes(item.id);
      return `<button type="button" class="interest-choice-pill ${sel ? "is-selected" : ""}" data-choice-id="${item.id}">${item.name}</button>`;
    }).join("");

    modalOptions.querySelectorAll("[data-choice-id]").forEach((pill) => {
      pill.addEventListener("click", () => {
        const id = pill.dataset.choiceId;
        if (draftInterests.includes(id)) {
          draftInterests = draftInterests.filter((x) => x !== id);
          pill.classList.remove("is-selected");
        } else {
          draftInterests.push(id);
          pill.classList.add("is-selected");
        }
      });
    });

    modal.hidden = false;
    modal.setAttribute("aria-hidden", "false");
  }

  function closeInterestsModal() {
    if (!modal) return;
    modal.hidden = true;
    modal.setAttribute("aria-hidden", "true");
  }

  document.getElementById("openInterestsModalBtn")?.addEventListener("click", openInterestsModal);
  document.getElementById("closeInterestsModalBtn")?.addEventListener("click", closeInterestsModal);
  document.getElementById("cancelInterestsBtn")?.addEventListener("click", closeInterestsModal);
  document.getElementById("saveInterestsBtn")?.addEventListener("click", () => {
    selectedInterests = [...draftInterests];
    try {
      localStorage.setItem(INTERESTS_KEY, JSON.stringify(selectedInterests));
    } catch (_) {}
    renderInterests();
    closeInterestsModal();
  });

  modal?.addEventListener("click", (e) => {
    if (e.target === modal) closeInterestsModal();
  });

  renderInterests();

  // ---------------------------------------------------------------------------
  // 3. Favourites Preview (Synced with localStorage NikeWishlist)
  // ---------------------------------------------------------------------------
  function renderFavouritesPreview() {
    const container = document.getElementById("profileFavouritesContainer");
    if (!container) return;

    let items = [];
    try {
      const raw =
        localStorage.getItem("nike_wishlist") ||
        localStorage.getItem("wishlist") ||
        "[]";
      const parsed = JSON.parse(raw);
      if (Array.isArray(parsed)) items = parsed.slice(0, 4);
    } catch (_) {}

    if (!items.length) {
      container.innerHTML = `
        <div class="profile-empty-state">
          <h3 class="profile-empty-state__title">Chưa có sản phẩm yêu thích</h3>
          <p class="profile-empty-state__desc">Lưu lại những đôi giày và trang phục bạn thích để dễ dàng mua sắm bất cứ lúc nào.</p>
          <a href="${env}/products/list" class="nike-pill-btn nike-pill-btn--dark">Khám phá sản phẩm</a>
        </div>`;
      return;
    }

    container.innerHTML = items
      .map((item) => {
        const href = item.id ? `${env}/product-detail?id=${item.id}` : `${env}/favourites`;
        const img = item.image || item.imageUrl || `${env}/images/member/member-home-carousel-1.jpg`;
        const name = item.name || "Sản phẩm Nike";
        const price = item.priceFormatted || item.price || "";
        return `
          <a href="${href}" class="profile-fav-card">
            <div class="profile-fav-card__img-wrap">
              <img src="${img}" alt="${name}" loading="lazy">
            </div>
            <h3 class="profile-fav-card__name">${name}</h3>
            <p class="profile-fav-card__price">${price}</p>
          </a>`;
      })
      .join("");
  }

  renderFavouritesPreview();

  // ---------------------------------------------------------------------------
  // 4. Member Benefits Carousel Controls
  // ---------------------------------------------------------------------------
  const benefitsTrack = document.getElementById("benefitsTrack");
  document.getElementById("benefitsPrevBtn")?.addEventListener("click", () => {
    benefitsTrack?.scrollBy({ left: -420, behavior: "smooth" });
  });
  document.getElementById("benefitsNextBtn")?.addEventListener("click", () => {
    benefitsTrack?.scrollBy({ left: 420, behavior: "smooth" });
  });

  // ---------------------------------------------------------------------------
  // 5. Inbox Filter & Mark-as-Read
  // ---------------------------------------------------------------------------
  function getReadIds() {
    try {
      const parsed = JSON.parse(localStorage.getItem(READ_INBOX_KEY) || "[]");
      return Array.isArray(parsed) ? parsed : [];
    } catch (_) {
      return [];
    }
  }

  const readIds = new Set(getReadIds());
  document.querySelectorAll(".inbox-card").forEach((card) => {
    if (readIds.has(card.dataset.msgId)) {
      card.classList.remove("is-unread");
      const btn = card.querySelector("[data-mark-read]");
      if (btn) btn.remove();
    }
  });

  document.querySelectorAll("[data-mark-read]").forEach((btn) => {
    btn.addEventListener("click", () => {
      const id = btn.dataset.markRead;
      readIds.add(id);
      try {
        localStorage.setItem(READ_INBOX_KEY, JSON.stringify([...readIds]));
      } catch (_) {}
      const card = btn.closest(".inbox-card");
      card?.classList.remove("is-unread");
      btn.remove();
    });
  });

  document.querySelectorAll("[data-inbox-filter]").forEach((pill) => {
    pill.addEventListener("click", () => {
      const mode = pill.dataset.inboxFilter;
      document.querySelectorAll("[data-inbox-filter]").forEach((p) => {
        p.classList.toggle("is-active", p === pill);
      });
      document.querySelectorAll(".inbox-card").forEach((card) => {
        card.style.display = mode === "unread" && !card.classList.contains("is-unread") ? "none" : "";
      });
    });
  });

  // ---------------------------------------------------------------------------
  // 6. Settings Sub-Panes & Real MySQL API Persistence
  // ---------------------------------------------------------------------------
  document.querySelectorAll("[data-settings-pane]").forEach((btn) => {
    btn.addEventListener("click", () => {
      const target = btn.dataset.settingsPane;
      document.querySelectorAll("[data-settings-pane]").forEach((b) => {
        b.classList.toggle("is-active", b === btn);
      });
      document.querySelectorAll("[data-settings-panel]").forEach((panel) => {
        panel.classList.toggle("is-active", panel.dataset.settingsPanel === target);
      });
    });
  });

  function getCsrfHeaders() {
    const headers = { "Content-Type": "application/json" };
    const token = document.querySelector('meta[name="_csrf"]')?.getAttribute("content");
    const header = document.querySelector('meta[name="_csrf_header"]')?.getAttribute("content");
    if (token && header) headers[header] = token;
    return headers;
  }

  function showFeedback(el, ok, msg) {
    if (!el) return;
    el.textContent = msg;
    el.classList.toggle("is-success", ok);
    el.classList.toggle("is-error", !ok);
  }

  async function submitProfileForm(url, payload, feedbackEl, onSuccess) {
    try {
      const res = await fetch(env + url, {
        method: "POST",
        headers: getCsrfHeaders(),
        body: JSON.stringify(payload),
      });
      const data = await res.json();
      if (res.ok && data.success) {
        showFeedback(feedbackEl, true, data.message || "Đã lưu thành công.");
        if (typeof onSuccess === "function") onSuccess(data);
      } else {
        showFeedback(feedbackEl, false, data.message || "Không thể cập nhật, vui lòng thử lại.");
      }
    } catch (_) {
      showFeedback(feedbackEl, false, "Lỗi kết nối máy chủ. Vui lòng thử lại.");
    }
  }

  document.getElementById("profileDetailsForm")?.addEventListener("submit", (e) => {
    e.preventDefault();
    const fd = new FormData(e.currentTarget);
    const fb = document.getElementById("detailsFeedback");
    submitProfileForm(
      "/api/profile/details",
      {
        firstName: fd.get("firstName"),
        lastName: fd.get("lastName"),
        dateOfBirth: fd.get("dateOfBirth"),
      },
      fb,
      (data) => {
        if (data.displayName) {
          const nameEl = document.getElementById("memberDisplayName");
          if (nameEl) nameEl.textContent = data.displayName;
        }
      }
    );
  });

  document.getElementById("profileAddressForm")?.addEventListener("submit", (e) => {
    e.preventDefault();
    const fd = new FormData(e.currentTarget);
    const fb = document.getElementById("addressFeedback");
    submitProfileForm(
      "/api/profile/address",
      {
        recipientName: fd.get("recipientName"),
        phone: fd.get("phone"),
        line1: fd.get("line1"),
        city: fd.get("city"),
        province: fd.get("province"),
        postalCode: fd.get("postalCode"),
      },
      fb
    );
  });

  document.getElementById("profilePasswordForm")?.addEventListener("submit", (e) => {
    e.preventDefault();
    const form = e.currentTarget;
    const fd = new FormData(form);
    const fb = document.getElementById("passwordFeedback");
    submitProfileForm(
      "/api/profile/password",
      {
        currentPassword: fd.get("currentPassword"),
        newPassword: fd.get("newPassword"),
        confirmPassword: fd.get("confirmPassword"),
      },
      fb,
      () => form.reset()
    );
  });
})();
