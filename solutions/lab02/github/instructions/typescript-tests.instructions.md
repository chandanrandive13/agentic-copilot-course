---
applyTo: "tests/web/**"
---

# Copilot Instructions — TypeScript Test Files

## Playwright Rules
- Locators in priority order: getByRole > getByLabel > data-testid > CSS
- Never use XPath or nth-child chains
- Use web-first assertions (await expect(locator).toBeVisible())
- Page Objects live in tests/web/pages/ and expose intent, not selectors
