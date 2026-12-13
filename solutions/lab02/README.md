# Lab 02 — reference solution

| File | Goes to |
|---|---|
| `github/copilot-instructions.md` | `.github/copilot-instructions.md` |
| `github/instructions/python-tests.instructions.md` | `.github/instructions/python-tests.instructions.md` |
| `github/instructions/typescript-tests.instructions.md` | `.github/instructions/typescript-tests.instructions.md` |
| `ref_test_health_generated.py` | Example answer for step 3 — not to be copied |

The folder is called `github` here (no dot) so these copies are never picked up as live instructions. Your own files in `.github/` stay as they are.

## How to tell the instructions were applied (step 3)

Ask "Generate a test that checks the /health endpoint returns 200" with a file under `tests/api/` open. Compare the reply with `ref_test_health_generated.py`. If the instructions were applied you will see:

- the URL taken from `API_BASE_URL` or the `api_base_url` fixture, not hardcoded;
- type hints on the function, and f-strings;
- a test name of the form `test_<action>_<condition>_<expected>`;
- an assertion message.

Then ask the same question with a file under `tests/web/` open: the reply should be a Playwright test using `getByRole` or `getByTestId` and a web-first assertion — the TypeScript rules, not the Python ones. That difference is what `applyTo` does.

In VS Code you can also check the **References** list under the Chat reply: it names the instruction files that were used.
