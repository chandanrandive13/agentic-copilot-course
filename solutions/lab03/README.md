# Lab 03 — reference solution

Use this after you have done Lab 03 yourself, to compare. Your own files stay where they are; nothing here replaces them.

| File | What it is |
|---|---|
| `prompts/review-tests.prompt.md` | The Lab Guide's review prompt with the two improvements Lab 03 asks for: an **evidence rule** (every finding quotes a test name and line, so the review cannot invent problems) and a fixed **output format** (the same four headings, in the same order, for every file — step 4) |
| `prompts/triage-ci-failure.prompt.md` | An example of the second prompt file from step 5: triage of a failing run, with a required output shape and a rule for "nothing to report" |
| `corrected/legacy-task-list.corrected.ts` | `tests/web/legacy-task-list.spec.ts` with every problem below fixed |
| `corrected/legacy_task_checks_corrected.py` | `tests/api/test_legacy_task_checks.py` with every problem below fixed |

The corrected files are named so that Playwright and pytest do **not** run them from this folder. Both pass when placed in the suite (checked against the seeded course database). To try one, copy it next to the original under a test name, run it, then delete the copy:

```bash
cd ~/agentic-copilot-course
cp solutions/lab03/corrected/legacy_task_checks_corrected.py tests/api/test_legacy_corrected.py
python -m pytest tests/api/test_legacy_corrected.py -q      # the API must be running: npm run start:api
rm tests/api/test_legacy_corrected.py
```

To use the reference prompt instead of yours, copy it to `.github/prompts/` under a different name (for example `review-tests-ref.prompt.md`), reload the window and run `/review-tests-ref`.

## The problems a good review finds

The two legacy files pass on purpose. These are the problems planted in them.

## tests/web/legacy-task-list.spec.ts

| # | Problem | Where | Category |
|---|---|---|---|
| W1 | Hardcoded URL `http://localhost:3000/` instead of `baseURL` / `BASE_URL` | both tests, `page.goto` | Maintainability |
| W2 | Hard waits: `waitForTimeout(3000)` and `waitForTimeout(2000)` | both tests | Performance / flakiness |
| W3 | CSS structure selectors (`.task-list li`, `div.task-list-toolbar > select`) instead of `getByRole` / `getByTestId` | both tests | Maintainability |
| W4 | XPath locator `xpath=//ul[@class="task-list"]` | test `filter` | Maintainability |
| W5 | Vague test names: `test list`, `filter` | both tests | Quality |
| W6 | `test list` always passes: `.task-list li` also matches the "No tasks yet." placeholder, so the count is never 0 | test `test list` | Correctness |
| W7 | `filter` selects "completed" but never checks the filtered result; it only asserts the list is visible | test `filter` | Correctness |
| W8 | No page objects, although `tests/web/pages/` exists | file | Maintainability |

## tests/api/test_legacy_task_checks.py

| # | Problem | Where | Category |
|---|---|---|---|
| A1 | Hardcoded URL `http://localhost:3001` instead of the `api_base_url` fixture / `API_BASE_URL` | all three tests | Maintainability |
| A2 | `time.sleep(2)` after the request, for no reason | `test_1` | Performance |
| A3 | Vague test names: `test_1`, `test_tasks`, `test_delete` | all three | Quality |
| A4 | `test_1` creates a task and never deletes it (no teardown; the `created_task` fixture exists for this) | `test_1` | Maintainability / data hygiene |
| A5 | `test_1` checks only the status code, not the returned title or id | `test_1` | Correctness |
| A6 | `test_tasks` prints the body instead of asserting on it | `test_tasks` | Correctness |
| A7 | `test_delete` cannot fail: `try/except Exception: pass` swallows the assertion, and it accepts 200, 204 or 404 | `test_delete` | Correctness |
| A8 | No `auth_headers` / shared fixtures used | file | Maintainability |

The two that are easiest to miss are **W6** and **A7**: tests that pass whatever the application does. A review that found most of W1–W7 and A1–A7, each with a test name or line, and invented nothing, is a good result.
