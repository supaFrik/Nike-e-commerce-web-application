<%@ include file="/WEB-INF/views/common/variables.jsp" %>
<%@ taglib prefix="cfmt" uri="/WEB-INF/tlds/currency.tld" %>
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
                    <p class="vw-promo-slide__text">Đặt hàng trước 14/12 để nhận quà kịp thời vào 23/12.</p>
                    <div class="vw-promo-slide__links">
                        <a href="${env}/products/list" class="vw-promo-slide__link">Mua quà tặng</a>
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
                            <p class="vw-hero-slide__body">Tốc độ bứt phá cùng công nghệ Air.</p>
                            <div class="vw-hero-slide__actions">
                                <a href="${env}/search?q=Alphafly" class="vw-pill-btn vw-pill-btn--light">Mua ngay</a>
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
                            <p class="vw-hero-slide__body">Kỷ niệm 30 năm Jordan Brand x Space Jam — vượt qua mọi giới hạn bạn từng nghĩ.</p>
                            <div class="vw-hero-slide__actions">
                                <a href="${env}/products/list" class="vw-pill-btn vw-pill-btn--light">Mua ngay</a>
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
                            <p class="vw-hero-slide__body">Thời tiết đổi thay, mục tiêu không đổi. Hệ thống Nike FIT đồng hành trên mọi cung đường.</p>
                            <div class="vw-hero-slide__actions">
                                <a href="${env}/products/list" class="vw-pill-btn vw-pill-btn--light">Mua ngay</a>
                                <a href="${env}/search?q=Running" class="vw-pill-btn vw-pill-btn--light">Khám phá</a>
                                <button type="button"
                                        class="vw-pill-btn vw-pill-btn--light"
                                        data-hero-watch
                                        data-hls-desktop="https://api.nike.com/content/asset_video_manifest/v1/9968cf69-5471-45a4-b848-a04be303051f"
                                        data-hls-mobile="https://api.nike.com/content/asset_video_manifest/v1/5459e0b4-5bf8-4693-aa51-3a6f9b50fa3d">
                                    <span>Xem</span>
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
                    <h2 id="vw-featured-heading" class="vw-section-title">Nổi bật</h2>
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
                        <p class="vw-editorial-card__kicker">Quà tặng được yêu thích</p>
                        <h3 class="vw-editorial-card__title">Bộ sưu tập Toàn Đen</h3>
                        <a href="${env}/products/list" class="vw-pill-btn vw-pill-btn--light">Mua quà tặng</a>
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
                        <h3 class="vw-editorial-card__title">Kiểm soát không giới hạn</h3>
                        <a href="${env}/search?q=Jordan" class="vw-pill-btn vw-pill-btn--light">Mua ngay</a>
                    </div>
                </article>
            </div>
        </section>

        <!-- Trending Carousel (7 Cards) -->
        <section class="vw-section" data-vw-carousel aria-labelledby="vw-trending-heading">
            <div class="vw-container">
                <div class="vw-section-header">
                    <div class="vw-section-header__copy">
                        <h2 id="vw-trending-heading" class="vw-section-title">Xu hướng</h2>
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
                            <a href="${env}/search?q=LeBron" class="vw-pill-btn vw-pill-btn--light">Mua ngay</a>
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
                            <a href="${env}/search?q=Air+Force" class="vw-pill-btn vw-pill-btn--light">Mua ngay</a>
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
                            <a href="${env}/search?q=Jordan" class="vw-pill-btn vw-pill-btn--light">Mua ngay</a>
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
                            <a href="${env}/search?q=Football" class="vw-pill-btn vw-pill-btn--light">Mua ngay</a>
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
                            <h3 class="vw-story-card__title">Sinh ra cho sân bóng rổ</h3>
                            <a href="${env}/search?q=Basketball" class="vw-pill-btn vw-pill-btn--light">Mua ngay</a>
                        </div>
                    </article>

                    <article class="vw-story-card">
                        <picture>
                            <source media="(max-width: 767px)" srcset="${env}/images/nike-official/trending/trending-6-port.png">
                            <img class="vw-story-card__img" src="${env}/images/nike-official/trending/trending-6-land.png" alt="Sportswear Essentials All-Day Comfort" loading="lazy">
                        </picture>
                        <div class="vw-story-card__scrim" aria-hidden="true"></div>
                        <div class="vw-story-card__content">
                            <p class="vw-story-card__kicker">Trang phục Thể thao Thiết yếu</p>
                            <h3 class="vw-story-card__title">Thoải mái suốt cả ngày</h3>
                            <a href="${env}/products/list?categoryId=1" class="vw-pill-btn vw-pill-btn--light">Mua ngay</a>
                        </div>
                    </article>

                    <article class="vw-story-card">
                        <picture>
                            <source media="(max-width: 767px)" srcset="${env}/images/nike-official/trending/trending-7-port.png">
                            <img class="vw-story-card__img" src="${env}/images/nike-official/trending/trending-7-land.png" alt="Sportswear Essentials Shine In All-Day Comfort" loading="lazy">
                        </picture>
                        <div class="vw-story-card__scrim" aria-hidden="true"></div>
                        <div class="vw-story-card__content">
                            <p class="vw-story-card__kicker">Trang phục Thể thao Thiết yếu</p>
                            <h3 class="vw-story-card__title">Tỏa sáng trong sự êm ái suốt ngày dài</h3>
                            <a href="${env}/products/list?categoryId=2" class="vw-pill-btn vw-pill-btn--light">Mua ngay</a>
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
                        <h2 id="vw-holiday-heading" class="vw-section-title">Quà tặng mùa lễ hội</h2>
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
                            <p class="vw-story-card__kicker">Quà tặng Quần vợt</p>
                            <h3 class="vw-story-card__title">Phong cách chiến thắng trên sân đấu</h3>
                            <a href="${env}/search?q=Tennis" class="vw-pill-btn vw-pill-btn--light">Mua ngay</a>
                        </div>
                    </article>

                    <article class="vw-story-card">
                        <picture>
                            <source media="(max-width: 767px)" srcset="${env}/images/nike-official/holiday/holiday-2-port.png">
                            <img class="vw-story-card__img" src="${env}/images/nike-official/holiday/holiday-2-land.png" alt="Cosy Essentials — Give Layers of Love" loading="lazy">
                        </picture>
                        <div class="vw-story-card__scrim" aria-hidden="true"></div>
                        <div class="vw-story-card__content">
                            <p class="vw-story-card__kicker">Trang phục Ấm áp Thiết yếu</p>
                            <h3 class="vw-story-card__title">Trao gửi lớp áo ấm yêu thương</h3>
                            <a href="${env}/products/list" class="vw-pill-btn vw-pill-btn--light">Mua ngay</a>
                        </div>
                    </article>

                    <article class="vw-story-card">
                        <picture>
                            <source media="(max-width: 767px)" srcset="${env}/images/nike-official/holiday/holiday-3-port.png">
                            <img class="vw-story-card__img" src="${env}/images/nike-official/holiday/holiday-3-land.png" alt="Holiday Gifts — Ready for the Season Ahead" loading="lazy">
                        </picture>
                        <div class="vw-story-card__scrim" aria-hidden="true"></div>
                        <div class="vw-story-card__content">
                            <p class="vw-story-card__kicker">Quà tặng mùa lễ hội</p>
                            <h3 class="vw-story-card__title">Sẵn sàng cho mùa mới</h3>
                            <a href="${env}/products/list" class="vw-pill-btn vw-pill-btn--light">Mua ngay</a>
                        </div>
                    </article>

                    <article class="vw-story-card">
                        <picture>
                            <source media="(max-width: 767px)" srcset="${env}/images/nike-official/holiday/holiday-4-port.jpg">
                            <img class="vw-story-card__img" src="${env}/images/nike-official/holiday/holiday-4-land.png" alt="Running Gifts — Unwrap a New PB" loading="lazy">
                        </picture>
                        <div class="vw-story-card__scrim" aria-hidden="true"></div>
                        <div class="vw-story-card__content">
                            <p class="vw-story-card__kicker">Quà tặng Chạy bộ</p>
                            <h3 class="vw-story-card__title">Chinh phục kỷ lục cá nhân mới</h3>
                            <a href="${env}/search?q=Running" class="vw-pill-btn vw-pill-btn--light">Mua ngay</a>
                        </div>
                    </article>

                    <article class="vw-story-card">
                        <picture>
                            <source media="(max-width: 767px)" srcset="${env}/images/nike-official/holiday/holiday-5-port.png">
                            <img class="vw-story-card__img" src="${env}/images/nike-official/holiday/holiday-5-land.png" alt="Training Gifts — Power Their Next Rep" loading="lazy">
                        </picture>
                        <div class="vw-story-card__scrim" aria-hidden="true"></div>
                        <div class="vw-story-card__content">
                            <p class="vw-story-card__kicker">Quà tặng Tập luyện</p>
                            <h3 class="vw-story-card__title">Tiếp thêm sức mạnh cho từng buổi tập</h3>
                            <a href="${env}/search?q=Training" class="vw-pill-btn vw-pill-btn--light">Mua ngay</a>
                        </div>
                    </article>

                    <article class="vw-story-card">
                        <picture>
                            <source media="(max-width: 767px)" srcset="${env}/images/nike-official/holiday/holiday-6-port.png">
                            <img class="vw-story-card__img" src="${env}/images/nike-official/holiday/holiday-6-land.png" alt="Football Gifts — Wrap Them a Winning Goal" loading="lazy">
                        </picture>
                        <div class="vw-story-card__scrim" aria-hidden="true"></div>
                        <div class="vw-story-card__content">
                            <p class="vw-story-card__kicker">Quà tặng Bóng đá</p>
                            <h3 class="vw-story-card__title">Gói trọn đam mê sân cỏ</h3>
                            <a href="${env}/search?q=Football" class="vw-pill-btn vw-pill-btn--light">Mua ngay</a>
                        </div>
                    </article>

                    <article class="vw-story-card">
                        <picture>
                            <source media="(max-width: 767px)" srcset="${env}/images/nike-official/holiday/holiday-7-port.png">
                            <img class="vw-story-card__img" src="${env}/images/nike-official/holiday/holiday-7-land.png" alt="Give Game-Winning Gifts — For All The Champs in the Family" loading="lazy">
                        </picture>
                        <div class="vw-story-card__scrim" aria-hidden="true"></div>
                        <div class="vw-story-card__content">
                            <p class="vw-story-card__kicker">Trao quà tặng bứt phá trận đấu</p>
                            <h3 class="vw-story-card__title">Dành cho mọi nhà vô địch trong gia đình</h3>
                            <a href="${env}/search?q=Basketball" class="vw-pill-btn vw-pill-btn--light">Mua ngay</a>
                        </div>
                    </article>

                    <article class="vw-story-card">
                        <picture>
                            <source media="(max-width: 767px)" srcset="${env}/images/nike-official/holiday/holiday-8-port.png">
                            <img class="vw-story-card__img" src="${env}/images/nike-official/holiday/holiday-8-land.png" alt="Jordan Gifts — Take Their Style Game to New Heights" loading="lazy">
                        </picture>
                        <div class="vw-story-card__scrim" aria-hidden="true"></div>
                        <div class="vw-story-card__content">
                            <p class="vw-story-card__kicker">Quà tặng Jordan</p>
                            <h3 class="vw-story-card__title">Nâng tầm phong cách lên đỉnh cao mới</h3>
                            <a href="${env}/search?q=Jordan" class="vw-pill-btn vw-pill-btn--light">Mua ngay</a>
                        </div>
                    </article>
                </div>
            </div>
        </section>

        <!-- Creator Styled. Archive Inspired. (2-Up Editorial Grid) -->
        <section class="vw-section vw-container" aria-labelledby="vw-creator-heading">
            <div class="vw-section-header">
                <div class="vw-section-header__copy">
                    <h2 id="vw-creator-heading" class="vw-section-title">Phong cách sáng tạo. Cảm hứng di sản.</h2>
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
                        <a href="${env}/products/list" class="vw-pill-btn vw-pill-btn--light">Mua ngay</a>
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
                        <a href="${env}/products/list" class="vw-pill-btn vw-pill-btn--light">Mua ngay</a>
                    </div>
                </article>
            </div>
        </section>

        <!-- Travel Essentials Product Carousel (10 Items) -->
        <section class="vw-section" data-vw-carousel aria-labelledby="vw-travel-heading">
            <div class="vw-container">
                <div class="vw-section-header">
                    <div class="vw-section-header__copy">
                        <h2 id="vw-travel-heading" class="vw-section-title">Hành trang du lịch</h2>
                    </div>
                    <div class="vw-section-actions">
                        <a href="${env}/products/list?type=Travel+Essentials" class="vw-section-shop-link">Mua ngay</a>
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
                    <c:forEach var="product" items="${travelEssentials}">
                        <a href="${env}/product-detail?id=${product.id}" class="vw-product-tile">
                            <div class="vw-product-tile__media">
                                <img src="${not empty product.heroImg ? env.concat(product.heroImg) : env.concat('/images/placeholder.svg')}" alt="<c:out value='${product.name}'/>" loading="lazy">
                            </div>
                            <div class="vw-product-tile__meta">
                                <h3 class="vw-product-tile__title"><c:out value="${product.name}"/></h3>
                                <p class="vw-product-tile__subtitle"><c:out value="${product.categoryName}"/></p>
                                <p class="vw-product-tile__price">${cfmt:format(product.price)}</p>
                            </div>
                        </a>
                    </c:forEach>
                </div>
            </div>
        </section>

        <!-- Shop by Sport Carousel (8 Cards) -->
        <section class="vw-section" data-vw-carousel aria-labelledby="vw-sport-heading">
            <div class="vw-container">
                <div class="vw-section-header">
                    <div class="vw-section-header__copy">
                        <h2 id="vw-sport-heading" class="vw-section-title">Mua theo môn thể thao</h2>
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
                    <a href="${env}/products/list?type=Running" class="vw-sport-card">
                        <div class="vw-sport-card__media">
                            <img src="${env}/images/nike-official/sport/sport-running.png" alt="Running" loading="lazy">
                        </div>
                        <h3 class="vw-sport-card__title">Chạy bộ</h3>
                    </a>
                    <a href="${env}/products/list?type=Football" class="vw-sport-card">
                        <div class="vw-sport-card__media">
                            <img src="${env}/images/nike-official/sport/sport-football.png" alt="Football" loading="lazy">
                        </div>
                        <h3 class="vw-sport-card__title">Bóng đá</h3>
                    </a>
                    <a href="${env}/products/list?type=Basketball" class="vw-sport-card">
                        <div class="vw-sport-card__media">
                            <img src="${env}/images/nike-official/sport/sport-basketball.png" alt="Basketball" loading="lazy">
                        </div>
                        <h3 class="vw-sport-card__title">Bóng rổ</h3>
                    </a>
                    <a href="${env}/products/list?type=Training" class="vw-sport-card">
                        <div class="vw-sport-card__media">
                            <img src="${env}/images/nike-official/sport/sport-training.png" alt="Gym &amp; Training" loading="lazy">
                        </div>
                        <h3 class="vw-sport-card__title">Tập luyện &amp; Gym</h3>
                    </a>
                    <a href="${env}/products/list?type=Yoga" class="vw-sport-card">
                        <div class="vw-sport-card__media">
                            <img src="${env}/images/nike-official/sport/sport-yoga.png" alt="Yoga" loading="lazy">
                        </div>
                        <h3 class="vw-sport-card__title">Yoga</h3>
                    </a>
                    <a href="${env}/products/list?type=Golf" class="vw-sport-card">
                        <div class="vw-sport-card__media">
                            <img src="${env}/images/nike-official/sport/sport-golf.png" alt="Golf" loading="lazy">
                        </div>
                        <h3 class="vw-sport-card__title">Golf</h3>
                    </a>
                    <a href="${env}/products/list?type=Tennis" class="vw-sport-card">
                        <div class="vw-sport-card__media">
                            <img src="${env}/images/nike-official/sport/sport-tennis.png" alt="Tennis" loading="lazy">
                        </div>
                        <h3 class="vw-sport-card__title">Quần vợt</h3>
                    </a>
                    <a href="${env}/products/list?type=Skateboarding" class="vw-sport-card">
                        <div class="vw-sport-card__media">
                            <img src="${env}/images/nike-official/sport/sport-skateboarding.png" alt="Skateboarding" loading="lazy">
                        </div>
                        <h3 class="vw-sport-card__title">Trượt ván</h3>
                    </a>
                </div>
            </div>
        </section>

        <!-- SPOTLIGHT (8x2 Desktop / 3-Col Mobile Icon Showcase) -->
        <section class="vw-section vw-container vw-spotlight" aria-labelledby="vw-spotlight-heading">
            <header class="vw-spotlight__header">
                <h2 id="vw-spotlight-heading" class="vw-spotlight__title">SPOTLIGHT</h2>
                <p class="vw-spotlight__subtitle">Những thiết kế kinh điển kết hợp đổi mới tiên tiến giúp bạn làm chủ cuộc chơi.</p>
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
                <button type="button" id="spotlightToggleBtn" class="vw-pill-btn vw-pill-btn--outline" aria-expanded="false" aria-controls="spotlightGrid">Xem tất cả</button>
            </div>
        </section>

        <!-- Inside Nike Carousel (10 Editorial Cards) -->
        <section class="vw-section" data-vw-carousel aria-labelledby="vw-inside-heading">
            <div class="vw-container">
                <div class="vw-section-header">
                    <div class="vw-section-header__copy">
                        <h2 id="vw-inside-heading" class="vw-section-title">Câu chuyện Nike</h2>
                        <p class="vw-section-subtitle">Khám phá những con người và ý tưởng kiến tạo nên thương hiệu.</p>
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
                            <h3 class="vw-inside-card__title">Cái bắt tay khởi nguồn tất cả</h3>
                            <p class="vw-inside-card__desc">Hé lộ câu chuyện phía sau thương vụ tạo nên Nike.</p>
                        </div>
                    </a>
                    <a href="https://about.nike.com/en/magazine/a-decade-of-the-super-shoe-how-nike-redefined-speed" target="_blank" rel="noopener noreferrer" class="vw-inside-card">
                        <div class="vw-inside-card__media"><img src="${env}/images/nike-official/inside/inside-02.png" alt="A Decade of the Super Shoe" loading="lazy"></div>
                        <div>
                            <h3 class="vw-inside-card__title">Một thập kỷ của Siêu giày chạy bộ</h3>
                            <p class="vw-inside-card__desc">Mười năm trước, Nike bắt đầu hành trình tái định nghĩa tốc độ.</p>
                        </div>
                    </a>
                    <a href="https://about.nike.com/en/magazine/bill-bowerman-nike-s-original-innovator" target="_blank" rel="noopener noreferrer" class="vw-inside-card">
                        <div class="vw-inside-card__media"><img src="${env}/images/nike-official/inside/inside-03.png" alt="Bill Bowerman: Nike's Original Innovator" loading="lazy"></div>
                        <div>
                            <h3 class="vw-inside-card__title">Bill Bowerman: Nhà tiên phong sáng tạo của Nike</h3>
                            <p class="vw-inside-card__desc">Hành trình đổi mới không ngừng của người đồng sáng lập.</p>
                        </div>
                    </a>
                    <a href="https://about.nike.com/en/magazine/nike-swoosh-logo-history" target="_blank" rel="noopener noreferrer" class="vw-inside-card">
                        <div class="vw-inside-card__media"><img src="${env}/images/nike-official/inside/inside-04.png" alt="The Nike Swoosh Logo" loading="lazy"></div>
                        <div>
                            <h3 class="vw-inside-card__title">Biểu tượng Nike Swoosh</h3>
                            <p class="vw-inside-card__desc">Từ khởi đầu khiêm tốn đến biểu tượng toàn cầu.</p>
                        </div>
                    </a>
                    <a href="https://about.nike.com/en/magazine/how-nike-created-apex-and-its-next-prototypes-with-elite-athletes" target="_blank" rel="noopener noreferrer" class="vw-inside-card">
                        <div class="vw-inside-card__media"><img src="${env}/images/nike-official/inside/inside-05.png" alt="How the World's Fastest Runners Shaped Nike Apex" loading="lazy"></div>
                        <div>
                            <h3 class="vw-inside-card__title">Cách những chân chạy nhanh nhất thế giới định hình Nike Apex</h3>
                            <p class="vw-inside-card__desc">Các vận động viên hàng đầu hợp tác cùng chuyên gia Nike biến điều không thể thành có thể.</p>
                        </div>
                    </a>
                    <a href="https://about.nike.com/en/magazine/nike-moon-shoe-waffle-iron-true-history" target="_blank" rel="noopener noreferrer" class="vw-inside-card">
                        <div class="vw-inside-card__media"><img src="${env}/images/nike-official/inside/inside-06.png" alt="From Waffle Iron to World Stage" loading="lazy"></div>
                        <div>
                            <h3 class="vw-inside-card__title">Từ khuôn bánh Waffle đến đấu trường thế giới</h3>
                            <p class="vw-inside-card__desc">Câu chuyện có thật đằng sau đôi Moon Shoe.</p>
                        </div>
                    </a>
                    <a href="https://about.nike.com/en/magazine/how-nike-created-the-pegasus-running-shoe" target="_blank" rel="noopener noreferrer" class="vw-inside-card">
                        <div class="vw-inside-card__media"><img src="${env}/images/nike-official/inside/inside-07.png" alt="The Origin of a Running Workhorse" loading="lazy"></div>
                        <div>
                            <h3 class="vw-inside-card__title">Nguồn gốc của chiến mã đường chạy</h3>
                            <p class="vw-inside-card__desc">Cách dòng Pegasus trở thành biểu tượng.</p>
                        </div>
                    </a>
                    <a href="https://about.nike.com/en/magazine/how-steve-prefontaine-set-the-pace-for-nike" target="_blank" rel="noopener noreferrer" class="vw-inside-card">
                        <div class="vw-inside-card__media"><img src="${env}/images/nike-official/inside/inside-08.png" alt="How Steve Prefontaine Set the Pace for Nike" loading="lazy"></div>
                        <div>
                            <h3 class="vw-inside-card__title">Steve Prefontaine và nhịp chạy định hình Nike</h3>
                            <p class="vw-inside-card__desc">Huyền thoại truyền cảm hứng cho thế hệ vận động viên trẻ bứt phá hết mình.</p>
                        </div>
                    </a>
                    <a href="https://about.nike.com/en/magazine/the-birth-of-acg-the-summit-that-launched-a-legacy" target="_blank" rel="noopener noreferrer" class="vw-inside-card">
                        <div class="vw-inside-card__media"><img src="${env}/images/nike-official/inside/inside-09.png" alt="The Summit That Launched a Legacy" loading="lazy"></div>
                        <div>
                            <h3 class="vw-inside-card__title">Đỉnh cao khởi nguồn một di sản</h3>
                            <p class="vw-inside-card__desc">Khoảnh khắc tạo nên dòng All Conditions Gear (ACG).</p>
                        </div>
                    </a>
                    <a href="https://about.nike.com/en/magazine/how-nike-built-its-world-headquarters" target="_blank" rel="noopener noreferrer" class="vw-inside-card">
                        <div class="vw-inside-card__media"><img src="${env}/images/nike-official/inside/inside-10.png" alt="The Definitive History of Nike's World Campus" loading="lazy"></div>
                        <div>
                            <h3 class="vw-inside-card__title">Lịch sử hình thành trụ sở Nike World Campus</h3>
                            <p class="vw-inside-card__desc">Từ căn hầm nhỏ đến đại bản doanh toàn cầu.</p>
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
