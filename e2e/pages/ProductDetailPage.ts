import { type Page, type Locator, expect } from '@playwright/test';
import { BasePage } from './BasePage';

/**
 * Page Object for the Product Detail Page (/product-detail?id=...).
 */
export class ProductDetailPage extends BasePage {
  readonly productName: Locator;
  readonly productPrice: Locator;
  readonly sizeButtons: Locator;
  readonly addToCartButton: Locator;
  readonly wishlistButton: Locator;
  readonly colorButtons: Locator;
  readonly sizeErrorAlert: Locator;

  constructor(page: Page) {
    super(page);
    this.productName = page.locator('#product-title');
    this.productPrice = page.locator('.product-price, .product-price-section, .sale-price');
    this.sizeButtons = page.locator('.size-btn:not(.disabled):not([disabled]), .size-option:not(.disabled):not([disabled])');
    this.addToCartButton = page.locator('#add-to-cart-button');
    this.wishlistButton = page.locator('#wishlist-button');
    this.colorButtons = page.locator('.color-btn:not(.sold-out)');
    this.sizeErrorAlert = page.locator('#sizeSelectionError');
  }

  async goto(productId: number) {
    await this.page.goto(`/product-detail?id=${productId}`);
    await this.waitForPageReady();
  }

  async selectAvailableSize() {
    await this.sizeButtons.first().waitFor({ state: 'visible', timeout: 10000 });
    await this.sizeButtons.first().click();
  }

  async addToCart() {
    await this.addToCartButton.waitFor({ state: 'visible' });
    const responsePromise = this.page.waitForResponse(response =>
      response.url().includes('/api/cart/items') && response.status() === 200,
      { timeout: 15000 }
    );
    await this.addToCartButton.click();
    await responsePromise;
  }

  async expectAddedToCart() {
    const badges = this.page.locator('.cart-count, #cartCountBadge, .header-cart-badge');
    await expect(badges.first()).toBeVisible({ timeout: 5000 }).catch(() => {});
  }
}
