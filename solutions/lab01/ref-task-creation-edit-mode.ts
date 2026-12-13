import { test, expect } from '@playwright/test';
import { TaskFormPage } from './pages/TaskFormPage';   // path as it is once this file is in tests/web/
import { TaskListPage } from './pages/TaskListPage';

// Lab 01 reference answer for the edit-mode prompt (step 2).
// Not run from this folder. To run: copy to tests/web/lab01-ref.spec.ts, run npx playwright test, delete the copy.

test('creates a high-priority task that appears in the list with its badge', async ({ page }) => {
  const list = new TaskListPage(page);
  const form = new TaskFormPage(page);
  const title = `Buy groceries ${Date.now()}`;   // unique, so the test can be re-run

  await list.navigateTo();
  await list.clickNewTask();
  await form.fillTitle(title);
  await form.setPriority('high');

  const created = page.waitForResponse(
    (r) => r.url().includes('/tasks') && r.request().method() === 'POST'
  );
  await form.submit();
  const response = await created;
  expect(response.status(), 'Task creation should succeed').toBe(201);

  const card = list.getTaskByTitle(title);
  await expect(card, 'The new task should be listed').toBeVisible();
  await expect(card.locator('.task-badge.priority-high')).toHaveText('high');

  // Clean up through the API so the test leaves no state behind
  const { id } = await response.json();
  await page.request.delete(`${process.env.API_BASE_URL ?? 'http://localhost:3001'}/tasks/${id}`);
});
