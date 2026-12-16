# Test summary: NO-GO

*Reference version of the closure-agent's output (Lab 12). The figures come from the report files named below.*

## Stakeholder page

**Verdict: NO-GO**

| Criterion | Threshold | Computed value | Result | Evidence |
|---|---|---|---|---|
| Pass rate | >= 98% | 32 / 33 = 97.0% | **Not met** | `reports/pytest-report.json` → `summary.passed`, `summary.total` |
| Statement coverage | >= 80% | 226 / 242 = 93.38% | Met | `reports/coverage/coverage-summary.json` → `total.statements.pct` |
| Open P1 defects | 0 | 0 | Met | `docs/defects.md` is absent, which the exit criteria count as zero |

The release is blocked by one criterion: the pass rate is 97.0%, below 98%.

- **Blocking criterion:** pass rate
- **Evidence:** `summary.failed` = 1 in `reports/pytest-report.json`
- **Owner:** QE team (lead: QE lead), from `docs/component-owners.md`. The fault is in the test, under `tests/api/`, not in the API.

## QA appendix

| Failed test | Message | Evidence |
|---|---|---|
| `tests/api/test_health.py::test_health_returns_200` | AssertionError: Expected 201, got 200: {"status":"ok","service":"task-manager-api","time":"2026-12-16T03:04:50.185Z"} | `tests[].outcome` = "failed" |
