import { type Page, type Locator, expect } from '@playwright/test';
import { BasePage } from './BasePage';

/**
 * Page Object for the Authentication / Login page (/login).
 */
export class LoginPage extends BasePage {
  readonly emailInput: Locator;
  readonly passwordInput: Locator;
  readonly submitButton: Locator;
  readonly signInForm: Locator;
  readonly emailError: Locator;
  readonly serverError: Locator;

  constructor(page: Page) {
    super(page);
    this.emailInput = page.locator('#signInEmail');
    this.passwordInput = page.locator('#signInPassword');
    this.submitButton = page.locator('#signInForm button[type="submit"], #signInForm .btn-primary');
    this.signInForm = page.locator('#signInForm');
    this.emailError = page.locator('#signInEmailError');
    this.serverError = page.locator('#serverLoginError');
  }

  async goto() {
    await this.page.goto('/login');
    await this.waitForPageReady();
  }

  async login(email: string, password: string) {
    await this.emailInput.waitFor({ state: 'visible' });
    await this.emailInput.fill(email);
    await this.passwordInput.fill(password);
    await this.submitButton.click();
  }

  async expectLoggedIn() {
    // When logged in, user is redirected to / or profile or previously requested page
    await expect(this.page).not.toHaveURL(/\/login(\?.*)?$/);
  }

  async expectLoginError() {
    await expect(this.page.locator('#signInEmailError, #serverLoginError, .error-message:visible')).toBeVisible();
  }
}
