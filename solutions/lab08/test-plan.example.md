# Test plan — sprint 2026-S15

*Example output of the test-planner agent (Lab 08 reference solution). Churn comes from your own repository's git history, so your churn scores — and some risk values — will differ. What must match is the method: every risk is visibly the product of its three factors, and the scope rule is applied exactly.*

## Inputs

- Backlog: `get_backlog` → 6 items, sprint 2026-S15, with `business_impact` 1–5.
- Churn: `get_git_churn` (30 days). Lines changed in application code, by area:

| Area | Lines changed | Churn score |
|---|---|---|
| `api/routes/tasks.js` (most changed — scored 5) | 178 | 5 |
| `web-app/src/components/TaskForm.jsx` | 146 | 4 |
| `db/` (schema.sql 46 + seed.js 84) | 130 | 4 |
| `web-app/src/components/TaskList.jsx` | 81 | 2 |
| `web-app/src/App.jsx` | 76 | 2 |

Churn score = round(lines ÷ 178 × 5), minimum 1. Documentation, lab guides, `package-lock.json` and tests are left out: they are not the code under test. An item takes the score of the most-changed area it touches.

## Ranked plan

| Item | Complexity | Churn | Impact | Risk | Effort h | Scope |
|---|---|---|---|---|---|---|
| BL-1 Attachments upload | 5 | 5 | 5 | 5 × 5 × 5 = **125** | 2 + 5 + 2 = **9** | This sprint |
| BL-6 Login rate-limiting | 4 | 5 | 5 | 4 × 5 × 5 = **100** | 2 + 5 = **7** | This sprint |
| BL-4 Due-date reminders | 4 | 5 | 4 | 4 × 5 × 4 = **80** | 2 + 3 = **5** | This sprint |
| BL-2 Bulk delete | 3 | 5 | 4 | 3 × 5 × 4 = **60** | 2 + 5 = **7** | This sprint |
| BL-5 CSV export | 3 | 2 | 2 | 3 × 2 × 2 = **12** | **5** | Next sprint |
| BL-3 Task search | 2 | 2 | 3 | 2 × 2 × 3 = **12** | **5** | Next sprint |

Scope rule: risk ≥ 27 this sprint; 12–26 next sprint; below 12 backlog. This sprint: 4 items, 28 hours.

### Why each factor

- **BL-1:** complexity 5 — new upload flow in create and edit, type and size limits, scanning. Touches `TaskForm.jsx` (4) and the tasks API (5) → churn 5. Effort: API tests 2 h + UI with edge cases 5 h + 2 h for upload/files.
- **BL-6:** complexity 4 — lockout timing, the 15-minute window and unlock by reset. Server-side, in the API (5). Effort: API 2 h + UI with edge cases 5 h (inline message).
- **BL-4:** complexity 4 — a scheduled digest, per-user opt-out, overdue flag. Database and API (5). Effort: API 2 h + UI happy path 3 h (the overdue flag).
- **BL-2:** complexity 3 — multi-select and one confirm dialog; archived tasks excluded. `TaskList.jsx` (2) and the delete route (5) → 5. Effort: API 2 h + UI with edge cases 5 h.
- **BL-5:** complexity 3 — RFC 4180 quoting and a UTF-8 BOM are easy to get wrong. Client-side only, `TaskList.jsx` / `App.jsx` → 2. Effort: UI with edge cases 5 h.
- **BL-3:** complexity 2 — client-side filter with debounce and an empty state. `TaskList.jsx` / `App.jsx` → 2. Effort: UI with edge cases 5 h.

## Coverage focus for the design agent

1. BL-1 attachments: count and size boundaries (5/6 files, 5 MB / just over), allowed and rejected types, rejection before upload, create and edit flows.
2. BL-6 rate-limiting: the 5th and 6th failed login, the 15-minute window, unlock by password reset.
3. BL-4 reminders: the 48-hour window boundaries, opt-out, the overdue flag in the list.
4. BL-2 bulk delete: archived tasks excluded, cancel in the confirm dialog deletes nothing.
