// Mobile Navigation Utility
// Handles mobile menu sidebar functionality

const MOBILE_NAV_BREAKPOINT = 1180;

document.addEventListener("DOMContentLoaded", function () {
  initializeMobileNav();
});

function initializeMobileNav() {
  const mobileMenuBtn = document.querySelector(".mobile-menu-btn");
  const mobileMenuOverlay = document.getElementById("mobileMenuOverlay");
  const mobileMenuContent = document.querySelector(".mobile-menu-content") || mobileMenuOverlay;
  const toggleButtons = document.querySelectorAll("[data-mobile-menu-toggle]");
  const mobileSearchBtn = document.querySelector(".mobile-search-btn");
  const globalSearchForm = document.getElementById("globalSearchForm");
  const body = document.body;

  if (!mobileMenuBtn || !mobileMenuOverlay) {
    return;
  }

  const mobileMenuBackdrop = document.getElementById("mobileMenuBackdrop");
  if (mobileMenuBackdrop && mobileMenuBackdrop.parentElement !== body) {
    body.appendChild(mobileMenuBackdrop);
  }
  if (mobileMenuOverlay.parentElement !== body) {
    body.appendChild(mobileMenuOverlay);
  }
  const mobileMenuBtnPlaceholder = document.createComment("mobile-menu-btn-placeholder");

  const mobileMenuLinks = mobileMenuOverlay.querySelectorAll("a[href]");

  function handleEscapeKey(event) {
    if (event.key === "Escape") {
      closeMobileMenu();
    }
  }

  function handleClickOutside(event) {
    if (!mobileMenuOverlay.contains(event.target) && !mobileMenuBtn.contains(event.target)) {
      closeMobileMenu();
    }
  }

  function preventBodyScroll() {
    document.documentElement.classList.add("mobile-menu-scroll-lock");
  }

  function restoreBodyScroll() {
    document.documentElement.classList.remove("mobile-menu-scroll-lock");
  }

  
    const mobileAccountToggle = document.getElementById("mobileAccountToggle");
    const mobileSubBack = document.getElementById("mobileSubBack");
    const mobilePanelsWrapper = document.getElementById("mobilePanelsWrapper");

    mobileAccountToggle?.addEventListener("click", function (e) {
      e.stopPropagation();
      mobilePanelsWrapper?.classList.add("show-account");
    });

    mobileSubBack?.addEventListener("click", function (e) {
      e.stopPropagation();
      mobilePanelsWrapper?.classList.remove("show-account");
    });

  function openMobileMenu() {
    if (window.innerWidth > MOBILE_NAV_BREAKPOINT) {
      return;
    }

    if (mobileMenuBtn.parentNode && mobileMenuBtn.parentNode !== body) {
      mobileMenuBtn.parentNode.insertBefore(mobileMenuBtnPlaceholder, mobileMenuBtn);
      body.appendChild(mobileMenuBtn);
    }
    mobileMenuOverlay.classList.add("active");
    mobileMenuBtn.classList.add("active");
    body.classList.add("menu-open");
    toggleButtons.forEach(function (button) {
      button.setAttribute("aria-expanded", "true");
    });
    preventBodyScroll();

    document.addEventListener("keydown", handleEscapeKey);
    setTimeout(function () {
      document.addEventListener("click", handleClickOutside);
    }, 100);
  }

  function closeMobileMenu() {
    const mobilePanelsWrapper = document.getElementById("mobilePanelsWrapper");
    mobilePanelsWrapper?.classList.remove("show-account");
    const wasOpen = mobileMenuOverlay.classList.contains("active");

    mobileMenuOverlay.classList.remove("active");
    mobileMenuBtn.classList.remove("active");
    if (mobileMenuBtnPlaceholder.parentNode) {
      mobileMenuBtnPlaceholder.parentNode.replaceChild(mobileMenuBtn, mobileMenuBtnPlaceholder);
    }
    body.classList.remove("menu-open");
    toggleButtons.forEach(function (button) {
      button.setAttribute("aria-expanded", "false");
    });

    document.removeEventListener("keydown", handleEscapeKey);
    document.removeEventListener("click", handleClickOutside);

    if (wasOpen) {
      restoreBodyScroll();
    }
  }

  window.toggleMobileMenu = function () {
    const isOpen = mobileMenuOverlay.classList.contains("active");
    if (isOpen) {
      closeMobileMenu();
    } else {
      openMobileMenu();
    }
  };

  toggleButtons.forEach(function (button) {
    button.addEventListener("click", function (event) {
      event.preventDefault();
      event.stopPropagation();
      window.toggleMobileMenu();
    });
  });

  if (mobileSearchBtn) {
    mobileSearchBtn.addEventListener("click", (event) => {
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
  }

  mobileMenuLinks.forEach(function (link) {
    link.addEventListener("click", function (event) {
      const href = (link.getAttribute("href") || "").trim();

      if (!href || href === "#") {
        event.preventDefault();
        return;
      }

      window.setTimeout(function () {
        closeMobileMenu();
      }, 0);
    });
  });

  let resizeTimeout;
  window.addEventListener("resize", function () {
    clearTimeout(resizeTimeout);
    resizeTimeout = setTimeout(function () {
      if (window.innerWidth > MOBILE_NAV_BREAKPOINT) {
        closeMobileMenu();
      }
    }, 150);
  });

  document.addEventListener("openMobileMenu", openMobileMenu);
  document.addEventListener("closeMobileMenu", closeMobileMenu);
}

// Export functions for external use
window.openMobileMenu = function () {
  document.dispatchEvent(new CustomEvent("openMobileMenu"));
};

window.closeMobileMenu = function () {
  document.dispatchEvent(new CustomEvent("closeMobileMenu"));
};
