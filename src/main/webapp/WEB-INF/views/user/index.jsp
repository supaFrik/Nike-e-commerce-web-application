<%@ include file="/WEB-INF/views/common/variables.jsp" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Nike. Just Do It. Nike VN</title>

    <jsp:include page="/WEB-INF/views/user/layout/css.jsp" />
    <link rel="stylesheet" href="${env}/css/customer/landing-page/index.css?v=nike20261202f">
</head>

<body class="home-page">
    <jsp:include page="/WEB-INF/views/user/layout/header.jsp" />

    <main class="vw-main">
        <!-- Promo Banner Strip -->
        <section class="vw-promo-bar" aria-label="Store promotions">
            <div class="vw-promo-bar__viewport">
                <div class="vw-promo-slide is-active">
                    <p class="vw-promo-slide__text">Order by 14 Dec to get your gifts in time by 23 Dec.</p>
                    <div class="vw-promo-slide__links">
                        <a href="${env}/products/list" class="vw-promo-slide__link">Shop Gifts</a>
                    </div>
                </div>
                <div class="vw-promo-slide">
                    <p class="vw-promo-slide__text">Free Standard Delivery &amp; 30-Day Free Returns</p>
                    <div class="vw-promo-slide__links">
                        <a href="${env}/login" class="vw-promo-slide__link">Join Now</a>
                        <a href="${env}/contact" class="vw-promo-slide__link">View Details</a>
                    </div>
                </div>
            </div>
        </section>

        <!-- Holiday Campaign Ticker Strip -->
        <a href="${env}/products/list" class="vw-campaign-ticker" aria-label="Give Sport Holiday Gifting Collection">
            <picture>
                <source media="(max-width: 599px)" srcset="${env}/images/nike-official/banner/ticker-mobile.png">
                <img src="${env}/images/nike-official/banner/ticker-desktop.png" alt="Nike. Just Do It">
            </picture>
        </a>

        <!-- Hero Auto-Play 3-Slide Carousel -->
        <section class="vw-hero-carousel" id="heroCarousel" aria-roledescription="carousel" aria-label="Featured Campaigns">
            <div class="vw-hero-viewport">
                <div class="vw-hero-track" id="heroTrack">
                    <!-- Slide 1: ALPHAFLY 4 -->
                    <article class="vw-hero-slide" data-slide-delay="7000" aria-label="Slide 1 of 3: ALPHAFLY 4">
                        <div class="vw-hero-slide__media">
                            <video class="vw-hero-slide__video"
                                   data-hls-desktop="https://api.nike.com/content/asset_video_manifest/v1/10ddeb1a-bfbc-4531-b9e8-9159600c9ce7"
                                   data-hls-mobile="https://api.nike.com/content/asset_video_manifest/v1/25f375b6-1f4b-4c0f-bf7f-2db1062238d6"
                                   poster="${env}/images/nike-official/hero/hero-alphafly4-poster.jpg"
                                   autoplay muted loop playsinline preload="metadata" aria-hidden="true"></video>
                            <div class="vw-hero-slide__scrim" aria-hidden="true"></div>
                        </div>
                        <div class="vw-hero-slide__overlay">
                            <p class="vw-hero-slide__kicker">Nike Racing</p>
                            <h2 class="vw-hero-slide__title">ALPHAFLY 4</h2>
                            <p class="vw-hero-slide__body">Faster times are in the Air.</p>
                            <div class="vw-hero-slide__actions">
                                <a href="${env}/search?q=Alphafly" class="vw-pill-btn vw-pill-btn--light">Shop</a>
                            </div>
                        </div>
                    </article>

                    <!-- Slide 2: GREATNESS IS NEVER OUT OF REACH -->
                    <article class="vw-hero-slide" data-slide-delay="6000" aria-label="Slide 2 of 3: Greatness is Never Out of Reach">
                        <div class="vw-hero-slide__media">
                            <picture>
                                <source media="(max-width: 599px)" srcset="${env}/images/nike-official/hero/hero-greatness-mobile.jpg">
                                <img src="${env}/images/nike-official/hero/hero-greatness-desktop.jpg" alt="Jordan Brand x Space Jam Collection">
                            </picture>
                            <div class="vw-hero-slide__scrim" aria-hidden="true"></div>
                        </div>
                        <div class="vw-hero-slide__overlay">
                            <h1 class="vw-hero-slide__title">GREATNESS IS NEVER OUT OF REACH</h1>
                            <p class="vw-hero-slide__body">30 years after MJ defeated the Monstars, the Jordan Brand x Space Jam Collection spotlights stretching beyond what you think is possible.</p>
                            <div class="vw-hero-slide__actions">
                                <a href="${env}/products/list" class="vw-pill-btn vw-pill-btn--light">Shop</a>
                            </div>
                        </div>
                    </article>

                    <!-- Slide 3: NEVER MISS A DAY -->
                    <article class="vw-hero-slide" data-slide-delay="7000" aria-label="Slide 3 of 3: NEVER MISS A DAY">
                        <div class="vw-hero-slide__media">
                            <video class="vw-hero-slide__video"
                                   data-hls-desktop="https://api.nike.com/content/asset_video_manifest/v1/9968cf69-5471-45a4-b848-a04be303051f"
                                   data-hls-mobile="https://api.nike.com/content/asset_video_manifest/v1/5459e0b4-5bf8-4693-aa51-3a6f9b50fa3d"
                                   poster="${env}/images/nike-official/hero/hero-nevermiss-poster.jpg"
                                   autoplay muted loop playsinline preload="metadata" aria-hidden="true"></video>
                            <div class="vw-hero-slide__scrim" aria-hidden="true"></div>
                        </div>
                        <div class="vw-hero-slide__overlay">
                            <h2 class="vw-hero-slide__title">NEVER MISS A DAY</h2>
                            <p class="vw-hero-slide__body">Conditions change. Goals don’t. Nike FIT System keeps you running.</p>
                            <div class="vw-hero-slide__actions">
                                <a href="${env}/products/list" class="vw-pill-btn vw-pill-btn--light">Shop</a>
                                <a href="${env}/search?q=Running" class="vw-pill-btn vw-pill-btn--light">Explore</a>
                                <button type="button"
                                        class="vw-pill-btn vw-pill-btn--light"
                                        data-hero-watch
                                        data-hls-desktop="https://api.nike.com/content/asset_video_manifest/v1/9968cf69-5471-45a4-b848-a04be303051f"
                                        data-hls-mobile="https://api.nike.com/content/asset_video_manifest/v1/5459e0b4-5bf8-4693-aa51-3a6f9b50fa3d">
                                    <span>Watch</span>
                                    <svg width="14" height="14" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true">
                                        <polygon points="6,4 20,12 6,20"></polygon>
                                    </svg>
                                </button>
                            </div>
                        </div>
                    </article>
                </div>

                <!-- Pagination Dots -->
                <div class="vw-hero-dots" role="tablist" aria-label="Hero slide pagination">
                    <button type="button" class="vw-hero-dot is-active" aria-label="Go to slide 1"></button>
                    <button type="button" class="vw-hero-dot" aria-label="Go to slide 2"></button>
                    <button type="button" class="vw-hero-dot" aria-label="Go to slide 3"></button>
                </div>

                <!-- Pause Progress Ring + Prev/Next Controls -->
                <div class="vw-hero-controls">
                    <button type="button" id="heroPauseBtn" class="vw-hero-pause-btn" aria-label="Pause hero carousel" aria-pressed="false">
                        <svg class="vw-hero-progress-svg" viewBox="0 0 48 48" aria-hidden="true">
                            <circle class="vw-hero-progress-track" cx="24" cy="24" r="22"></circle>
                            <circle class="vw-hero-progress-arc" id="heroProgressArc" cx="24" cy="24" r="22"></circle>
                        </svg>
                        <span class="vw-hero-pause-icon" data-icon-pause>
                            <svg width="12" height="12" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true">
                                <rect x="5" y="4" width="5" height="16"></rect>
                                <rect x="14" y="4" width="5" height="16"></rect>
                            </svg>
                        </span>
                        <span class="vw-hero-pause-icon" data-icon-play hidden>
                            <svg width="12" height="12" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true">
                                <polygon points="6,4 20,12 6,20"></polygon>
                            </svg>
                        </span>
                    </button>

                    <div class="vw-hero-arrows">
                        <button type="button" id="heroPrevBtn" class="vw-hero-arrow" aria-label="Previous hero slide">
                            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                                <polyline points="15 18 9 12 15 6"></polyline>
                            </svg>
                        </button>
                        <button type="button" id="heroNextBtn" class="vw-hero-arrow" aria-label="Next hero slide">
                            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                                <polyline points="9 18 15 12 9 6"></polyline>
                            </svg>
                        </button>
                    </div>
                </div>
            </div>
        </section>

        <dialog id="heroWatchDialog" class="vw-video-dialog" aria-label="Nike FIT System Film">
            <div class="vw-video-dialog__bar">
                <button type="button" id="heroWatchClose" class="vw-video-dialog__close" aria-label="Close video">&times;</button>
            </div>
            <video id="heroWatchPlayer" class="vw-video-dialog__player" controls playsinline></video>
        </dialog>

        <!-- Featured (2-Up Editorial Grid) -->
        <section class="vw-section vw-container" aria-labelledby="vw-featured-heading">
            <div class="vw-section-header">
                <div class="vw-section-header__copy">
                    <h2 id="vw-featured-heading" class="vw-section-title">Featured</h2>
                </div>
            </div>
            <div class="vw-two-up-grid">
                <article class="vw-editorial-card">
                    <picture class="vw-editorial-card__picture">
                        <source media="(max-width: 767px)" srcset="${env}/images/nike-official/featured/featured-1-portrait.jpg">
                        <img class="vw-editorial-card__img" src="${env}/images/nike-official/featured/featured-1-desktop.png" alt="Gifts on Repeat — The All Black Edit">
                    </picture>
                    <div class="vw-editorial-card__scrim" aria-hidden="true"></div>
                    <div class="vw-editorial-card__content">
                        <p class="vw-editorial-card__kicker">Gifts on Repeat</p>
                        <h3 class="vw-editorial-card__title">The All Black Edit</h3>
                        <a href="${env}/products/list" class="vw-pill-btn vw-pill-btn--light">Shop Gifts</a>
                    </div>
                </article>

                <article class="vw-editorial-card">
                    <picture class="vw-editorial-card__picture">
                        <source media="(max-width: 767px)" srcset="${env}/images/nike-official/featured/featured-2-portrait.png">
                        <img class="vw-editorial-card__img" src="${env}/images/nike-official/featured/featured-2-desktop.png" alt="Air Jordan 41 'Amethyst' — Unlimited Control">
                    </picture>
                    <div class="vw-editorial-card__scrim" aria-hidden="true"></div>
                    <div class="vw-editorial-card__content">
                        <p class="vw-editorial-card__kicker">Air Jordan 41 'Amethyst'</p>
                        <h3 class="vw-editorial-card__title">Unlimited Control</h3>
                        <a href="${env}/search?q=Jordan" class="vw-pill-btn vw-pill-btn--light">Shop</a>
                    </div>
                </article>
            </div>
        </section>

        <!-- Trending Carousel (7 Cards) -->
        <section class="vw-section" data-vw-carousel aria-labelledby="vw-trending-heading">
            <div class="vw-container">
                <div class="vw-section-header">
                    <div class="vw-section-header__copy">
                        <h2 id="vw-trending-heading" class="vw-section-title">Trending</h2>
                    </div>
                    <div class="vw-section-actions">
                        <button type="button" class="vw-nav-btn" data-carousel-prev aria-label="Previous Trending items">
                            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true">
                                <polyline points="15 18 9 12 15 6"></polyline>
                            </svg>
                        </button>
                        <button type="button" class="vw-nav-btn" data-carousel-next aria-label="Next Trending items">
                            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true">
                                <polyline points="9 18 15 12 9 6"></polyline>
                            </svg>
                        </button>
                    </div>
                </div>
            </div>

            <div class="vw-carousel-track-wrap" data-carousel-viewport>
                <div class="vw-carousel-track" data-carousel-track>
                    <article class="vw-story-card">
                        <picture>
                            <source media="(max-width: 767px)" srcset="${env}/images/nike-official/trending/trending-1-port.png">
                            <img class="vw-story-card__img" src="${env}/images/nike-official/trending/trending-1-land.png" alt="LeBron XXIV '155'" loading="lazy">
                        </picture>
                        <div class="vw-story-card__scrim" aria-hidden="true"></div>
                        <div class="vw-story-card__content">
                            <h3 class="vw-story-card__title">LeBron XXIV ‘155’</h3>
                            <a href="${env}/search?q=LeBron" class="vw-pill-btn vw-pill-btn--light">Shop</a>
                        </div>
                    </article>

                    <article class="vw-story-card">
                        <picture>
                            <source media="(max-width: 767px)" srcset="${env}/images/nike-official/trending/trending-2-port.png">
                            <img class="vw-story-card__img" src="${env}/images/nike-official/trending/trending-2-land.png" alt="Nike Air Force 1 × LEGO Collection" loading="lazy">
                        </picture>
                        <div class="vw-story-card__scrim" aria-hidden="true"></div>
                        <div class="vw-story-card__content">
                            <h3 class="vw-story-card__title">Nike Air Force 1 × LEGO® Collection</h3>
                            <a href="${env}/search?q=Air+Force" class="vw-pill-btn vw-pill-btn--light">Shop</a>
                        </div>
                    </article>

                    <article class="vw-story-card">
                        <picture>
                            <source media="(max-width: 767px)" srcset="${env}/images/nike-official/trending/trending-3-port.png">
                            <img class="vw-story-card__img" src="${env}/images/nike-official/trending/trending-3-land.png" alt="Tatum 5 Jordan By You" loading="lazy">
                        </picture>
                        <div class="vw-story-card__scrim" aria-hidden="true"></div>
                        <div class="vw-story-card__content">
                            <p class="vw-story-card__kicker">Tatum 5</p>
                            <h3 class="vw-story-card__title">Jordan By You</h3>
                            <a href="${env}/search?q=Jordan" class="vw-pill-btn vw-pill-btn--light">Shop</a>
                        </div>
                    </article>

                    <article class="vw-story-card">
                        <picture>
                            <source media="(max-width: 767px)" srcset="${env}/images/nike-official/trending/trending-4-port.png">
                            <img class="vw-story-card__img" src="${env}/images/nike-official/trending/trending-4-land.png" alt="Paris Saint-Germain 2026/27 Third Kit" loading="lazy">
                        </picture>
                        <div class="vw-story-card__scrim" aria-hidden="true"></div>
                        <div class="vw-story-card__content">
                            <p class="vw-story-card__kicker">Paris Saint-Germain</p>
                            <h3 class="vw-story-card__title">2026/27 Third Kit</h3>
                            <a href="${env}/search?q=Football" class="vw-pill-btn vw-pill-btn--light">Shop</a>
                        </div>
                    </article>

                    <article class="vw-story-card">
                        <picture>
                            <source media="(max-width: 767px)" srcset="${env}/images/nike-official/trending/trending-5-port.png">
                            <img class="vw-story-card__img" src="${env}/images/nike-official/trending/trending-5-land.png" alt="Caitlin 1 Made for Hoopers" loading="lazy">
                        </picture>
                        <div class="vw-story-card__scrim" aria-hidden="true"></div>
                        <div class="vw-story-card__content">
                            <p class="vw-story-card__kicker">Caitlin 1</p>
                            <h3 class="vw-story-card__title">Made for Hoopers</h3>
                            <a href="${env}/search?q=Basketball" class="vw-pill-btn vw-pill-btn--light">Shop</a>
                        </div>
                    </article>

                    <article class="vw-story-card">
                        <picture>
                            <source media="(max-width: 767px)" srcset="${env}/images/nike-official/trending/trending-6-port.png">
                            <img class="vw-story-card__img" src="${env}/images/nike-official/trending/trending-6-land.png" alt="Sportswear Essentials All-Day Comfort" loading="lazy">
                        </picture>
                        <div class="vw-story-card__scrim" aria-hidden="true"></div>
                        <div class="vw-story-card__content">
                            <p class="vw-story-card__kicker">Sportswear Essentials</p>
                            <h3 class="vw-story-card__title">All-Day Comfort</h3>
                            <a href="${env}/products/list?categoryId=1" class="vw-pill-btn vw-pill-btn--light">Shop</a>
                        </div>
                    </article>

                    <article class="vw-story-card">
                        <picture>
                            <source media="(max-width: 767px)" srcset="${env}/images/nike-official/trending/trending-7-port.png">
                            <img class="vw-story-card__img" src="${env}/images/nike-official/trending/trending-7-land.png" alt="Sportswear Essentials Shine In All-Day Comfort" loading="lazy">
                        </picture>
                        <div class="vw-story-card__scrim" aria-hidden="true"></div>
                        <div class="vw-story-card__content">
                            <p class="vw-story-card__kicker">Sportswear Essentials</p>
                            <h3 class="vw-story-card__title">Shine In All-Day Comfort</h3>
                            <a href="${env}/products/list?categoryId=2" class="vw-pill-btn vw-pill-btn--light">Shop</a>
                        </div>
                    </article>
                </div>
            </div>
        </section>

        <!-- Holiday Gifts Carousel (8 Cards) -->
        <section class="vw-section" data-vw-carousel aria-labelledby="vw-holiday-heading">
            <div class="vw-container">
                <div class="vw-section-header">
                    <div class="vw-section-header__copy">
                        <h2 id="vw-holiday-heading" class="vw-section-title">Holiday Gifts</h2>
                    </div>
                    <div class="vw-section-actions">
                        <button type="button" class="vw-nav-btn" data-carousel-prev aria-label="Previous Holiday Gifts">
                            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true">
                                <polyline points="15 18 9 12 15 6"></polyline>
                            </svg>
                        </button>
                        <button type="button" class="vw-nav-btn" data-carousel-next aria-label="Next Holiday Gifts">
                            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true">
                                <polyline points="9 18 15 12 9 6"></polyline>
                            </svg>
                        </button>
                    </div>
                </div>
            </div>

            <div class="vw-carousel-track-wrap" data-carousel-viewport>
                <div class="vw-carousel-track" data-carousel-track>
                    <article class="vw-story-card">
                        <picture>
                            <source media="(max-width: 767px)" srcset="${env}/images/nike-official/holiday/holiday-1-port.png">
                            <img class="vw-story-card__img" src="${env}/images/nike-official/holiday/holiday-1-land.png" alt="Tennis Gifts — Serve Up Winning Style" loading="lazy">
                        </picture>
                        <div class="vw-story-card__scrim" aria-hidden="true"></div>
                        <div class="vw-story-card__content">
                            <p class="vw-story-card__kicker">Tennis Gifts</p>
                            <h3 class="vw-story-card__title">Serve Up Winning Style</h3>
                            <a href="${env}/search?q=Tennis" class="vw-pill-btn vw-pill-btn--light">Shop</a>
                        </div>
                    </article>

                    <article class="vw-story-card">
                        <picture>
                            <source media="(max-width: 767px)" srcset="${env}/images/nike-official/holiday/holiday-2-port.png">
                            <img class="vw-story-card__img" src="${env}/images/nike-official/holiday/holiday-2-land.png" alt="Cosy Essentials — Give Layers of Love" loading="lazy">
                        </picture>
                        <div class="vw-story-card__scrim" aria-hidden="true"></div>
                        <div class="vw-story-card__content">
                            <p class="vw-story-card__kicker">Cosy Essentials</p>
                            <h3 class="vw-story-card__title">Give Layers of Love</h3>
                            <a href="${env}/products/list" class="vw-pill-btn vw-pill-btn--light">Shop</a>
                        </div>
                    </article>

                    <article class="vw-story-card">
                        <picture>
                            <source media="(max-width: 767px)" srcset="${env}/images/nike-official/holiday/holiday-3-port.png">
                            <img class="vw-story-card__img" src="${env}/images/nike-official/holiday/holiday-3-land.png" alt="Holiday Gifts — Ready for the Season Ahead" loading="lazy">
                        </picture>
                        <div class="vw-story-card__scrim" aria-hidden="true"></div>
                        <div class="vw-story-card__content">
                            <p class="vw-story-card__kicker">Holiday Gifts</p>
                            <h3 class="vw-story-card__title">Ready for the Season Ahead</h3>
                            <a href="${env}/products/list" class="vw-pill-btn vw-pill-btn--light">Shop</a>
                        </div>
                    </article>

                    <article class="vw-story-card">
                        <picture>
                            <source media="(max-width: 767px)" srcset="${env}/images/nike-official/holiday/holiday-4-port.jpg">
                            <img class="vw-story-card__img" src="${env}/images/nike-official/holiday/holiday-4-land.png" alt="Running Gifts — Unwrap a New PB" loading="lazy">
                        </picture>
                        <div class="vw-story-card__scrim" aria-hidden="true"></div>
                        <div class="vw-story-card__content">
                            <p class="vw-story-card__kicker">Running Gifts</p>
                            <h3 class="vw-story-card__title">Unwrap a New PB</h3>
                            <a href="${env}/search?q=Running" class="vw-pill-btn vw-pill-btn--light">Shop</a>
                        </div>
                    </article>

                    <article class="vw-story-card">
                        <picture>
                            <source media="(max-width: 767px)" srcset="${env}/images/nike-official/holiday/holiday-5-port.png">
                            <img class="vw-story-card__img" src="${env}/images/nike-official/holiday/holiday-5-land.png" alt="Training Gifts — Power Their Next Rep" loading="lazy">
                        </picture>
                        <div class="vw-story-card__scrim" aria-hidden="true"></div>
                        <div class="vw-story-card__content">
                            <p class="vw-story-card__kicker">Training Gifts</p>
                            <h3 class="vw-story-card__title">Power Their Next Rep</h3>
                            <a href="${env}/search?q=Training" class="vw-pill-btn vw-pill-btn--light">Shop</a>
                        </div>
                    </article>

                    <article class="vw-story-card">
                        <picture>
                            <source media="(max-width: 767px)" srcset="${env}/images/nike-official/holiday/holiday-6-port.png">
                            <img class="vw-story-card__img" src="${env}/images/nike-official/holiday/holiday-6-land.png" alt="Football Gifts — Wrap Them a Winning Goal" loading="lazy">
                        </picture>
                        <div class="vw-story-card__scrim" aria-hidden="true"></div>
                        <div class="vw-story-card__content">
                            <p class="vw-story-card__kicker">Football Gifts</p>
                            <h3 class="vw-story-card__title">Wrap Them a Winning Goal</h3>
                            <a href="${env}/search?q=Football" class="vw-pill-btn vw-pill-btn--light">Shop</a>
                        </div>
                    </article>

                    <article class="vw-story-card">
                        <picture>
                            <source media="(max-width: 767px)" srcset="${env}/images/nike-official/holiday/holiday-7-port.png">
                            <img class="vw-story-card__img" src="${env}/images/nike-official/holiday/holiday-7-land.png" alt="Give Game-Winning Gifts — For All The Champs in the Family" loading="lazy">
                        </picture>
                        <div class="vw-story-card__scrim" aria-hidden="true"></div>
                        <div class="vw-story-card__content">
                            <p class="vw-story-card__kicker">Give Game-Winning Gifts</p>
                            <h3 class="vw-story-card__title">For All The Champs in the Family</h3>
                            <a href="${env}/search?q=Basketball" class="vw-pill-btn vw-pill-btn--light">Shop</a>
                        </div>
                    </article>

                    <article class="vw-story-card">
                        <picture>
                            <source media="(max-width: 767px)" srcset="${env}/images/nike-official/holiday/holiday-8-port.png">
                            <img class="vw-story-card__img" src="${env}/images/nike-official/holiday/holiday-8-land.png" alt="Jordan Gifts — Take Their Style Game to New Heights" loading="lazy">
                        </picture>
                        <div class="vw-story-card__scrim" aria-hidden="true"></div>
                        <div class="vw-story-card__content">
                            <p class="vw-story-card__kicker">Jordan Gifts</p>
                            <h3 class="vw-story-card__title">Take Their Style Game to New Heights</h3>
                            <a href="${env}/search?q=Jordan" class="vw-pill-btn vw-pill-btn--light">Shop</a>
                        </div>
                    </article>
                </div>
            </div>
        </section>

        <!-- Creator Styled. Archive Inspired. (2-Up Editorial Grid) -->
        <section class="vw-section vw-container" aria-labelledby="vw-creator-heading">
            <div class="vw-section-header">
                <div class="vw-section-header__copy">
                    <h2 id="vw-creator-heading" class="vw-section-title">Creator Styled. Archive Inspired.</h2>
                </div>
            </div>
            <div class="vw-two-up-grid">
                <article class="vw-editorial-card">
                    <picture class="vw-editorial-card__picture">
                        <source media="(max-width: 767px)" srcset="${env}/images/nike-official/creator/creator-1-port.png">
                        <img class="vw-editorial-card__img" src="${env}/images/nike-official/creator/creator-1-land.png" alt="Nike Moon Shoe" loading="lazy">
                    </picture>
                    <div class="vw-editorial-card__scrim" aria-hidden="true"></div>
                    <div class="vw-editorial-card__content">
                        <h3 class="vw-editorial-card__title">Nike Moon Shoe</h3>
                        <a href="${env}/products/list" class="vw-pill-btn vw-pill-btn--light">Shop</a>
                    </div>
                </article>

                <article class="vw-editorial-card">
                    <picture class="vw-editorial-card__picture">
                        <source media="(max-width: 767px)" srcset="${env}/images/nike-official/creator/creator-2-port.png">
                        <img class="vw-editorial-card__img" src="${env}/images/nike-official/creator/creator-2-land.png" alt="Nike Zoom Skylon 11" loading="lazy">
                    </picture>
                    <div class="vw-editorial-card__scrim" aria-hidden="true"></div>
                    <div class="vw-editorial-card__content">
                        <h3 class="vw-editorial-card__title">Nike Zoom Skylon 11</h3>
                        <a href="${env}/products/list" class="vw-pill-btn vw-pill-btn--light">Shop</a>
                    </div>
                </article>
            </div>
        </section>

        <!-- Travel Essentials Product Carousel (10 Items) -->
        <section class="vw-section" data-vw-carousel aria-labelledby="vw-travel-heading">
            <div class="vw-container">
                <div class="vw-section-header">
                    <div class="vw-section-header__copy">
                        <h2 id="vw-travel-heading" class="vw-section-title">Travel Essentials</h2>
                    </div>
                    <div class="vw-section-actions">
                        <a href="${env}/products/list" class="vw-section-shop-link">Shop</a>
                        <button type="button" class="vw-nav-btn" data-carousel-prev aria-label="Previous Travel Essentials">
                            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true">
                                <polyline points="15 18 9 12 15 6"></polyline>
                            </svg>
                        </button>
                        <button type="button" class="vw-nav-btn" data-carousel-next aria-label="Next Travel Essentials">
                            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true">
                                <polyline points="9 18 15 12 9 6"></polyline>
                            </svg>
                        </button>
                    </div>
                </div>
            </div>

            <div class="vw-product-rail-wrap" data-carousel-viewport>
                <div class="vw-product-rail" data-carousel-track>
                    <a href="${env}/products/list?categoryId=2" class="vw-product-tile">
                        <div class="vw-product-tile__media">
                            <img src="${env}/images/nike-official/travel/travel-1.png" alt="Nike Article Fleece" loading="lazy">
                        </div>
                        <div class="vw-product-tile__meta">
                            <h3 class="vw-product-tile__title">Nike Article Fleece</h3>
                            <p class="vw-product-tile__subtitle">Women's Oversized Jacket</p>
                            <p class="vw-product-tile__price">3,419,000₫</p>
                        </div>
                    </a>

                    <a href="${env}/products/list?categoryId=1" class="vw-product-tile">
                        <div class="vw-product-tile__media">
                            <img src="${env}/images/nike-official/travel/travel-2.png" alt="Nike Air Max 95 Big Bubble GORE-TEX" loading="lazy">
                        </div>
                        <div class="vw-product-tile__meta">
                            <h3 class="vw-product-tile__title">Nike Air Max 95 Big Bubble GORE-TEX</h3>
                            <p class="vw-product-tile__subtitle">Men's Winterized Shoes</p>
                            <p class="vw-product-tile__price">5,869,000₫</p>
                        </div>
                    </a>

                    <a href="${env}/products/list?categoryId=1" class="vw-product-tile">
                        <div class="vw-product-tile__media">
                            <img src="${env}/images/nike-official/travel/travel-3.png" alt="Nike 24.7 ImpossiblySoft Plush" loading="lazy">
                        </div>
                        <div class="vw-product-tile__meta">
                            <h3 class="vw-product-tile__title">Nike 24.7 ImpossiblySoft Plush</h3>
                            <p class="vw-product-tile__subtitle">Men's Therma-FIT Jacket</p>
                            <p class="vw-product-tile__price">5,259,000₫</p>
                        </div>
                    </a>

                    <a href="${env}/products/list?categoryId=1" class="vw-product-tile">
                        <div class="vw-product-tile__media">
                            <img src="${env}/images/nike-official/travel/travel-4.png" alt="ACG Pegasus Trail GORE-TEX" loading="lazy">
                        </div>
                        <div class="vw-product-tile__meta">
                            <h3 class="vw-product-tile__title">ACG Pegasus Trail GORE-TEX</h3>
                            <p class="vw-product-tile__subtitle">Men's Waterproof Trail-Running Shoes</p>
                            <p class="vw-product-tile__price">4,999,000₫</p>
                        </div>
                    </a>

                    <a href="${env}/products/list?categoryId=1" class="vw-product-tile">
                        <div class="vw-product-tile__media">
                            <img src="${env}/images/nike-official/travel/travel-5.png" alt="ACG Cloud Trekker" loading="lazy">
                        </div>
                        <div class="vw-product-tile__meta">
                            <h3 class="vw-product-tile__title">ACG Cloud Trekker</h3>
                            <p class="vw-product-tile__subtitle">Men's Full-Zip Hiking Jacket</p>
                            <p class="vw-product-tile__price">4,589,000₫</p>
                        </div>
                    </a>

                    <a href="${env}/products/list?categoryId=4" class="vw-product-tile">
                        <div class="vw-product-tile__media">
                            <img src="${env}/images/nike-official/travel/travel-6.png" alt="ACG Man's Best Friend" loading="lazy">
                        </div>
                        <div class="vw-product-tile__meta">
                            <h3 class="vw-product-tile__title">ACG Man's Best Friend</h3>
                            <p class="vw-product-tile__subtitle">Full-Zip Jacket</p>
                            <p class="vw-product-tile__price">2,759,000₫</p>
                        </div>
                    </a>

                    <a href="${env}/products/list?categoryId=1" class="vw-product-tile">
                        <div class="vw-product-tile__media">
                            <img src="${env}/images/nike-official/travel/travel-7.png" alt="Air Force 1 GORE-TEX Vibram" loading="lazy">
                        </div>
                        <div class="vw-product-tile__meta">
                            <h3 class="vw-product-tile__title">Air Force 1 GORE-TEX Vibram</h3>
                            <p class="vw-product-tile__subtitle">Men's Waterproof Shoes</p>
                            <p class="vw-product-tile__price">4,999,000₫</p>
                        </div>
                    </a>

                    <a href="${env}/products/list?categoryId=2" class="vw-product-tile">
                        <div class="vw-product-tile__media">
                            <img src="${env}/images/nike-official/travel/travel-8.png" alt="ACG Lava Flow Ultralight" loading="lazy">
                        </div>
                        <div class="vw-product-tile__meta">
                            <h3 class="vw-product-tile__title">ACG Lava Flow Ultralight</h3>
                            <p class="vw-product-tile__subtitle">Women's Therma-FIT ADV Down Jacket</p>
                            <p class="vw-product-tile__price">9,189,000₫</p>
                        </div>
                    </a>

                    <a href="${env}/products/list?categoryId=2" class="vw-product-tile">
                        <div class="vw-product-tile__media">
                            <img src="${env}/images/nike-official/travel/travel-9.png" alt="ACG Lava Loft" loading="lazy">
                        </div>
                        <div class="vw-product-tile__meta">
                            <h3 class="vw-product-tile__title">ACG Lava Loft</h3>
                            <p class="vw-product-tile__subtitle">Women's Therma-FIT Trail Running Jacket</p>
                            <p class="vw-product-tile__price">6,639,000₫</p>
                        </div>
                    </a>

                    <a href="${env}/products/list?categoryId=1" class="vw-product-tile">
                        <div class="vw-product-tile__media">
                            <img src="${env}/images/nike-official/travel/travel-10.png" alt="Nike Men's N.A.C. Dri-FIT Oversized Full-Zip Woven Jacket" loading="lazy">
                        </div>
                        <div class="vw-product-tile__meta">
                            <h3 class="vw-product-tile__title">Nike</h3>
                            <p class="vw-product-tile__subtitle">Men's N.A.C. Dri-FIT Oversized Full-Zip Woven Jacket</p>
                            <p class="vw-product-tile__price">2,299,000₫</p>
                        </div>
                    </a>
                </div>
            </div>
        </section>

        <!-- Shop by Sport Carousel (8 Cards) -->
        <section class="vw-section" data-vw-carousel aria-labelledby="vw-sport-heading">
            <div class="vw-container">
                <div class="vw-section-header">
                    <div class="vw-section-header__copy">
                        <h2 id="vw-sport-heading" class="vw-section-title">Shop by Sport</h2>
                    </div>
                    <div class="vw-section-actions">
                        <button type="button" class="vw-nav-btn" data-carousel-prev aria-label="Previous sports">
                            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true">
                                <polyline points="15 18 9 12 15 6"></polyline>
                            </svg>
                        </button>
                        <button type="button" class="vw-nav-btn" data-carousel-next aria-label="Next sports">
                            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true">
                                <polyline points="9 18 15 12 9 6"></polyline>
                            </svg>
                        </button>
                    </div>
                </div>
            </div>

            <div class="vw-carousel-track-wrap" data-carousel-viewport>
                <div class="vw-carousel-track" data-carousel-track>
                    <a href="${env}/search?q=Running" class="vw-sport-card">
                        <div class="vw-sport-card__media">
                            <img src="${env}/images/nike-official/sport/sport-running.png" alt="Running" loading="lazy">
                        </div>
                        <h3 class="vw-sport-card__title">Running</h3>
                    </a>
                    <a href="${env}/search?q=Football" class="vw-sport-card">
                        <div class="vw-sport-card__media">
                            <img src="${env}/images/nike-official/sport/sport-football.png" alt="Football" loading="lazy">
                        </div>
                        <h3 class="vw-sport-card__title">Football</h3>
                    </a>
                    <a href="${env}/search?q=Basketball" class="vw-sport-card">
                        <div class="vw-sport-card__media">
                            <img src="${env}/images/nike-official/sport/sport-basketball.png" alt="Basketball" loading="lazy">
                        </div>
                        <h3 class="vw-sport-card__title">Basketball</h3>
                    </a>
                    <a href="${env}/search?q=Training" class="vw-sport-card">
                        <div class="vw-sport-card__media">
                            <img src="${env}/images/nike-official/sport/sport-training.png" alt="Gym &amp; Training" loading="lazy">
                        </div>
                        <h3 class="vw-sport-card__title">Gym &amp; Training</h3>
                    </a>
                    <a href="${env}/search?q=Yoga" class="vw-sport-card">
                        <div class="vw-sport-card__media">
                            <img src="${env}/images/nike-official/sport/sport-yoga.png" alt="Yoga" loading="lazy">
                        </div>
                        <h3 class="vw-sport-card__title">Yoga</h3>
                    </a>
                    <a href="${env}/search?q=Golf" class="vw-sport-card">
                        <div class="vw-sport-card__media">
                            <img src="${env}/images/nike-official/sport/sport-golf.png" alt="Golf" loading="lazy">
                        </div>
                        <h3 class="vw-sport-card__title">Golf</h3>
                    </a>
                    <a href="${env}/search?q=Tennis" class="vw-sport-card">
                        <div class="vw-sport-card__media">
                            <img src="${env}/images/nike-official/sport/sport-tennis.png" alt="Tennis" loading="lazy">
                        </div>
                        <h3 class="vw-sport-card__title">Tennis</h3>
                    </a>
                    <a href="${env}/search?q=Skateboarding" class="vw-sport-card">
                        <div class="vw-sport-card__media">
                            <img src="${env}/images/nike-official/sport/sport-skateboarding.png" alt="Skateboarding" loading="lazy">
                        </div>
                        <h3 class="vw-sport-card__title">Skateboarding</h3>
                    </a>
                </div>
            </div>
        </section>

        <!-- SPOTLIGHT (8x2 Desktop / 3-Col Mobile Icon Showcase) -->
        <section class="vw-section vw-container vw-spotlight" aria-labelledby="vw-spotlight-heading">
            <header class="vw-spotlight__header">
                <h2 id="vw-spotlight-heading" class="vw-spotlight__title">SPOTLIGHT</h2>
                <p class="vw-spotlight__subtitle">Classic silhouettes and cutting-edge innovation to build your game from the ground up.</p>
            </header>

            <div class="vw-spotlight__grid" id="spotlightGrid">
                <a href="${env}/search?q=Golf+Polo" class="vw-spotlight__item">
                    <div class="vw-spotlight__thumb"><img src="${env}/images/nike-official/spotlight/01-golf-polo.png" alt="Golf Polo" loading="lazy"></div>
                    <span class="vw-spotlight__label">Golf Polo</span>
                </a>
                <a href="${env}/search?q=Studio+Fleece" class="vw-spotlight__item">
                    <div class="vw-spotlight__thumb"><img src="${env}/images/nike-official/spotlight/02-studio-fleece.png" alt="Studio Fleece" loading="lazy"></div>
                    <span class="vw-spotlight__label">Studio Fleece</span>
                </a>
                <a href="${env}/search?q=Air+Jordan+1" class="vw-spotlight__item">
                    <div class="vw-spotlight__thumb"><img src="${env}/images/nike-official/spotlight/03-air-jordan-1.png" alt="Air Jordan 1" loading="lazy"></div>
                    <span class="vw-spotlight__label">Air Jordan 1</span>
                </a>
                <a href="${env}/search?q=Air+Max" class="vw-spotlight__item">
                    <div class="vw-spotlight__thumb"><img src="${env}/images/nike-official/spotlight/04-air-max.png" alt="Air Max" loading="lazy"></div>
                    <span class="vw-spotlight__label">Air Max</span>
                </a>
                <a href="${env}/search?q=Dunk" class="vw-spotlight__item">
                    <div class="vw-spotlight__thumb"><img src="${env}/images/nike-official/spotlight/05-dunk.png" alt="Dunk" loading="lazy"></div>
                    <span class="vw-spotlight__label">Dunk</span>
                </a>
                <a href="${env}/search?q=Air+Force+1" class="vw-spotlight__item">
                    <div class="vw-spotlight__thumb"><img src="${env}/images/nike-official/spotlight/06-air-force-1.png" alt="Air Force 1" loading="lazy"></div>
                    <span class="vw-spotlight__label">Air Force 1</span>
                </a>
                <a href="${env}/search?q=Running" class="vw-spotlight__item is-mobile-hidden">
                    <div class="vw-spotlight__thumb"><img src="${env}/images/nike-official/spotlight/07-retro-running.png" alt="Retro Running" loading="lazy"></div>
                    <span class="vw-spotlight__label">Retro Running</span>
                </a>
                <a href="${env}/search?q=Skylon" class="vw-spotlight__item is-mobile-hidden">
                    <div class="vw-spotlight__thumb"><img src="${env}/images/nike-official/spotlight/08-skylon.png" alt="Skylon" loading="lazy"></div>
                    <span class="vw-spotlight__label">Skylon</span>
                </a>
                <a href="${env}/search?q=Vomero" class="vw-spotlight__item is-mobile-hidden">
                    <div class="vw-spotlight__thumb"><img src="${env}/images/nike-official/spotlight/09-vomero-plus.png" alt="Vomero Plus" loading="lazy"></div>
                    <span class="vw-spotlight__label">Vomero Plus</span>
                </a>
                <a href="${env}/search?q=Pegasus" class="vw-spotlight__item is-mobile-hidden">
                    <div class="vw-spotlight__thumb"><img src="${env}/images/nike-official/spotlight/10-pegasus-plus.png" alt="Pegasus Plus" loading="lazy"></div>
                    <span class="vw-spotlight__label">Pegasus Plus</span>
                </a>
                <a href="${env}/search?q=Tennis" class="vw-spotlight__item is-mobile-hidden">
                    <div class="vw-spotlight__thumb"><img src="${env}/images/nike-official/spotlight/11-tennis-shoes.png" alt="Tennis Shoes" loading="lazy"></div>
                    <span class="vw-spotlight__label">Tennis Shoes</span>
                </a>
                <a href="${env}/search?q=Basketball" class="vw-spotlight__item is-mobile-hidden">
                    <div class="vw-spotlight__thumb"><img src="${env}/images/nike-official/spotlight/12-basketball-shoes.png" alt="Basketball shoes" loading="lazy"></div>
                    <span class="vw-spotlight__label">Basketball shoes</span>
                </a>
                <a href="${env}/search?q=Rejuven8" class="vw-spotlight__item is-mobile-hidden">
                    <div class="vw-spotlight__thumb"><img src="${env}/images/nike-official/spotlight/13-rejuven8.png" alt="Rejuven8" loading="lazy"></div>
                    <span class="vw-spotlight__label">Rejuven8</span>
                </a>
                <a href="${env}/search?q=Metcon" class="vw-spotlight__item is-mobile-hidden">
                    <div class="vw-spotlight__thumb"><img src="${env}/images/nike-official/spotlight/14-metcon-10.png" alt="Metcon 10" loading="lazy"></div>
                    <span class="vw-spotlight__label">Metcon 10</span>
                </a>
                <a href="${env}/search?q=ACG" class="vw-spotlight__item is-mobile-hidden">
                    <div class="vw-spotlight__thumb"><img src="${env}/images/nike-official/spotlight/15-acg.png" alt="ACG" loading="lazy"></div>
                    <span class="vw-spotlight__label">ACG</span>
                </a>
                <a href="${env}/search?q=Jerseys" class="vw-spotlight__item is-mobile-hidden">
                    <div class="vw-spotlight__thumb"><img src="${env}/images/nike-official/spotlight/16-jerseys.png" alt="Jerseys" loading="lazy"></div>
                    <span class="vw-spotlight__label">Jerseys</span>
                </a>
            </div>

            <div class="vw-spotlight__more-wrap">
                <button type="button" id="spotlightToggleBtn" class="vw-pill-btn vw-pill-btn--outline" aria-expanded="false" aria-controls="spotlightGrid">See All</button>
            </div>
        </section>

        <!-- Inside Nike Carousel (10 Editorial Cards) -->
        <section class="vw-section" data-vw-carousel aria-labelledby="vw-inside-heading">
            <div class="vw-container">
                <div class="vw-section-header">
                    <div class="vw-section-header__copy">
                        <h2 id="vw-inside-heading" class="vw-section-title">Inside Nike</h2>
                        <p class="vw-section-subtitle">Get to know the people and ideas behind the brand.</p>
                    </div>
                    <div class="vw-section-actions">
                        <button type="button" class="vw-nav-btn" data-carousel-prev aria-label="Previous Inside Nike stories">
                            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true">
                                <polyline points="15 18 9 12 15 6"></polyline>
                            </svg>
                        </button>
                        <button type="button" class="vw-nav-btn" data-carousel-next aria-label="Next Inside Nike stories">
                            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true">
                                <polyline points="9 18 15 12 9 6"></polyline>
                            </svg>
                        </button>
                    </div>
                </div>
            </div>

            <div class="vw-carousel-track-wrap" data-carousel-viewport>
                <div class="vw-carousel-track" data-carousel-track>
                    <a href="https://about.nike.com/en/magazine/the-handshake-that-started-it-all" target="_blank" rel="noopener noreferrer" class="vw-inside-card">
                        <div class="vw-inside-card__media"><img src="${env}/images/nike-official/inside/inside-01.png" alt="The Handshake That Started It All" loading="lazy"></div>
                        <div>
                            <h3 class="vw-inside-card__title">The Handshake That Started It All</h3>
                            <p class="vw-inside-card__desc">A peek behind the business deal that created Nike.</p>
                        </div>
                    </a>
                    <a href="https://about.nike.com/en/magazine/a-decade-of-the-super-shoe-how-nike-redefined-speed" target="_blank" rel="noopener noreferrer" class="vw-inside-card">
                        <div class="vw-inside-card__media"><img src="${env}/images/nike-official/inside/inside-02.png" alt="A Decade of the Super Shoe" loading="lazy"></div>
                        <div>
                            <h3 class="vw-inside-card__title">A Decade of the Super Shoe</h3>
                            <p class="vw-inside-card__desc">Ten years ago, Nike set out to redefine speed.</p>
                        </div>
                    </a>
                    <a href="https://about.nike.com/en/magazine/bill-bowerman-nike-s-original-innovator" target="_blank" rel="noopener noreferrer" class="vw-inside-card">
                        <div class="vw-inside-card__media"><img src="${env}/images/nike-official/inside/inside-03.png" alt="Bill Bowerman: Nike's Original Innovator" loading="lazy"></div>
                        <div>
                            <h3 class="vw-inside-card__title">Bill Bowerman: Nike's Original Innovator</h3>
                            <p class="vw-inside-card__desc">The co-founder's quest for ingenuity continues.</p>
                        </div>
                    </a>
                    <a href="https://about.nike.com/en/magazine/nike-swoosh-logo-history" target="_blank" rel="noopener noreferrer" class="vw-inside-card">
                        <div class="vw-inside-card__media"><img src="${env}/images/nike-official/inside/inside-04.png" alt="The Nike Swoosh Logo" loading="lazy"></div>
                        <div>
                            <h3 class="vw-inside-card__title">The Nike Swoosh Logo</h3>
                            <p class="vw-inside-card__desc">From humble beginnings to global icon.</p>
                        </div>
                    </a>
                    <a href="https://about.nike.com/en/magazine/how-nike-created-apex-and-its-next-prototypes-with-elite-athletes" target="_blank" rel="noopener noreferrer" class="vw-inside-card">
                        <div class="vw-inside-card__media"><img src="${env}/images/nike-official/inside/inside-05.png" alt="How the World's Fastest Runners Shaped Nike Apex" loading="lazy"></div>
                        <div>
                            <h3 class="vw-inside-card__title">How the World's Fastest Runners Shaped Nike Apex</h3>
                            <p class="vw-inside-card__desc">Elite athletes team with Nike experts to make the impossible possible.</p>
                        </div>
                    </a>
                    <a href="https://about.nike.com/en/magazine/nike-moon-shoe-waffle-iron-true-history" target="_blank" rel="noopener noreferrer" class="vw-inside-card">
                        <div class="vw-inside-card__media"><img src="${env}/images/nike-official/inside/inside-06.png" alt="From Waffle Iron to World Stage" loading="lazy"></div>
                        <div>
                            <h3 class="vw-inside-card__title">From Waffle Iron to World Stage</h3>
                            <p class="vw-inside-card__desc">The true story of the Moon Shoe.</p>
                        </div>
                    </a>
                    <a href="https://about.nike.com/en/magazine/how-nike-created-the-pegasus-running-shoe" target="_blank" rel="noopener noreferrer" class="vw-inside-card">
                        <div class="vw-inside-card__media"><img src="${env}/images/nike-official/inside/inside-07.png" alt="The Origin of a Running Workhorse" loading="lazy"></div>
                        <div>
                            <h3 class="vw-inside-card__title">The Origin of a Running Workhorse</h3>
                            <p class="vw-inside-card__desc">How Pegasus became an icon.</p>
                        </div>
                    </a>
                    <a href="https://about.nike.com/en/magazine/how-steve-prefontaine-set-the-pace-for-nike" target="_blank" rel="noopener noreferrer" class="vw-inside-card">
                        <div class="vw-inside-card__media"><img src="${env}/images/nike-official/inside/inside-08.png" alt="How Steve Prefontaine Set the Pace for Nike" loading="lazy"></div>
                        <div>
                            <h3 class="vw-inside-card__title">How Steve Prefontaine Set the Pace for Nike</h3>
                            <p class="vw-inside-card__desc">The legend inspired up-and-coming runners to give it their all.</p>
                        </div>
                    </a>
                    <a href="https://about.nike.com/en/magazine/the-birth-of-acg-the-summit-that-launched-a-legacy" target="_blank" rel="noopener noreferrer" class="vw-inside-card">
                        <div class="vw-inside-card__media"><img src="${env}/images/nike-official/inside/inside-09.png" alt="The Summit That Launched a Legacy" loading="lazy"></div>
                        <div>
                            <h3 class="vw-inside-card__title">The Summit That Launched a Legacy</h3>
                            <p class="vw-inside-card__desc">The wild moment that sparked All Conditions Gear.</p>
                        </div>
                    </a>
                    <a href="https://about.nike.com/en/magazine/how-nike-built-its-world-headquarters" target="_blank" rel="noopener noreferrer" class="vw-inside-card">
                        <div class="vw-inside-card__media"><img src="${env}/images/nike-official/inside/inside-10.png" alt="The Definitive History of Nike's World Campus" loading="lazy"></div>
                        <div>
                            <h3 class="vw-inside-card__title">The Definitive History of Nike's World Campus</h3>
                            <p class="vw-inside-card__desc">From a basement laundry room to a vast global HQ.</p>
                        </div>
                    </a>
                </div>
            </div>
        </section>
    </main>

    <jsp:include page="/WEB-INF/views/user/layout/footer.jsp" />

    <!-- Cart Sidebar -->
    <div class="cart-sidebar" id="cartSidebar" role="dialog" aria-labelledby="cart-title" aria-describedby="cart-content-desc">
        <div class="cart-header">
            <h3 id="cart-title">Giỏ hàng</h3>
            <button class="cart-close" type="button" data-cart-toggle="close" aria-label="Đóng giỏ hàng">
                <i class="fas fa-times" aria-hidden="true"></i>
            </button>
        </div>

        <div class="cart-content" id="cart-content-desc" aria-live="polite">
            <div class="cart-empty" id="cartEmpty" aria-label="Trạng thái giỏ trống">
                <i class="fas fa-shopping-bag" aria-hidden="true"></i>
                <p>Giỏ hàng của bạn đang trống</p>
                <a href="${env}/products/list" class="btn btn-primary" role="button" aria-label="Mua ngay để thêm sản phẩm vào giỏ hàng">Mua ngay</a>
            </div>

            <div class="cart-items" id="cartItems" aria-label="Cart items list"></div>
        </div>
    </div>

    <jsp:include page="/WEB-INF/views/user/layout/js.jsp" />
    <script src="${env}/js/vendor/hls.min.js" defer></script>
    <script src="${env}/js/customer/components/carousel.js?v=nike20261202e" defer></script>
</body>
</html>
