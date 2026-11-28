import { test, expect } from '@playwright/test';
import { LoginPage } from '../pages/LoginPage';
import { ProductListPage } from '../pages/ProductListPage';
import { ProductDetailPage } from '../pages/ProductDetailPage';
import { CartPage } from '../pages/CartPage';
import { CheckoutPage } from '../pages/CheckoutPage';
import { OrderPage } from '../pages/OrderPage';

test.describe('E2E Customer Checkout Journey', () => {
  test('Complete user purchase flow: Login -> Browse -> Select Variant -> Cart -> Checkout -> Order Confirmed', async ({ page }) => {
    const loginPage = new LoginPage(page);
    const productListPage = new ProductListPage(page);
    const productDetailPage = new ProductDetailPage(page);
    const cartPage = new CartPage(page);
    const checkoutPage = new CheckoutPage(page);
    const orderPage = new OrderPage(page);

    // 1. Authentication
    await test.step('Customer logs in with valid credentials', async () => {
      await loginPage.goto();
      await loginPage.login('customer@nike.com', 'customer123');
      await loginPage.expectLoggedIn();
    });

    // 2. Catalog & Discovery
    await test.step('Customer browses product catalog', async () => {
      await productListPage.goto();
      await productListPage.expectProductsLoaded();
    });

    // 3. Product Detail & Variant Selection
    await test.step('Customer views product details, selects size and adds to bag', async () => {
      await productListPage.clickFirstProduct();
      await expect(page).toHaveURL(/product-detail|products\//);
      await productDetailPage.selectAvailableSize();
      await productDetailPage.addToCart();
      await productDetailPage.expectAddedToCart();
    });

    // 4. Cart / Shopping Bag
    await test.step('Customer reviews shopping bag', async () => {
      await cartPage.goto();
      await cartPage.expectHasItems();
      await cartPage.proceedToCheckout();
    });

    // 5. Checkout
    await test.step('Customer completes shipping and places order with COD', async () => {
      await expect(page).toHaveURL(/\/checkout/);
      await checkoutPage.fillShippingDetails({
        firstName: 'Văn A',
        lastName: 'Nguyễn',
        recipientName: 'Nguyễn Văn A',
        line1: '123 Lê Lợi, Bến Nghé',
        city: 'TP. Hồ Chí Minh',
        phone: '0901234567'
      });
      await checkoutPage.selectCodPayment();
      await checkoutPage.agreeToTerms();
      await checkoutPage.placeOrder();
    });

    // 6. Order Confirmation
    await test.step('System confirms order with tracking and details', async () => {
      await orderPage.expectOrderConfirmed();
    });
  });
});
