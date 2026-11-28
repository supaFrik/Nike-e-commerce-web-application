import { type Page, type Locator } from '@playwright/test';

/**
 * Base Page Object containing common header, navigation, and notification elements.
 */
export class BasePage {
  readonly page: Page;
  readonly logo: Locator;
  readonly navMenu: Locator;
  readonly cartIcon: Locator;
  readonly loginLink: Locator;
  readonly searchInput: Locator;

  constructor(page: Page) {
    this.page = page;
    this.logo = page.locator('a.logo img, .auth-logo a');
    this.navMenu = page.locator('.nav-menu');
    this.cartIcon = page.locator('.header-action-btn[aria-label*="cart"], .header-action-btn[aria-label*="Giỏ hàng"], a[href="/cart"]');
    this.loginLink = page.locator('a[href="/login"]');
    this.searchInput = page.locator('#searchInput, input[type="search"]');
  }

  async waitForPageReady() {
    await this.page.waitForLoadState('domcontentloaded');
  }
}
