import { type Page, type Locator, expect } from '@playwright/test';
import { BasePage } from './BasePage';

/**
 * Page Object for the Shopping Bag / Cart page (/cart).
 */
export class CartPage extends BasePage {
  readonly cartItems: Locator;
  readonly emptyCartMessage: Locator;
  readonly subtotalText: Locator;
  readonly totalText: Locator;
  readonly checkoutButton: Locator;
  readonly quantityIncreaseButtons: Locator;
  readonly quantityDecreaseButtons: Locator;
  readonly removeItemButtons: Locator;

  constructor(page: Page) {
    super(page);
    this.cartItems = page.locator('.cart-item');
    this.emptyCartMessage = page.locator('#emptyCart, .empty-cart');
    this.subtotalText = page.locator('#subtotalAmount');
    this.totalText = page.locator('#totalAmount');
    this.checkoutButton = page.locator('#checkoutBtn');
    this.quantityIncreaseButtons = page.locator('button[data-quantity-delta="1"]');
    this.quantityDecreaseButtons = page.locator('button[data-quantity-delta="-1"]');
    this.removeItemButtons = page.locator('button[data-remove-cart-item]');
  }

  async goto() {
    await this.page.goto('/cart');
    await this.waitForPageReady();
  }

  async expectHasItems() {
    await expect(this.cartItems.first()).toBeVisible({ timeout: 10000 });
    const count = await this.cartItems.count();
    expect(count).toBeGreaterThan(0);
  }

  async proceedToCheckout() {
    await this.checkoutButton.waitFor({ state: 'visible' });
    await this.checkoutButton.click();
    await this.page.waitForLoadState('domcontentloaded');
  }
}
