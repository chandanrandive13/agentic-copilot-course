# Design notes — task creation

*Reference version from the trainer's repository. If you generated your own in class, yours is kept when you pull.*

## 1. Existing coverage (dedupe first)

Found before generating anything:

| File | Already covers |
|---|---|
| `tests/web/task-creation.spec.ts` | Happy path (create a task, see it in the list); empty title rejected with "Title is required" |
| `tests/api/test_task_creation.py` | API: 201 and id; missing title, 201-character title, past due date and invalid priority all return 400; default priority is medium |
| `tests/api/test_task_crud.py` | API: list, filter, search, get, update, delete |

So the new UI specs do **not** repeat the happy path or the empty title. They add the boundaries and partitions the UI does not yet cover.

## 2. Boundary value analysis

From `api/openapi.yaml` (`title: minLength 1, maxLength 200`; `due_date: format date`, not in the past per the story):

| Field | Below min | Min | Max | Above max |
|---|---|---|---|---|
| title length | 0 → rejected *(already covered)* | 1 → accepted | 200 → accepted | 201 → rejected |
| due date | yesterday → rejected | today → accepted | — (no upper limit) | — |

For a 1–200 title the set is **0, 1, 200, 201**. A table with only 1 and 200 is equivalence partitioning, not BVA.

## 3. Equivalence partitions

| Field | Valid partitions | Invalid partitions |
|---|---|---|
| title | 1–200 characters | empty; over 200 characters; whitespace only |
| due date | empty (optional); today or later | before today; not a date |
| priority | low; medium; high; omitted (defaults to medium) | any other value (API only — the UI offers a fixed list) |

## 4. Decision table

The story has no combination of rules (no role × state × action), so there is no decision table to reduce. The agent should say so rather than invent one.

## 5. Gherkin

```gherkin
Feature: Create a task

  Scenario: Shortest allowed title
    Given I open the new task form
    When I enter a title of 1 character and submit
    Then the task is created and shown in the list

  Scenario: Longest allowed title
    When I enter a title of 200 characters and submit
    Then the task is created and shown in the list

  Scenario: Title one character too long
    When I enter a title of 201 characters and submit
    Then I see "Title must not exceed 200 characters" and no task is created

  Scenario: Due date in the past
    When I set the due date to yesterday and submit
    Then I see "Due date must be today or in the future"

  Scenario Outline: Each priority shows its badge
    When I create a task with priority <priority>
    Then its card shows the <priority> badge
    Examples:
      | priority |
      | low      |
      | medium   |
      | high     |
```

## 6. Playwright specs

`tests/web/task-creation-boundaries.spec.ts` (in this folder as `task-creation-boundaries.ref.ts`): 8 tests, page objects, `data-testid` locators, no hard waits, every created task deleted in `afterEach`.
