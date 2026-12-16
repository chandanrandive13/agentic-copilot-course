# Lab 09 — reference solution

| File | What it is |
|---|---|
| `agents/test-designer.agent.md` | The agent from step 1. Goes to `.github/agents/test-designer.agent.md` |
| `design-notes-task-creation.example.md` | An example of `docs/design-notes-task-creation.md`: dedupe list first, then BVA, EP, decision table and Gherkin |
| `task-creation-boundaries.ref.ts` | An example of the generated specs: 8 Playwright tests. They pass against the course app |

To run the reference specs, copy them into the suite, run, and delete the copy:

```bash
cd ~/agentic-copilot-course
cp solutions/lab09/task-creation-boundaries.ref.ts tests/web/task-creation-boundaries-ref.spec.ts
npx playwright test tests/web/task-creation-boundaries-ref.spec.ts --reporter=line
rm tests/web/task-creation-boundaries-ref.spec.ts
```

## What to check in your own run

- **Dedupe came first.** The agent listed existing coverage before generating, and the new specs do not repeat the happy path or the empty-title case from `task-creation.spec.ts`.
- **The BVA set for the title is 0, 1, 200, 201.** If it produced only 1 and 200, it did equivalence partitioning and called it BVA.
- **No decision table was invented.** The story has no rule combinations; "not applicable" is the right answer.
- **The specs run green** and leave no tasks behind.

One thing worth knowing if you test due dates: the API reads a `YYYY-MM-DD` date as midnight UTC and compares it with local midnight. In India (UTC+5:30) "today" is accepted, as the story says. In time zones behind UTC, "today" is rejected — a real defect that a boundary test at "today" finds.
