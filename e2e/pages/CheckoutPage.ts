import { type Page, type Locator, expect } from '@playwright/test';
import { BasePage } from './BasePage';

export interface ShippingAddressData {
  firstName?: string;
  lastName?: string;
  recipientName?: string;
  line1?: string;
  city?: string;
  phone?: string;
}

/**
 * Page Object for the Checkout page (/checkout).
 */
export class CheckoutPage extends BasePage {
  readonly firstNameInput: Locator;
  readonly lastNameInput: Locator;
  readonly recipientNameInput: Locator;
  readonly line1Input: Locator;
  readonly cityInput: Locator;
  readonly phoneInput: Locator;
  readonly shippingStandardRadio: Locator;
  readonly shippingExpressRadio: Locator;
  readonly paymentCodRadio: Locator;
  readonly paymentCardRadio: Locator;
  readonly paymentVnPayRadio: Locator;
  readonly termsCheckbox: Locator;
  readonly placeOrderButton: Locator;
  readonly checkoutError: Locator;
  readonly orderSummary: Locator;

  constructor(page: Page) {
    super(page);
    this.firstNameInput = page.locator('#firstNameInput');
    this.lastNameInput = page.locator('#lastNameInput');
    this.recipientNameInput = page.locator('#recipientName');
    this.line1Input = page.locator('#line1');
    this.cityInput = page.locator('#city');
    this.phoneInput = page.locator('#phone');
    this.shippingStandardRadio = page.locator('#delivery-STANDARD');
    this.shippingExpressRadio = page.locator('#delivery-EXPRESS');
    this.paymentCodRadio = page.locator('#pm-cod');
    this.paymentCardRadio = page.locator('#pm-card');
    this.paymentVnPayRadio = page.locator('#pm-vnpay');
    this.termsCheckbox = page.locator('#terms');
    this.placeOrderButton = page.locator('#primary-submit');
    this.checkoutError = page.locator('#checkoutError');
    this.orderSummary = page.locator('#orderSummary');
  }

  async goto() {
    await this.page.goto('/checkout');
    await this.waitForPageReady();
  }

  async fillShippingDetails(data: ShippingAddressData) {
    if (data.firstName && await this.firstNameInput.isVisible()) {
      await this.firstNameInput.fill(data.firstName);
    }
    if (data.lastName && await this.lastNameInput.isVisible()) {
      await this.lastNameInput.fill(data.lastName);
    }
    if (data.recipientName && await this.recipientNameInput.isVisible()) {
      await this.recipientNameInput.fill(data.recipientName);
    }
    if (data.line1 && await this.line1Input.isVisible()) {
      await this.line1Input.fill(data.line1);
    }
    if (data.city && await this.cityInput.isVisible()) {
      await this.cityInput.fill(data.city);
    }
    if (data.phone && await this.phoneInput.isVisible()) {
      await this.phoneInput.fill(data.phone);
    }
  }

  async selectCodPayment() {
    const codTab = this.page.locator('label[for="pm-cod"]');
    if (await codTab.isVisible()) {
      await codTab.click();
    } else {
      await this.paymentCodRadio.check({ force: true });
    }
  }

  async agreeToTerms() {
    const isChecked = await this.termsCheckbox.isChecked();
    if (!isChecked) {
      await this.termsCheckbox.check({ force: true });
    }
  }

  async placeOrder() {
    await this.placeOrderButton.waitFor({ state: 'visible' });
    await expect(this.placeOrderButton).toBeEnabled();
    const responsePromise = this.page.waitForResponse(response =>
      response.url().includes('/api/checkout') && response.status() === 200,
      { timeout: 15000 }
    );
    await this.placeOrderButton.click();
    await responsePromise;
  }
}
