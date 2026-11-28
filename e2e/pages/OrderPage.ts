import { type Page, type Locator, expect } from '@playwright/test';
import { BasePage } from './BasePage';

/**
 * Page Object for the Order Details / Confirmation page (/orders/{id}).
 */
export class OrderPage extends BasePage {
  readonly orderPurchaseMeta: Locator;
  readonly orderCodeTotal: Locator;
  readonly orderStatus: Locator;
  readonly recipientSummary: Locator;
  readonly orderItems: Locator;

  constructor(page: Page) {
    super(page);
    this.orderPurchaseMeta = page.locator('.order-purchase-meta');
    this.orderCodeTotal = page.locator('.order-code-total-text');
    this.orderStatus = page.locator('.order-status-green');
    this.recipientSummary = page.locator('.order-shipping-summary, .shipping-recipient');
    this.orderItems = page.locator('.ordered-item-card, .order-item');
  }

  async expectOrderConfirmed() {
    // URL matches /orders/{id}
    await expect(this.page).toHaveURL(/\/orders\/\d+/);
    // Order code and status are visible
    await expect(this.orderPurchaseMeta).toBeVisible({ timeout: 15000 });
    await expect(this.orderStatus).toBeVisible();
    await expect(this.orderStatus).toContainText(/xác nhận|giao|vận chuyển/i);
  }
}
