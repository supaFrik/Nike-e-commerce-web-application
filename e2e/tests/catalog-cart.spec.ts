import { test, expect } from '@playwright/test';
import { LoginPage } from '../pages/LoginPage';
import { ProductListPage } from '../pages/ProductListPage';
import { ProductDetailPage } from '../pages/ProductDetailPage';
import { CartPage } from '../pages/CartPage';

test.describe('Catalog & Cart Management Flow', () => {
  test.beforeEach(async ({ page }) => {
    // Authenticate customer so cart operations are associated with user
    const loginPage = new LoginPage(page);
    await loginPage.goto();
    await loginPage.login('customer@nike.com', 'customer123');
    await loginPage.expectLoggedIn();
  });

  test('Catalog browsing and product detail inspection', async ({ page }) => {
    const productListPage = new ProductListPage(page);
    await productListPage.goto();
    await productListPage.expectProductsLoaded();

    await productListPage.clickFirstProduct();
    await expect(page).toHaveURL(/product-detail|products\//);

    const productDetailPage = new ProductDetailPage(page);
    await expect(productDetailPage.productName).toBeVisible();
    await expect(productDetailPage.productPrice).toBeVisible();
    await expect(productDetailPage.addToCartButton).toBeVisible();
  });

  test('Add to bag and view cart items', async ({ page }) => {
    const productListPage = new ProductListPage(page);
    await productListPage.goto();
    await productListPage.clickFirstProduct();

    const productDetailPage = new ProductDetailPage(page);
    await productDetailPage.selectAvailableSize();
    await productDetailPage.addToCart();

    const cartPage = new CartPage(page);
    await cartPage.goto();
    await cartPage.expectHasItems();
    await expect(cartPage.totalText).toBeVisible();
  });
});
