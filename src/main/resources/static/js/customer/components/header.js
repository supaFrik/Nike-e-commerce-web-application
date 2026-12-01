(function () {
  let lastScrollY = window.scrollY || window.pageYOffset || 0;
  let isHeaderHidden = false;
  let scrollTicking = false;
  const SCROLL_DELTA_THRESHOLD = 6;
  const TOP_THRESHOLD = 98;

  function syncHeaderOffset() {
    const header = document.getElementById("header");
    if (!header) return;

    if (header.classList.contains("header--hidden")) {
      document.documentElement.style.setProperty("--header-visible-offset", "0px");
      return;
    }

    const headerTop = header.querySelector(".header-top");
    const navbar = header.querySelector(".navbar");
    const isMobileTopHidden = window.innerWidth <= 768;
    const isScrolledPastTop = !isMobileTopHidden && window.scrollY >= 38;
    const headerTopHeight = headerTop && !isMobileTopHidden && !isScrolledPastTop ? headerTop.offsetHeight : 0;
    const navHeight = navbar ? navbar.offsetHeight : 60;
    const visibleHeaderHeight = headerTopHeight + navHeight;

    document.documentElement.style.setProperty("--header-top-height", (headerTop ? headerTop.offsetHeight : 0) + "px");
    document.documentElement.style.setProperty("--header-nav-height", navHeight + "px");
    document.documentElement.style.setProperty("--header-visible-offset", visibleHeaderHeight + "px");
  }

  function syncStickyState() {
    const header = document.getElementById("header");
    if (!header) {
      return;
    }

    header.classList.toggle("is-stuck", window.scrollY > 0);
  }

  function updateHeaderScroll() {
    const header = document.getElementById("header");
    if (!header) {
      scrollTicking = false;
      return;
    }

    const currentScrollY = Math.max(0, window.scrollY || window.pageYOffset || 0);
    const scrollDelta = currentScrollY - lastScrollY;

    // 1. Near the top of the page: always show header
    if (currentScrollY <= TOP_THRESHOLD) {
      if (isHeaderHidden) {
        isHeaderHidden = false;
        header.classList.remove("header--hidden");
        document.body.classList.remove("header-is-hidden");
      }
      syncHeaderOffset();
      lastScrollY = currentScrollY;
      scrollTicking = false;
      return;
    }

    // 2. Check if mega dropdown is open - don't hide if user is interacting with menu
    const megaDropdown = document.getElementById("megaDropdown");
    const isMegaActive = megaDropdown && megaDropdown.classList.contains("active");

    if (scrollDelta > SCROLL_DELTA_THRESHOLD && !isMegaActive) {
      // Scrolling DOWN -> Slide UP (hide)
      if (!isHeaderHidden) {
        isHeaderHidden = true;
        header.classList.add("header--hidden");
        document.body.classList.add("header-is-hidden");
        document.documentElement.style.setProperty("--header-visible-offset", "0px");
      }
    } else if (scrollDelta < -SCROLL_DELTA_THRESHOLD) {
      // Scrolling UP -> Slide DOWN (reveal)
      if (isHeaderHidden) {
        isHeaderHidden = false;
        header.classList.remove("header--hidden");
        document.body.classList.remove("header-is-hidden");
      }
      syncHeaderOffset();
    } else if (!isHeaderHidden) {
      syncHeaderOffset();
    }

    lastScrollY = currentScrollY;
    scrollTicking = false;
  }

  function bindGlobalSearchFallback() {
    const form = document.getElementById("globalSearchForm");
    if (!form) {
      return;
    }

    const submitButton = form.querySelector(".search-icon-btn");
    const input = document.getElementById("searchInput");

    if (submitButton) {
      submitButton.addEventListener("click", function () {
        window.setTimeout(function () {
          if (!document.hidden) {
            form.requestSubmit ? form.requestSubmit() : form.submit();
          }
        }, 50);
      });
    }

    if (input) {
      input.addEventListener("keydown", function (event) {
        if (event.key !== "Enter") {
          return;
        }
        window.setTimeout(function () {
          if (!document.hidden) {
            form.requestSubmit ? form.requestSubmit() : form.submit();
          }
        }, 50);
      });
    }
  }

  function bindMegaDropdown() {
    var navbar = document.querySelector(".navbar");
    var megaDropdown = document.getElementById("megaDropdown");
    var navItems = document.querySelectorAll(".nav-item[data-menu]");
    var panels = document.querySelectorAll(".mega-dropdown-panel");

    if (!navbar || !megaDropdown || navItems.length === 0) {
      return;
    }

    // Disable on small screens
    function isDesktop() {
      return window.innerWidth > 1180;
    }

    var hideTimer = null;
    var activeMenu = null;

    function showMenu(menu) {
      if (!isDesktop()) return;
      clearTimeout(hideTimer);
      if (activeMenu === menu) return;

      activeMenu = menu;

      // Highlight nav item
      navItems.forEach(function (item) {
        item.classList.toggle("is-hovered", item.getAttribute("data-menu") === menu);
      });

      // Show corresponding panel
      panels.forEach(function (panel) {
        panel.classList.toggle("active", panel.getAttribute("data-menu") === menu);
      });

      megaDropdown.classList.add("active");
    }

    function scheduleHide() {
      clearTimeout(hideTimer);
      hideTimer = setTimeout(function () {
        activeMenu = null;
        navItems.forEach(function (item) {
          item.classList.remove("is-hovered");
        });
        panels.forEach(function (panel) {
          panel.classList.remove("active");
        });
        megaDropdown.classList.remove("active");
      }, 150);
    }

    function cancelHide() {
      clearTimeout(hideTimer);
    }

    // Hover on nav items
    navItems.forEach(function (item) {
      item.addEventListener("mouseenter", function () {
        var menu = item.getAttribute("data-menu");
        showMenu(menu);
      });
    });

    // Keep open while hovering mega dropdown itself
    megaDropdown.addEventListener("mouseenter", cancelHide);
    megaDropdown.addEventListener("mouseleave", scheduleHide);

    // Leave the whole navbar area -> close
    navbar.addEventListener("mouseleave", scheduleHide);
    navbar.addEventListener("mouseenter", function (e) {
      // If re-entering navbar but not on a nav-item, keep current dropdown if coming from dropdown
      // The mouseenter on nav-item will handle switching; this just prevents immediate close
    });

    // Also handle nav-center mouseleave more precisely: only hide if not entering megaDropdown
    var navCenter = document.querySelector(".nav-center");
    if (navCenter) {
      navCenter.addEventListener("mouseleave", function (e) {
        // Check if moving into megaDropdown
        var related = e.relatedTarget;
        if (related && (megaDropdown.contains(related) || navbar.contains(related))) {
          // Still inside interaction area - check if over a nav item
          return;
        }
        scheduleHide();
      });
    }
  }

  function bindFooterGuides() {
    const btn = document.getElementById("footerGuidesBtn");
    const dropdown = btn ? btn.closest(".nike-footer__guides-dropdown") : null;
    if (!btn || !dropdown) return;

    btn.addEventListener("click", function (e) {
      e.stopPropagation();
      const isOpen = dropdown.classList.toggle("is-open");
      btn.setAttribute("aria-expanded", isOpen ? "true" : "false");
    });

    document.addEventListener("click", function (e) {
      if (!dropdown.contains(e.target)) {
        dropdown.classList.remove("is-open");
        btn.setAttribute("aria-expanded", "false");
      }
    });
  }

  function bindPageShowReload() {
    window.addEventListener("pageshow", function (event) {
      const navigation = performance.getEntriesByType && performance.getEntriesByType("navigation");
      const backForward = navigation && navigation.length > 0 && navigation[0].type === "back_forward";
      if (event.persisted || backForward) {
        window.location.reload();
      }
    });
  }

  function init() {
    syncHeaderOffset();
    syncStickyState();
    bindGlobalSearchFallback();
    bindMegaDropdown();
    bindPageShowReload();
    bindFooterGuides();

    window.addEventListener("load", syncHeaderOffset);
    window.addEventListener("resize", syncHeaderOffset, { passive: true });
    window.addEventListener("scroll", function () {
      syncStickyState();
      if (!scrollTicking) {
        window.requestAnimationFrame(updateHeaderScroll);
        scrollTicking = true;
      }
    }, { passive: true });

    if (typeof ResizeObserver === "function") {
      const header = document.getElementById("header");
      if (header) {
        const resizeObserver = new ResizeObserver(function () {
          syncHeaderOffset();
          syncStickyState();
        });
        resizeObserver.observe(header);
      }
    }
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", init);
  } else {
    init();
  }
})();
