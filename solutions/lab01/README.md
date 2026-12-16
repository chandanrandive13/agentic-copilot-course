# Lab 01 — reference solution

Copilot's output differs from run to run, so there is no single right answer. These are good answers to the three prompts, plus an example scoring sheet. Compare them with what each surface gave you.

| File | Prompt it answers |
|---|---|
| `ref_task_creation_api.py` | Step 1 (inline chat: POST /tasks returns 201, title and positive id) and step 3 (Copilot Chat: the four validation tests) |
| `ref-task-creation-edit-mode.ts` | Step 2 (edit mode: create a high-priority task and check its badge) |

Both files are named so the normal test run ignores them. They pass against the course app. To run one, copy it into the suite under a test name, run it, then delete the copy:

```bash
cd ~/agentic-copilot-course
cp solutions/lab01/ref_task_creation_api.py tests/api/test_lab01_ref.py
python -m pytest tests/api/test_lab01_ref.py -q          # the API must be running: npm run start:api
rm tests/api/test_lab01_ref.py
```

## What to look for in your own outputs

- **Every value from the prompt is asserted.** Step 1 asks for three things (201, the title, a positive integer id); answers that check only the status code are incomplete.
- **The URL comes from the environment** (`API_BASE_URL`, or the `api_base_url` fixture in `tests/api/conftest.py`), never a hardcoded `http://localhost:3001`.
- **The test cleans up** the task it created.
- **The Playwright test waits for the POST response**, not a fixed time, and finds the new card by a unique title or the returned id.
- **Step 4 (agent mode):** "find any failing tests and fix them" — on a fresh copy of the course repository the API suite passes, so a good agent run reports that nothing failed and changes nothing. An agent that "fixes" passing tests is a finding in itself.

## Example scoring sheet (step 5)

| Surface | Quality 1–5 | Manual fixes needed | When I would choose it again |
|---|---|---|---|
| Inline chat | 3 | Added the title and id assertions; replaced a hardcoded URL | A single small test inside a file I already have open |
| Edit mode | 4 | Made the title unique so the test re-runs | A change across a page object and a spec, reviewed as a diff |
| Copilot Chat | 5 | None — the numbered specification was followed exactly | When I can state exactly what I want |
| Agent mode | 4 | None, but it ran more commands than needed | Open-ended work: run, read the failures, fix, re-run |
