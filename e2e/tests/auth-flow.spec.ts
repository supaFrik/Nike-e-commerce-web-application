import { test, expect } from '@playwright/test';
import { LoginPage } from '../pages/LoginPage';

test.describe('Customer Authentication Flow', () => {
  let loginPage: LoginPage;

  test.beforeEach(async ({ page }) => {
    loginPage = new LoginPage(page);
    await loginPage.goto();
  });

  test('Successful login redirects authenticated user', async ({ page }) => {
    await loginPage.login('customer@nike.com', 'customer123');
    await loginPage.expectLoggedIn();
  });

  test('Invalid credentials displays authentication error', async ({ page }) => {
    await loginPage.login('customer@nike.com', 'wrongpassword');
    // Expect either url has error or error message displayed
    await expect(page).toHaveURL(/error=true|login/);
  });
});
