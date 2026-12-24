import { test, expect } from '@playwright/test';

test('Phantom gallery loads 3D on demand and returns to the selected photo', async ({ page }) => {
  const assets: string[] = [];
  page.on('request', request => {
    if (/\/(phantom6|vendor\/three)\//.test(request.url())) assets.push(request.url());
  });
  const name = 'Nike Phantom 6 High Academy';
  await page.goto('/search?query=' + encodeURIComponent(name));
  await page.getByRole('heading', { name, exact: true }).click();
  await expect(page.locator('#product-title')).toHaveText(name);
  const gallery = page.locator('.main-image');
  const image = gallery.locator('#currentImage');
  const canvas = gallery.locator('canvas');
  const model = gallery.getByRole('button', { name: 'Model', exact: true });
  await expect(image).toBeVisible();
  expect(assets).toHaveLength(0);
  await model.click();
  await expect(canvas).toBeVisible();
  await expect(gallery.locator('.gallery-status')).toBeEmpty();
  await expect(image).toBeHidden();
  await expect(gallery.locator('.image-nav-controls')).toBeHidden();
  expect(assets.length).toBeGreaterThan(0);
  const count = assets.length;
  await page.locator('.thumbnail-item').nth(1).click();
  await expect(image).toBeVisible();
  const selected = await image.getAttribute('src');
  await model.click();
  await gallery.getByRole('button', { name: 'Images', exact: true }).click();
  await expect(image).toHaveAttribute('src', selected!);
  expect(assets).toHaveLength(count);
});
