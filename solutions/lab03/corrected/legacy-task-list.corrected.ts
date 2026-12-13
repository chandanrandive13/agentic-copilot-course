import { test, expect } from '@playwright/test';
import { TaskListPage } from './pages/TaskListPage';   // path as it is once this file is in tests/web/

// Reference answer for Lab 03: tests/web/legacy-task-list.spec.ts, corrected.
// Fixes W1–W8 from the review (see solutions/lab03/README.md).
// The file name does not end in .spec.ts, so Playwright does not run it from here.

test.describe('Task list', () => {
  test('shows the seeded tasks as cards and no empty placeholder', async ({ page }) => {
    const list = new TaskListPage(page);
    await list.navigateTo();                                   // W1: baseURL, not a hardcoded URL

    const cards = page.getByTestId('task-card');               // W3/W4: test ids, no CSS or XPath
    await expect(cards.first()).toBeVisible();                 // W2: web-first wait, no waitForTimeout
    await expect(page.getByTestId('task-empty')).toHaveCount(0); // W6: the placeholder no longer counts as a task
  });

  test('status filter "completed" shows only completed tasks', async ({ page }) => {
    const list = new TaskListPage(page);                       // W8: page object
    await list.navigateTo();
    await list.filterByStatus('completed');

    const cards = page.getByTestId('task-card');
    await expect(cards.first()).toBeVisible();
    for (const card of await cards.all()) {                    // W7: assert the filtered result itself
      await expect(card).toHaveClass(/status-completed/);
    }
  });
});
