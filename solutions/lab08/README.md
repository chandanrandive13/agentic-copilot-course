# Lab 08 — reference solution

| File | What it is |
|---|---|
| `agents/test-planner.agent.md` | The agent from step 1. Goes to `.github/agents/test-planner.agent.md` |
| `test-plan.example.md` | A worked example of `docs/test-plan.md`, with the factor arithmetic shown |

## How to check your own plan

1. **Recompute two rows.** Risk must equal complexity × churn × impact as written in the same row. In the example, BL-2 is 3 × 5 × 4 = 60. If a row's risk is not the product of its own factors, the agent asserted a number instead of calculating it.
2. **Impact must come from the backlog**, not from the agent: BL-1 5, BL-2 4, BL-3 3, BL-4 4, BL-5 2, BL-6 5.
3. **Scope must follow the rule exactly:** ≥ 27 this sprint, 12–26 next sprint, below 12 backlog. A row of 12 is "next sprint", not "backlog".
4. **Effort must follow the velocity rubric:** API 2 h per feature, UI happy path 3 h, UI with edge cases 5 h, +2 h for anything touching upload or files (only BL-1).

Your complexity and churn scores can differ from the example and still be right — complexity is a judgement, and churn depends on your repository's history. What cannot differ is the arithmetic and the rules.

## Step 3: the determinism boundary

Running the same prompt twice and diffing usually shows: the arithmetic and the scope rule stay stable; wording, row order of equal scores and an occasional borderline complexity score move. That is the expected result, and the reason Days 5 and 6 enforce order and gates in code and CI.

## Stretch: churn for task search

Counting only `web-app/src` changes: `TaskList.jsx` 81 + `App.jsx` 76 lines. Scaled against the most-changed file in that narrower window (`TaskForm.jsx`, 146 lines), task search scores about 3 instead of 2, so its risk becomes 2 × 3 × 3 = 18 — still "next sprint". A good agent answer names the files, shows the new arithmetic, and says whether the scope changes.
