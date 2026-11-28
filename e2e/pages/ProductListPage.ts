import { type Page, type Locator, expect } from '@playwright/test';
import { BasePage } from './BasePage';

/**
 * Page Object for the Product Catalog / List page (/products/list).
 */
export class ProductListPage extends BasePage {
  readonly productCards: Locator;
  readonly productLinks: Locator;

  constructor(page: Page) {
    super(page);
    this.productCards = page.locator('.product-card, [data-testid="product-card"]');
    this.productLinks = page.locator('.product-card a[href*="product-detail"], [data-testid="product-card-img-link-overlay"], a.product-card__img-link-overlay');
  }

  async goto(categoryId?: number) {
    const url = categoryId ? `/products/list?categoryId=${categoryId}` : '/products/list';
    await this.page.goto(url);
    await this.waitForPageReady();
  }

  async expectProductsLoaded() {
    await expect(this.productCards.first()).toBeVisible({ timeout: 10000 });
    const count = await this.productCards.count();
    expect(count).toBeGreaterThan(0);
  }

  async clickFirstProduct() {
    await this.productLinks.first().waitFor({ state: 'visible', timeout: 10000 });
    await this.productLinks.first().click();
    await this.page.waitForLoadState('domcontentloaded');
  }
}
