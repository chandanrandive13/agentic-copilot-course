import { test, expect, Page } from '@playwright/test';
import { TaskFormPage } from './pages/TaskFormPage';   // path as it is once this file is in tests/web/
import { TaskListPage } from './pages/TaskListPage';

// Lab 09 reference: boundary and partition cases for task creation (see design-notes-task-creation.example.md).
// Deduplicated: the empty-title case (BVA 0) and the happy path are already in tests/web/task-creation.spec.ts.
// Not run from this folder. To run: copy to tests/web/task-creation-boundaries.spec.ts.

const API = process.env.API_BASE_URL ?? 'http://localhost:3001';
// Local calendar dates (en-CA formats as YYYY-MM-DD), so the boundary holds in any time zone.
const daysFromToday = (n: number): string => new Date(Date.now() + n * 86_400_000).toLocaleDateString('en-CA');
const today = (): string => daysFromToday(0);

test.describe('Task creation — boundaries and partitions', () => {
  let form: TaskFormPage;
  let list: TaskListPage;
  const created: number[] = [];

  test.beforeEach(async ({ page }) => {
    list = new TaskListPage(page);
    form = new TaskFormPage(page);
    await list.navigateTo();
    await list.clickNewTask();
  });

  test.afterEach(async ({ request }) => {
    for (const id of created.splice(0)) await request.delete(`${API}/tasks/${id}`);
  });

  async function submitExpectingCreated(page: Page): Promise<number> {
    const response = page.waitForResponse((r) => r.url().includes('/tasks') && r.request().method() === 'POST');
    await form.submit();
    const res = await response;
    expect(res.status(), 'Task creation should succeed').toBe(201);
    const { id } = await res.json();
    created.push(id);
    return id;
  }

  // BVA on title length (1–200): 1 and 200 accepted, 201 rejected. 0 is covered by task-creation.spec.ts.
  test('accepts a 1-character title (minimum)', async ({ page }) => {
    await form.fillTitle('A');
    const id = await submitExpectingCreated(page);
    await expect(page.locator(`[data-task-id="${id}"]`)).toBeVisible();
  });

  test('accepts a 200-character title (maximum)', async ({ page }) => {
    await form.fillTitle('T'.repeat(200));
    const id = await submitExpectingCreated(page);
    await expect(page.locator(`[data-task-id="${id}"]`)).toBeVisible();
  });

  test('rejects a 201-character title with an inline error', async () => {
    await form.fillTitle('T'.repeat(201));
    await form.submit();
    await expect(form.errorMessage).toHaveText('Title must not exceed 200 characters');
  });

  // BVA on due date (not in the past): today accepted, yesterday rejected.
  test('accepts a due date of today (boundary)', async ({ page }) => {
    await form.fillTitle(`Due today ${Date.now()}`);
    await form.setDueDate(today());
    await submitExpectingCreated(page);
  });

  test('rejects a due date of yesterday with an inline error', async () => {
    await form.fillTitle(`Due yesterday ${Date.now()}`);
    await form.setDueDate(daysFromToday(-1));
    await form.submit();
    await expect(form.errorMessage).toContainText('Due date must be today or in the future');
  });

  // EP on priority: one value from each valid partition shows the matching badge.
  for (const priority of ['low', 'medium', 'high'] as const) {
    test(`creates a task with priority ${priority} and shows the ${priority} badge`, async ({ page }) => {
      await form.fillTitle(`Priority ${priority} ${Date.now()}`);
      await form.setPriority(priority);
      const id = await submitExpectingCreated(page);
      await expect(page.locator(`[data-task-id="${id}"] .task-badge.priority-${priority}`)).toHaveText(priority);
    });
  }
});
