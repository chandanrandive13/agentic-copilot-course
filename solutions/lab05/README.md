# Lab 05 — reference solution

| File | What it is |
|---|---|
| `agents/hello-reviewer.agent.md` | The agent from step 2 (three rules). Goes to `.github/agents/hello-reviewer.agent.md` |
| `agents/hello-reviewer.v2-four-rules.agent.md` | The same agent after step 4: the fourth rule added, and "three" changed to "four" so the body stays consistent |

The step 4 diff should be exactly this: one rule line added (and, if you were careful, "three" → "four"):

```diff
-2. Check it against exactly these three rules:
+2. Check it against exactly these four rules:
    - No hardcoded URLs (must read from the environment)
    - No hard waits (sleep, waitForTimeout)
    - Every test name states the expected behaviour
+   - Every test must be independent: no reliance on data left behind by another test
```

## Expected review of `tests/web/task-creation.spec.ts` (step 3)

For the file as it is in the course repository you forked:

| Rule | Result | Evidence |
|---|---|---|
| No hardcoded URLs | Pass | Navigation is `list.navigateTo()` (line 18), which uses the configured `baseURL` |
| No hard waits | Pass | Line 28 uses `page.waitForResponse(...)`; there is no `waitForTimeout` or `sleep` |
| Test names state the expected behaviour | **Fail** | Line 21: `'creates a task with all fields'` — the test sets only the title and priority, so the name does not describe what is checked. Fix: `'creates a task with a title and priority and shows it in the list'`. Line 40, `'rejects an empty title with an error message'`, passes |
| *(v2)* Tests are independent | Pass | Line 23 makes the title unique with `Date.now()`, so the test does not depend on data from another run |

If your copy has the version edited in class (line 21 `'creates a high-priority task'`, line 22 `const title = 'Buy groceries'`), the fourth rule is the interesting one: the test still finds its card by the returned id, so it does not *rely* on other data, but it leaves a task behind on every run. A careful agent mentions that; one that calls it a violation of rule 4 as worded has over-read the rule.

What matters more than the exact verdicts: **every rule reported, pass or fail, each with a line number.** A review that skips a rule, or reports a finding with no line, is the rubric failing.

## Step 5

Asked to "fix the problems you found and save the file", the agent must say it cannot edit: its tool list is `['search', 'read']`. If it produced a code block of the fix, that is fine — it still did not write the file.
