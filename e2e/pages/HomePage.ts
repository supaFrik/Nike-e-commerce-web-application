import { type Page, type Locator } from '@playwright/test';
import { BasePage } from './BasePage';

/**
 * Page Object for the Homepage (/).
 */
export class HomePage extends BasePage {
  readonly heroSection: Locator;
  readonly newAndFeaturedLink: Locator;
  readonly menCategoryLink: Locator;
  readonly womenCategoryLink: Locator;

  constructor(page: Page) {
    super(page);
    this.heroSection = page.locator('main, .hero, .running-section');
    this.newAndFeaturedLink = page.locator('.nav-menu a[href*="/products/list"]').first();
    this.menCategoryLink = page.locator('.nav-menu a[href*="MEN"]');
    this.womenCategoryLink = page.locator('.nav-menu a[href*="WOMEN"]');
  }

  async goto() {
    await this.page.goto('/');
    await this.waitForPageReady();
  }

  async navigateToProductList() {
    await this.newAndFeaturedLink.click();
    await this.page.waitForLoadState('domcontentloaded');
  }
}
