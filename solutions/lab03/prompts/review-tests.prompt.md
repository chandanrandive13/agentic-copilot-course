---
description: Review the open test files for correctness, quality, maintainability and performance
---

# Prompt: Review Automation Tests

Review the currently open test file(s) for:

**Correctness**
- Does each test actually test what its name says?
- Are there assertions that would still pass if the feature were broken?
- Is any assertion swallowed (for example inside try/except) or so loose it cannot fail?

**Quality**
- Are tests independent — no shared mutable state?
- Do they clean up after themselves?
- Any hardcoded values that belong in environment variables or fixtures?

**Maintainability**
- Could a new joiner tell what the test does from its name and assertions alone?
- Any duplicated pattern that should become a shared fixture or page object?
- Are locators stable (getByTestId, getByRole) rather than CSS structure or XPath?

**Performance**
- Any unnecessary waits or sleeps?

## Evidence rule

Report only problems you can point to in the file. Every finding must quote the
test name and the line it is on. If you cannot quote it, do not report it.

## Output format

Use exactly these four headings, in this order, for every file:
`## Correctness`, `## Quality`, `## Maintainability`, `## Performance`.

Under each heading, one row per issue in a table with the columns
Test / line | Problem | Corrected code.

If a category has no issues, write "No issues found." under its heading rather
than leaving it out.
