/**
 * Nike E-commerce Wishlist & Header Toast Component
 * Handles client-side favourites management, header-attached notification panel, and button loading states.
 */
(function () {
    'use strict';

    const STORAGE_KEY = 'nike_favourites_items';

    /* =========================================================================
       1. Unified Header Attached Toast Panel (Added to Bag & Added to Favourites)
       ========================================================================= */
    const NikeToast = {
        timer: null,

        init: function () {
            let toast = document.getElementById('nikeNotificationToast');
            const header = document.getElementById('header');
            if (!toast) {
                toast = document.createElement('div');
                toast.id = 'nikeNotificationToast';
                toast.className = 'nike-header-toast';
                toast.setAttribute('role', 'status');
                toast.setAttribute('aria-live', 'polite');
                toast.innerHTML = `
                    <div class="toast-top-bar">
                        <div class="toast-top-status">
                            <div class="toast-status-icon" aria-hidden="true">
                                <svg viewBox="0 0 24 24"><polyline points="20 6 9 17 4 12"></polyline></svg>
                            </div>
                            <span class="toast-title-text" id="toastTitleText">Added to Bag</span>
                        </div>
                        <button type="button" class="toast-close-btn" id="toastCloseBtn" aria-label="Close notification">
                            <svg viewBox="0 0 24 24"><line x1="18" y1="6" x2="6" y2="18"></line><line x1="6" y1="6" x2="18" y2="18"></line></svg>
                        </button>
                    </div>
                    <div class="toast-product-row">
                        <img src="" alt="" class="toast-product-thumb" id="toastThumb" />
                        <div class="toast-product-details">
                            <div class="toast-product-title" id="toastTitle"></div>
                            <div class="toast-product-sub" id="toastSub"></div>
                            <div class="toast-product-size" id="toastSize"></div>
                            <div class="toast-product-price" id="toastPrice"></div>
                        </div>
                    </div>
                    <div class="toast-actions-group" id="toastActions"></div>
                `;
                if (header) {
                    header.appendChild(toast);
                } else {
                    document.body.appendChild(toast);
                }

                const closeBtn = toast.querySelector('#toastCloseBtn');
                if (closeBtn) {
                    closeBtn.addEventListener('click', () => {
                        this.hide();
                    });
                }
            } else if (header && toast.parentElement !== header) {
                header.appendChild(toast);
            }

            const closeBtn = toast.querySelector('#toastCloseBtn');
            if (closeBtn && !closeBtn.dataset.bound) {
                closeBtn.dataset.bound = 'true';
                closeBtn.addEventListener('click', () => {
                    this.hide();
                });
            }
        },

        show: function (options) {
            this.init();
            const toast = document.getElementById('nikeNotificationToast');
            if (!toast) return;

            // Remove any inline top so CSS top: 100% attached to header applies cleanly
            toast.style.top = '';

            const titleText = document.getElementById('toastTitleText');
            const thumb = document.getElementById('toastThumb');
            const title = document.getElementById('toastTitle');
            const sub = document.getElementById('toastSub');
            const size = document.getElementById('toastSize');
            const price = document.getElementById('toastPrice');
            const actions = document.getElementById('toastActions');

            const isBag = options.type === 'bag';

            if (titleText) {
                titleText.textContent = options.title || (isBag ? 'Added to Bag' : 'Added to Favourites');
            }

            if (thumb) {
                if (options.img) {
                    thumb.src = options.img;
                    thumb.alt = options.name || 'Product';
                    thumb.style.display = 'block';
                } else {
                    thumb.style.display = 'none';
                }
            }

            if (title) title.textContent = options.name || 'Nike Product';
            if (sub) {
                if (options.subtitle) {
                    sub.textContent = options.subtitle;
                    sub.style.display = 'block';
                } else {
                    sub.style.display = 'none';
                }
            }

            if (size) {
                if (options.size) {
                    const label = String(options.size).toLowerCase().startsWith('size')
                        ? options.size
                        : 'Size ' + options.size;
                    size.textContent = label;
                    size.style.display = 'block';
                } else {
                    size.style.display = 'none';
                }
            }

            if (price) {
                if (options.price) {
                    price.textContent = options.price;
                    price.style.display = 'block';
                } else {
                    price.style.display = 'none';
                }
            }

            const appCtx = (document.getElementById('appRuntime') && document.getElementById('appRuntime').dataset.appCtx) || '';

            if (actions) {
                if (isBag) {
                    const count = options.cartCount != null ? options.cartCount : 1;
                    const viewBagUrl = options.viewBagUrl || (appCtx + '/cart');
                    const checkoutUrl = options.checkoutUrl || (appCtx + '/checkout');
                    actions.innerHTML = `
                        <a href="${viewBagUrl}" class="toast-btn-secondary">View Bag (${count})</a>
                        <a href="${checkoutUrl}" class="toast-btn-primary">Checkout</a>
                    `;
                } else {
                    const viewFavUrl = options.viewFavUrl || (appCtx + '/favourites');
                    actions.innerHTML = `
                        <a href="${viewFavUrl}" class="toast-btn-secondary">View Favourites</a>
                    `;
                }
            }

            if (this.timer) {
                clearTimeout(this.timer);
            }

            toast.classList.add('is-visible');

            // Auto-dismiss after 4 seconds
            this.timer = setTimeout(() => {
                this.hide();
            }, 4000);
        },

        hide: function () {
            const toast = document.getElementById('nikeNotificationToast');
            if (toast) {
                toast.classList.remove('is-visible');
            }
            if (this.timer) {
                clearTimeout(this.timer);
                this.timer = null;
            }
        }
    };

    /* =========================================================================
       2. Nike Wishlist Service
       ========================================================================= */
    const NikeWishlist = {
        getFavourites: function () {
            try {
                const data = localStorage.getItem(STORAGE_KEY);
                return data ? JSON.parse(data) : [];
            } catch (e) {
                console.error('Failed to parse favourites from localStorage', e);
                return [];
            }
        },

        saveFavourites: function (items) {
            try {
                localStorage.setItem(STORAGE_KEY, JSON.stringify(items));
                this.updateBadges();
                document.dispatchEvent(new CustomEvent('nike:favourites:changed', { detail: { items: items } }));
            } catch (e) {
                console.error('Failed to save favourites to localStorage', e);
            }
        },

        isFavourited: function (productId) {
            if (!productId) return false;
            const items = this.getFavourites();
            return items.some(item => String(item.id) === String(productId));
        },

        toggle: function (product) {
            if (!product || !product.id) return { added: false, item: null };
            let items = this.getFavourites();
            const index = items.findIndex(item => String(item.id) === String(product.id));

            if (index > -1) {
                // Remove from favourites
                items.splice(index, 1);
                this.saveFavourites(items);
                this.updateDetailButton(product.id, false);
                NikeToast.hide();
                return { added: false, item: product };
            } else {
                // Add to favourites
                const newItem = {
                    id: String(product.id),
                    name: product.name || 'Nike Product',
                    subtitle: product.subtitle || '',
                    size: product.size || '',
                    color: product.color || '',
                    price: product.price || '',
                    img: product.img || '',
                    url: product.url || '#'
                };
                items.unshift(newItem);
                this.saveFavourites(items);
                this.updateDetailButton(product.id, true);
                NikeToast.show({
                    type: 'favourite',
                    title: 'Added to Favourites',
                    name: newItem.name,
                    subtitle: newItem.subtitle,
                    size: newItem.size,
                    price: newItem.price,
                    img: newItem.img
                });
                return { added: true, item: newItem };
            }
        },

        remove: function (productId) {
            let items = this.getFavourites();
            items = items.filter(item => String(item.id) !== String(productId));
            this.saveFavourites(items);
            this.updateDetailButton(productId, false);
        },

        updateBadges: function () {
            const count = this.getFavourites().length;
            const badges = document.querySelectorAll('.wishlist-badge');
            badges.forEach(badge => {
                badge.textContent = count;
                if (count > 0) {
                    badge.classList.add('is-visible');
                } else {
                    badge.classList.remove('is-visible');
                }
            });
        },

        updateDetailButton: function (productId, isFav) {
            const detailBtn = document.getElementById('wishlist-button');
            if (detailBtn && String(detailBtn.dataset.productId) === String(productId)) {
                const textSpan = detailBtn.querySelector('.wishlist-text');
                if (isFav) {
                    detailBtn.classList.add('is-favourited');
                    detailBtn.classList.add('is-active');
                    if (textSpan) textSpan.textContent = 'Favourited';
                } else {
                    detailBtn.classList.remove('is-favourited');
                    detailBtn.classList.remove('is-active');
                    if (textSpan) textSpan.textContent = 'Favourite';
                }
            }
        },

        initPageCardStates: function () {
            // Check product detail button on page load
            const detailBtn = document.getElementById('wishlist-button');
            if (detailBtn && detailBtn.dataset.productId) {
                const isFav = this.isFavourited(detailBtn.dataset.productId);
                this.updateDetailButton(detailBtn.dataset.productId, isFav);
            }
        },

        renderFavouritesPage: function () {
            const container = document.getElementById('favouritesGrid');
            const countLabel = document.getElementById('favouritesCountLabel');
            const emptyState = document.getElementById('favouritesEmptyState');
            if (!container) return;

            const items = this.getFavourites();
            const count = items.length;

            if (countLabel) {
                countLabel.textContent = count + ' ' + (count === 1 ? 'Item' : 'Items');
            }

            if (count === 0) {
                container.style.display = 'none';
                if (emptyState) emptyState.style.display = 'block';
                return;
            }

            container.style.display = 'grid';
            if (emptyState) emptyState.style.display = 'none';

            container.innerHTML = items.map(item => {
                let sub = escapeHtml(item.subtitle || '');
                if (item.size) {
                    sub += (sub ? ' · Size ' : 'Size ') + escapeHtml(item.size);
                }
                return `
                    <div class="fav-card" id="favCard_${item.id}">
                        <div class="fav-card-image-wrap">
                            <a href="${item.url || '#'}" aria-label="${escapeHtml(item.name)}">
                                <img src="${item.img || ''}" alt="${escapeHtml(item.name)}" class="fav-card-image" loading="lazy" />
                            </a>
                            <button type="button" class="fav-card-remove-btn" data-product-id="${item.id}" aria-label="Remove from Favourites">
                                <svg viewBox="0 0 24 24" width="20" height="20">
                                    <path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"></path>
                                </svg>
                            </button>
                        </div>
                        <div class="fav-card-info">
                            <div class="fav-card-title">
                                <a href="${item.url || '#'}">${escapeHtml(item.name)}</a>
                            </div>
                            ${sub ? `<div class="fav-card-subtitle">${sub}</div>` : ''}
                            <div class="fav-card-price">${escapeHtml(item.price || '')}</div>
                        </div>
                        <div class="fav-card-action">
                            <a href="${item.url || '#'}" class="fav-card-add-to-bag">Add to Bag</a>
                        </div>
                    </div>
                `;
            }).join('');

            // Bind remove buttons inside grid
            container.querySelectorAll('.fav-card-remove-btn').forEach(btn => {
                btn.addEventListener('click', (e) => {
                    e.preventDefault();
                    e.stopPropagation();
                    const id = btn.dataset.productId;
                    const card = document.getElementById(`favCard_${id}`);
                    if (card) {
                        card.classList.add('is-removing');
                        setTimeout(() => {
                            NikeWishlist.remove(id);
                            NikeWishlist.renderFavouritesPage();
                        }, 220);
                    } else {
                        NikeWishlist.remove(id);
                        NikeWishlist.renderFavouritesPage();
                    }
                });
            });
        }
    };

    function escapeHtml(str) {
        if (!str) return '';
        return String(str)
            .replace(/&/g, '&amp;')
            .replace(/</g, '&lt;')
            .replace(/>/g, '&gt;')
            .replace(/"/g, '&quot;')
            .replace(/'/g, '&#039;');
    }

    /* =========================================================================
       3. Global Event Delegation & Validation for Product Detail Favourite Button
       ========================================================================= */
    document.addEventListener('click', function (e) {
        // Clear size error notice when choosing any size option
        const sizeOptionBtn = e.target.closest('.size-option');
        if (sizeOptionBtn) {
            const errorNotice = document.getElementById('sizeSelectionError');
            if (errorNotice) errorNotice.style.display = 'none';
        }

        // Click on product detail favourite button
        const detailBtn = e.target.closest('#wishlist-button');
        if (detailBtn) {
            e.preventDefault();

            // Check if sizes exist and require size selection
            const availableSizeBtns = document.querySelectorAll('.size-options .size-option:not(.disabled)');
            if (availableSizeBtns.length > 0) {
                const activeSizeBtn = document.querySelector('.size-options .size-option.active, .size-options .size-option.selected, .size-options .size-option[aria-checked="true"]');
                const selectedVariantId = window.productDetailState?.selectedVariantId || (activeSizeBtn && activeSizeBtn.dataset.variantId);

                if (!selectedVariantId && !activeSizeBtn) {
                    const sizeWrap = document.querySelector('.size-selection');
                    const errorNotice = document.getElementById('sizeSelectionError');
                    if (errorNotice) {
                        errorNotice.style.display = 'block';
                    }
                    if (sizeWrap) {
                        sizeWrap.scrollIntoView({ behavior: 'smooth', block: 'center' });
                    }
                    return; // Strictly block adding to favourites until size is selected!
                }
            }

            // Clean loading state without shake
            detailBtn.classList.add('is-loading');
            detailBtn.disabled = true;

            // Extract selected size and color
            const activeSizeBtn = document.querySelector('.size-options .size-option.active, .size-options .size-option.selected, .size-options .size-option[aria-checked="true"]');
            const sizeLabel = activeSizeBtn ? (activeSizeBtn.querySelector('.size-label')?.textContent.trim() || activeSizeBtn.dataset.size) : '';
            const colorLabel = document.getElementById('selected-color-label')?.textContent.trim() || '';

            // Current main image
            const mainImg = document.getElementById('currentImage')?.src || detailBtn.dataset.productImg;

            const productData = {
                id: detailBtn.dataset.productId,
                name: detailBtn.dataset.productName,
                subtitle: detailBtn.dataset.productSubtitle,
                size: sizeLabel,
                color: colorLabel,
                price: detailBtn.dataset.productPrice,
                img: mainImg,
                url: window.location.href
            };

            setTimeout(() => {
                detailBtn.classList.remove('is-loading');
                detailBtn.disabled = false;
                NikeWishlist.toggle(productData);
            }, 300);

            return;
        }
    });

    // Initialize on DOM ready
    document.addEventListener('DOMContentLoaded', function () {
        NikeToast.init();
        NikeWishlist.updateBadges();
        NikeWishlist.initPageCardStates();
        NikeWishlist.renderFavouritesPage();
    });

    // Expose to window
    window.NikeToast = NikeToast;
    window.NikeWishlist = NikeWishlist;
})();
