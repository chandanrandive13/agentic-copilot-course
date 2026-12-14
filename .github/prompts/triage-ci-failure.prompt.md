---
description: Triage a failing test run — classify each failure and propose the next action
---

# Prompt: Triage a CI Failure

Use the failure output the user pastes or names (a log, a pytest or Playwright report).

For each failing test:

1. **Classify** it as exactly one of: product bug, test bug, environment/data
   problem, or flaky. Give the line of output that supports the classification.
2. **Root cause**: one sentence, naming the file and line where you can.
3. **Next action**: the smallest change that would confirm or fix it, and who
   should own it (product team, test owner, or environment owner).

## Rules

- Never call a failure flaky unless the output shows it passing and failing on the
  same code, or a timing or ordering dependency you can point to.
- Do not propose fixes to application code for a failure you classified as a test bug.
- If the output is not enough to classify a failure, say "insufficient evidence"
  and name the one piece of information you need.

## Output format

A table with the columns Test | Class | Evidence | Root cause | Next action | Owner,
then one line: the number of failures in each class.
If nothing failed, write "No failures to triage."
