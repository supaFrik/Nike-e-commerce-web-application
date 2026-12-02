// Mobile Navigation Utility — Nike Official 3-Level Drill-Down Drawer
const MOBILE_NAV_BREAKPOINT = 1180;

document.addEventListener("DOMContentLoaded", () => {
  initializeMobileNav();
});

function initializeMobileNav() {
  const mobileMenuBtn = document.querySelector(".mobile-menu-btn");
  const mobileMenuOverlay = document.getElementById("mobileMenuOverlay");
  const mobileMenuBackdrop = document.getElementById("mobileMenuBackdrop");
  const mobileDrawerBack = document.getElementById("mobileDrawerBack");
  const mobileDrawerBackLabel = document.getElementById("mobileDrawerBackLabel");
  const toggleButtons = document.querySelectorAll("[data-mobile-menu-toggle]");
  const mobileSearchBtn = document.querySelector(".mobile-search-btn");
  const globalSearchForm = document.getElementById("globalSearchForm");
  const body = document.body;

  if (!mobileMenuBtn || !mobileMenuOverlay) {
    return;
  }

  if (mobileMenuBackdrop && mobileMenuBackdrop.parentElement !== body) {
    body.appendChild(mobileMenuBackdrop);
  }
  if (mobileMenuOverlay.parentElement !== body) {
    body.appendChild(mobileMenuOverlay);
  }

  const panelsById = new Map();
  mobileMenuOverlay.querySelectorAll("[data-panel-id]").forEach((panel) => {
    panelsById.set(panel.dataset.panelId, panel);
  });

  const panelHistory = ["main"];

  const syncDrawerPanels = () => {
    const activeId = panelHistory[panelHistory.length - 1];
    const behindSet = new Set(panelHistory.slice(0, -1));

    panelsById.forEach((panel, id) => {
      panel.classList.toggle("is-active", id === activeId);
      panel.classList.toggle("is-behind", behindSet.has(id));
      panel.setAttribute("aria-hidden", id === activeId ? "false" : "true");
      if (id === activeId) {
        panel.scrollTop = 0;
      }
    });

    if (mobileDrawerBack && mobileDrawerBackLabel) {
      if (panelHistory.length > 1) {
        const parentId = panelHistory[panelHistory.length - 2];
        const parentPanel = panelsById.get(parentId);
        const parentTitle = parentPanel?.dataset?.panelTitle || "Tất cả";
        mobileDrawerBackLabel.textContent = parentTitle;
        mobileDrawerBack.hidden = false;
      } else {
        mobileDrawerBack.hidden = true;
      }
    }
  };

  const pushPanel = (targetId) => {
    if (!targetId || !panelsById.has(targetId) || panelHistory[panelHistory.length - 1] === targetId) {
      return;
    }
    panelHistory.push(targetId);
    syncDrawerPanels();
  };

  const popPanel = () => {
    if (panelHistory.length <= 1) {
      return;
    }
    panelHistory.pop();
    syncDrawerPanels();
  };

  const resetDrawerPanels = () => {
    panelHistory.length = 0;
    panelHistory.push("main");
    syncDrawerPanels();
  };

  const handleEscapeKey = (event) => {
    if (event.key === "Escape") {
      closeMobileMenu();
    }
  };

  const handleClickOutside = (event) => {
    if (!mobileMenuOverlay.contains(event.target) && !mobileMenuBtn.contains(event.target)) {
      closeMobileMenu();
    }
  };

  function openMobileMenu() {
    if (window.innerWidth > MOBILE_NAV_BREAKPOINT) {
      return;
    }

    resetDrawerPanels();
    mobileMenuOverlay.classList.add("active");
    mobileMenuBtn.classList.add("active");
    body.classList.add("menu-open");
    document.documentElement.classList.add("mobile-menu-scroll-lock");
    toggleButtons.forEach((btn) => btn.setAttribute("aria-expanded", "true"));

    document.addEventListener("keydown", handleEscapeKey);
    window.setTimeout(() => {
      document.addEventListener("click", handleClickOutside);
    }, 60);
  }

  function closeMobileMenu() {
    const wasOpen = mobileMenuOverlay.classList.contains("active");
    mobileMenuOverlay.classList.remove("active");
    mobileMenuBtn.classList.remove("active");
    body.classList.remove("menu-open");
    toggleButtons.forEach((btn) => btn.setAttribute("aria-expanded", "false"));

    document.removeEventListener("keydown", handleEscapeKey);
    document.removeEventListener("click", handleClickOutside);

    if (wasOpen) {
      document.documentElement.classList.remove("mobile-menu-scroll-lock");
      window.setTimeout(resetDrawerPanels, 280);
    }
  }

  window.toggleMobileMenu = () => {
    if (mobileMenuOverlay.classList.contains("active")) {
      closeMobileMenu();
    } else {
      openMobileMenu();
    }
  };

  toggleButtons.forEach((button) => {
    button.addEventListener("click", (event) => {
      event.preventDefault();
      event.stopPropagation();
      window.toggleMobileMenu();
    });
  });

  mobileDrawerBack?.addEventListener("click", (event) => {
    event.stopPropagation();
    popPanel();
  });

  mobileMenuOverlay.addEventListener("click", (event) => {
    const trigger = event.target.closest("[data-drawer-push]");
    if (trigger) {
      event.preventDefault();
      event.stopPropagation();
      pushPanel(trigger.dataset.drawerPush);
    }
  });

  mobileMenuOverlay.querySelectorAll("a[href]").forEach((link) => {
    link.addEventListener("click", (event) => {
      const href = (link.getAttribute("href") || "").trim();
      if (!href || href === "#") {
        event.preventDefault();
        return;
      }
      window.setTimeout(closeMobileMenu, 0);
    });
  });

  mobileSearchBtn?.addEventListener("click", (event) => {
    event.preventDefault();
    closeMobileMenu();

    const searchInput = globalSearchForm?.querySelector('input[name="q"]');
    if (searchInput && searchInput.offsetParent !== null) {
      searchInput.focus();
      searchInput.scrollIntoView({ block: "nearest", inline: "nearest" });
      return;
    }

    const baseEnv = window.APP_CTX ?? document.getElementById("appRuntime")?.dataset?.appCtx ?? "";
    window.location.href = `${baseEnv}/search`;
  });

  let resizeTimeout = null;
  window.addEventListener("resize", () => {
    window.clearTimeout(resizeTimeout);
    resizeTimeout = window.setTimeout(() => {
      if (window.innerWidth > MOBILE_NAV_BREAKPOINT) {
        closeMobileMenu();
      }
    }, 150);
  });

  document.addEventListener("openMobileMenu", openMobileMenu);
  document.addEventListener("closeMobileMenu", closeMobileMenu);
  syncDrawerPanels();
}

window.openMobileMenu = () => {
  document.dispatchEvent(new CustomEvent("openMobileMenu"));
};

window.closeMobileMenu = () => {
  document.dispatchEvent(new CustomEvent("closeMobileMenu"));
};
