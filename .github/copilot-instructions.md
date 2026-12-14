# Copilot Instructions — Automation Engineering

## Test Framework Rules
- Web UI tests use Playwright with TypeScript, never Selenium
- API tests use pytest with the requests library
- Database tests use pytest with direct SQL, no ORM

## File Naming
- Playwright specs: tests/web/<feature>.spec.ts
- pytest API tests: tests/api/test_<feature>.py

## Code Quality
- Never hardcode URLs — read BASE_URL / API_BASE_URL from the environment
- Never use hard waits (sleep, waitForTimeout); use web-first assertions
- Every test must be independent and leave no state behind

## Test Structure
- Test names state the expected behaviour: test_<action>_<condition>_<expected>
- One logical assertion per test

## Copilot usage policy

- Copilot may be used to write, review and maintain test code, test data generators and test documentation in this repository.
- Copilot must not be given production data, credentials, customer data or anything listed in `.github/copilot-config.yml`.
- Code that Copilot or an agent generates is reviewed by a second person in a pull request before it is merged, exactly like hand-written code.
- Agents get the smallest tool list that does the job. Granting an agent edit, terminal or external-system tools is a reviewed change to its `.agent.md` file.
- Public-code matching is set to Blocked where the account allows it; where the organisation sets it, its policy applies.
- Owner of this policy: the test lead. Review it every quarter, and whenever an agent is given a new tool.
