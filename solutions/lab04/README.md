# Lab 04 — reference solution

| File | What it is |
|---|---|
| `github/copilot-config.yml` | The content exclusion record from step 4 (goes to `.github/copilot-config.yml`). It is documentation: Copilot does not read it. |
| `usage-policy-section.md` | An example of the governance section from step 5, appended to `.github/copilot-instructions.md` |

## Step 2: what a good root-cause answer says

The command points the health test at port 3999, where nothing is listening. The last lines of `reports/failure.txt` are:

```text
E   requests.exceptions.ConnectionError: HTTPConnectionPool(host='localhost', port=3999): Max retries exceeded with url: /health
    (Caused by NewConnectionError(... Failed to establish a new connection: ... Connection refused))
FAILED tests/api/test_health.py::test_health_returns_200 - requests.exception...
```

A good answer from `copilot -p` says, in substance:

- **Root cause:** the test could not connect at all — connection refused on `localhost:3999`. No API is running on that port. It is an environment problem, not a product bug and not a test bug.
- **Fix:** start the API (`npm run start:api`, which listens on 3001) and point the test at it with `API_BASE_URL=http://localhost:3001`, or unset `API_BASE_URL` so the fixture's default is used.

An answer that suggests changing the test's assertion, or retrying with a longer timeout, has misread the failure.

## Step 3

There is no file to compare: the answer is the setting on `https://github.com/settings/copilot`. "Suggestions matching public code" should be **Blocked**; if your organisation sets it, write down its value and that the organisation controls it.
