*Example only. The wording of your agent's verdict will differ; the last line must not.*

| Criterion | Threshold | Computed value | Result |
|---|---|---|---|
| Pass rate | >= 98% | 32 / 33 = 97.0% | Not met |
| Statement coverage | >= 80% | 93.38% | Met |
| Open P1 defects | 0 | 0 | Met |

Failed test: `tests/api/test_health.py` expects status 201, and the API returns 200.

VERDICT=NO-GO
