(function () {
  const COOKIE_NAME = "NIKE_LANG";
  const SUPPORTED = new Set(["vi", "en"]);
  const DEFAULT_LANG = "vi";

  function normalizeLang(value) {
    const lower = String(value || "").trim().toLowerCase();
    return SUPPORTED.has(lower) ? lower : null;
  }

  function readCookie(name) {
    const prefix = `${name}=`;
    const parts = (document.cookie || "").split(";");
    for (const part of parts) {
      const trimmed = part.trim();
      if (trimmed.startsWith(prefix)) {
        return decodeURIComponent(trimmed.slice(prefix.length));
      }
    }
    return null;
  }

  function writeCookie(lang) {
    document.cookie = `${COOKIE_NAME}=${encodeURIComponent(lang)}; path=/; max-age=31536000; SameSite=Lax`;
  }

  function resolveCurrentLang() {
    const params = new URLSearchParams(window.location.search);
    const fromQuery = normalizeLang(params.get("lang"));
    if (fromQuery) {
      writeCookie(fromQuery);
      return fromQuery;
    }
    const fromCookie = normalizeLang(readCookie(COOKIE_NAME));
    return fromCookie || DEFAULT_LANG;
  }

  function buildLocaleUrl(targetLang) {
    const url = new URL(window.location.href);
    url.searchParams.set("lang", targetLang);
    return url.pathname + url.search + url.hash;
  }

  function applySwitchState(currentLang) {
    document.documentElement.lang = currentLang;
    document.querySelectorAll("[data-lang-option]").forEach((button) => {
      const optionLang = normalizeLang(button.dataset.langOption);
      const isActive = optionLang === currentLang;
      button.classList.toggle("is-active", isActive);
      button.setAttribute("aria-pressed", isActive ? "true" : "false");
    });
  }

  function initLocaleSwitch() {
    const currentLang = resolveCurrentLang();
    applySwitchState(currentLang);

    document.querySelectorAll("[data-lang-option]").forEach((button) => {
      button.addEventListener("click", () => {
        const nextLang = normalizeLang(button.dataset.langOption);
        if (!nextLang || nextLang === currentLang) {
          return;
        }
        writeCookie(nextLang);
        window.location.assign(buildLocaleUrl(nextLang));
      });
    });
  }

  window.NikeLocaleSwitch = {
    resolveCurrentLang,
    buildLocaleUrl
  };

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", initLocaleSwitch);
  } else {
    initLocaleSwitch();
  }
})();
