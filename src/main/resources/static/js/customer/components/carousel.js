(() => {
  const getScrollStep = (track, viewport) => {
    const firstCard = track?.firstElementChild;
    if (!firstCard) {
      return Math.max(viewport.clientWidth * 0.8, 280);
    }
    const gap = Number.parseFloat(window.getComputedStyle(track).gap || "0") || 0;
    return firstCard.getBoundingClientRect().width + gap;
  };

  const attachHlsSource = (video, manifestUrl) => {
    if (!video || !manifestUrl || video.dataset.loadedUrl === manifestUrl) {
      return;
    }
    video.dataset.loadedUrl = manifestUrl;

    try {
      if (window.Hls?.isSupported?.()) {
        if (video._hlsInstance) {
          video._hlsInstance.destroy();
        }
        const hls = new window.Hls({ capLevelToPlayerSize: true, startLevel: -1 });
        hls.loadSource(manifestUrl);
        hls.attachMedia(video);
        hls.on(window.Hls.Events.MANIFEST_PARSED, () => {
          video.play().catch(() => {});
        });
        video._hlsInstance = hls;
        return;
      }

      if (video.canPlayType?.("application/vnd.apple.mpegurl")) {
        video.src = manifestUrl;
        video.play().catch(() => {});
      }
    } catch {
      // Poster fallback remains visible if HLS fails in restricted environments
    }
  };

  const syncHeroVideos = (root) => {
    const isMobile = window.innerWidth < 600;
    root.querySelectorAll("video[data-hls-desktop]").forEach((video) => {
      const targetUrl = (isMobile ? video.dataset.hlsMobile : video.dataset.hlsDesktop) || video.dataset.hlsDesktop;
      attachHlsSource(video, targetUrl);
    });
  };

  const initHeroCarousel = () => {
    const root = document.getElementById("heroCarousel");
    const track = document.getElementById("heroTrack");
    if (!root || !track) {
      return;
    }

    const baseSlides = Array.from(track.children);
    if (!baseSlides.length) {
      return;
    }

    const totalSlides = baseSlides.length;
    const prevBtn = document.getElementById("heroPrevBtn");
    const nextBtn = document.getElementById("heroNextBtn");
    const pauseBtn = document.getElementById("heroPauseBtn");
    const progressArc = document.getElementById("heroProgressArc");
    const pauseIcon = pauseBtn?.querySelector("[data-icon-pause]");
    const playIcon = pauseBtn?.querySelector("[data-icon-play]");
    const dots = Array.from(root.querySelectorAll(".vw-hero-dot"));

    const firstClone = baseSlides[0].cloneNode(true);
    const lastClone = baseSlides[totalSlides - 1].cloneNode(true);
    firstClone.setAttribute("aria-hidden", "true");
    lastClone.setAttribute("aria-hidden", "true");
    track.prepend(lastClone);
    track.append(firstClone);

    const allSlides = Array.from(track.children);
    syncHeroVideos(track);

    let trackIndex = 1;
    let isTransitioning = false;
    const reducedMotion = Boolean(window.matchMedia?.("(prefers-reduced-motion: reduce)")?.matches);
    let isPaused = reducedMotion;
    let elapsedMs = 0;
    let lastFrameTime = performance.now();

    const getSlideDelay = (realIdx) => Number.parseInt(baseSlides[realIdx]?.dataset?.slideDelay ?? "7000", 10) || 7000;

    const getRealIndex = (idx) => {
      if (idx <= 0) return totalSlides - 1;
      if (idx >= allSlides.length - 1) return 0;
      return idx - 1;
    };

    const setTrackPosition = (idx, animate) => {
      track.style.transition = animate && !reducedMotion
        ? "transform 0.68s cubic-bezier(0.25, 0.1, 0.25, 1)"
        : "none";
      track.style.transform = `translateX(-${idx * 100}%)`;
    };

    const updateUI = (direction) => {
      const activeReal = getRealIndex(trackIndex);
      dots.forEach((dot, idx) => {
        const isActive = idx === activeReal;
        dot.classList.toggle("is-active", isActive);
        dot.setAttribute("aria-current", isActive ? "true" : "false");
      });

      allSlides.forEach((slide, idx) => {
        slide.classList.remove("is-enter-next", "is-enter-prev");
        if (idx === trackIndex && !reducedMotion && direction) {
          void slide.offsetWidth;
          slide.classList.add(direction > 0 ? "is-enter-next" : "is-enter-prev");
        }
      });
    };

    const syncPauseButton = () => {
      if (!pauseBtn) return;
      pauseBtn.setAttribute("aria-pressed", String(isPaused));
      pauseBtn.setAttribute("aria-label", isPaused ? "Play hero carousel" : "Pause hero carousel");
      if (pauseIcon) pauseIcon.hidden = isPaused;
      if (playIcon) playIcon.hidden = !isPaused;
    };

    const goToTrackIndex = (nextIdx, direction) => {
      if (isTransitioning) return;
      isTransitioning = !reducedMotion;
      trackIndex = nextIdx;
      elapsedMs = 0;
      progressArc?.style.setProperty("--progress", "0");
      setTrackPosition(trackIndex, true);
      updateUI(direction);
    };

    track.addEventListener("transitionend", (event) => {
      if (event.target !== track || event.propertyName !== "transform") {
        return;
      }
      isTransitioning = false;
      if (trackIndex === 0) {
        trackIndex = totalSlides;
        setTrackPosition(trackIndex, false);
      } else if (trackIndex === allSlides.length - 1) {
        trackIndex = 1;
        setTrackPosition(trackIndex, false);
      }
    });

    prevBtn?.addEventListener("click", () => goToTrackIndex(trackIndex - 1, -1));
    nextBtn?.addEventListener("click", () => goToTrackIndex(trackIndex + 1, 1));

    dots.forEach((dot, idx) => {
      dot.addEventListener("click", () => {
        const currentReal = getRealIndex(trackIndex);
        if (idx === currentReal) return;
        goToTrackIndex(idx + 1, idx > currentReal ? 1 : -1);
      });
    });

    pauseBtn?.addEventListener("click", () => {
      isPaused = !isPaused;
      lastFrameTime = performance.now();
      track.querySelectorAll("video").forEach((v) => {
        if (isPaused) {
          v.pause();
        } else {
          v.play().catch(() => {});
        }
      });
      syncPauseButton();
    });

    let touchStartX = 0;
    track.addEventListener("touchstart", (e) => {
      touchStartX = e.touches[0]?.clientX ?? 0;
    }, { passive: true });

    track.addEventListener("touchend", (e) => {
      const endX = e.changedTouches[0]?.clientX ?? 0;
      const delta = touchStartX - endX;
      if (Math.abs(delta) > 45) {
        goToTrackIndex(delta > 0 ? trackIndex + 1 : trackIndex - 1, delta > 0 ? 1 : -1);
      }
    }, { passive: true });

    const tickProgress = (now) => {
      const dt = Math.min(now - lastFrameTime, 200);
      lastFrameTime = now;

      if (!isPaused && !isTransitioning && !document.hidden) {
        const delay = getSlideDelay(getRealIndex(trackIndex));
        elapsedMs += dt;
        const progress = Math.min(elapsedMs / delay, 1);
        progressArc?.style.setProperty("--progress", progress.toFixed(4));
        if (elapsedMs >= delay) {
          goToTrackIndex(trackIndex + 1, 1);
        }
      }
      window.requestAnimationFrame(tickProgress);
    };

    let resizeTimer = null;
    window.addEventListener("resize", () => {
      window.clearTimeout(resizeTimer);
      resizeTimer = window.setTimeout(() => syncHeroVideos(track), 200);
    }, { passive: true });

    setTrackPosition(trackIndex, false);
    updateUI(0);
    syncPauseButton();
    window.requestAnimationFrame(tickProgress);
  };

  const initHeroWatchModal = () => {
    const dialog = document.getElementById("heroWatchDialog");
    const player = document.getElementById("heroWatchPlayer");
    const closeBtn = document.getElementById("heroWatchClose");
    if (!dialog || !player) {
      return;
    }

    const closeModal = () => {
      player.pause();
      if (dialog.open) {
        dialog.close();
      }
    };

    document.querySelectorAll("[data-hero-watch]").forEach((btn) => {
      btn.addEventListener("click", () => {
        const manifest = window.innerWidth < 600
          ? (btn.dataset.hlsMobile || btn.dataset.hlsDesktop)
          : btn.dataset.hlsDesktop;
        delete player.dataset.loadedUrl;
        attachHlsSource(player, manifest);
        if (typeof dialog.showModal === "function") {
          dialog.showModal();
        }
        player.play().catch(() => {});
      });
    });

    closeBtn?.addEventListener("click", closeModal);
    dialog.addEventListener("click", (e) => {
      if (e.target === dialog) {
        closeModal();
      }
    });
  };

  const initCarousel = (section) => {
    const viewport = section.querySelector("[data-carousel-viewport]");
    const track = section.querySelector("[data-carousel-track]");
    const prevBtn = section.querySelector("[data-carousel-prev]");
    const nextBtn = section.querySelector("[data-carousel-next]");

    if (!viewport || !track) {
      return;
    }

    const updateControls = () => {
      const maxScroll = Math.max(viewport.scrollWidth - viewport.clientWidth, 0);
      const atStart = viewport.scrollLeft <= 2;
      const atEnd = viewport.scrollLeft >= maxScroll - 2;

      if (prevBtn) {
        prevBtn.disabled = atStart;
        prevBtn.setAttribute("aria-disabled", String(atStart));
      }
      if (nextBtn) {
        nextBtn.disabled = atEnd;
        nextBtn.setAttribute("aria-disabled", String(atEnd));
      }
    };

    const scrollStep = (direction) => {
      viewport.scrollBy({
        left: getScrollStep(track, viewport) * direction,
        behavior: "smooth"
      });
    };

    prevBtn?.addEventListener("click", () => scrollStep(-1));
    nextBtn?.addEventListener("click", () => scrollStep(1));
    viewport.addEventListener("scroll", updateControls, { passive: true });
    window.addEventListener("resize", updateControls, { passive: true });

    section.addEventListener("keydown", (event) => {
      if (event.key === "ArrowLeft") {
        scrollStep(-1);
      } else if (event.key === "ArrowRight") {
        scrollStep(1);
      }
    });

    updateControls();
  };

  const initPromoBar = () => {
    const slides = Array.from(document.querySelectorAll(".vw-promo-slide"));
    if (slides.length < 2) {
      return;
    }

    const reducedMotion = window.matchMedia?.("(prefers-reduced-motion: reduce)")?.matches;
    if (reducedMotion) {
      return;
    }

    let currentIndex = 0;
    window.setInterval(() => {
      slides[currentIndex]?.classList.remove("is-active");
      currentIndex = (currentIndex + 1) % slides.length;
      slides[currentIndex]?.classList.add("is-active");
    }, 5500);
  };

  const initSpotlightToggle = () => {
    const grid = document.getElementById("spotlightGrid");
    const toggleBtn = document.getElementById("spotlightToggleBtn");
    if (!grid || !toggleBtn) {
      return;
    }

    toggleBtn.addEventListener("click", () => {
      const expanded = grid.classList.toggle("is-expanded");
      toggleBtn.setAttribute("aria-expanded", String(expanded));
      toggleBtn.textContent = expanded ? "Show Less" : "See All";
    });
  };

  const init = () => {
    initHeroCarousel();
    initHeroWatchModal();
    document.querySelectorAll("[data-vw-carousel]").forEach(initCarousel);
    initPromoBar();
    initSpotlightToggle();
  };

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", init);
  } else {
    init();
  }
})();
