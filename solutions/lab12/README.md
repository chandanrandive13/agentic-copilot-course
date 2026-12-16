# Lab 12: reference solution

The agent and the green evidence are in their real places:

| File | What it is |
|---|---|
| `.github/agents/closure-agent.agent.md` | The agent from step 2 |
| `reports/pytest-report.json`, `reports/coverage/coverage-summary.json` | The green report set: 33 of 33 tests passed |
| `docs/test-summary-2026-12-16.md` | The GO summary |

`red/` holds the failing set from step 3: `test_health.py` was changed to expect 201 instead of 200, so 32 of 33 tests passed (97.0%) and the verdict is NO-GO.

To check your own agent, compare the numbers and the JSON paths it cites, not the wording.
