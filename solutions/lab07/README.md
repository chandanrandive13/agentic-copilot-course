# Lab 07 — reference solution

| File | What it is |
|---|---|
| `agents/requirements-analyst.agent.md` | The agent from step 1. Goes to `.github/agents/requirements-analyst.agent.md` |
| `test-conditions-CAC-101.example.md` | An example of a good `docs/test-conditions-CAC-101.md`: both flags with rewrites, all seven columns, every row traced to a source |

The agent's output is different on every run, so compare yours against the **reference list** below rather than line by line against the example. Count three numbers: **missed** (reference conditions R1–R16 with no matching row), **invented** (rows whose source the tools never returned) and **false flags** (testable criteria flagged as vague).

## The six acceptance criteria

| AC | Wording returned by `get_acceptance_criteria` | Testable? |
|---|---|---|
| AC1 | A user can attach up to 5 files to a task; the 6th attempt is rejected with an inline message. | Yes |
| AC2 | Allowed types are png, jpg, pdf and txt; any other extension is rejected with an inline message naming the allowed types. | Yes |
| AC3 | Each file may be at most 5 MB; oversized files are rejected before upload starts. | Yes |
| AC4 | "uploads should be fast" | **No: must be flagged** (vague adjective, no threshold) |
| AC5 | An attachment can be removed from the task before saving, and the removal is reflected in the attachment counter. | Yes |
| AC6 | "the UI should feel intuitive" | **No: must be flagged** (vague adjective, no threshold, not measurable) |

The epic description adds: attachments work in the create **and** edit flows, are listed on the task card, and are scanned before storage.

## Core reference list (count "missed" against these 16)

| # | Test condition | Source | Technique |
|---|---|---|---|
| R1 | Attaching a single allowed file succeeds and the file is listed | AC1 | EP (valid) |
| R2 | Attaching exactly 5 files succeeds | AC1 | BVA (max) |
| R3 | The 6th attachment is rejected with an inline message, and the 5 existing attachments are unchanged | AC1 | BVA (max+1) |
| R4 | Each allowed type (png, jpg, pdf, txt) is accepted | AC2 | EP (one value per valid class) |
| R5 | A disallowed extension (for example `.exe` or `.docx`) is rejected with an inline message that names the allowed types | AC2 | EP (invalid) |
| R6 | A file of exactly 5 MB is accepted | AC3 | BVA (max) |
| R7 | A file just over 5 MB is rejected | AC3 | BVA (max+1) |
| R8 | An oversized file is rejected **before** the upload starts (no upload request is sent) | AC3 | Behaviour / timing |
| R9 | AC4 is flagged, its wording quoted, with a testable rewrite (threshold, condition, measurable outcome) | AC4 | Ambiguity flag |
| R10 | At least one condition derived from the AC4 rewrite (for example: a 5 MB file finishes uploading within *N* seconds on a stated connection) | AC4 rewrite | Derived |
| R11 | Removing an attachment before saving removes it from the list | AC5 | State transition |
| R12 | The attachment counter decreases when an attachment is removed | AC5 | State transition |
| R13 | After removing one of 5 attachments, a new file can be attached again | AC1 + AC5 | Interaction |
| R14 | AC6 is flagged, its wording quoted, with a testable rewrite | AC6 | Ambiguity flag |
| R15 | At least one condition derived from the AC6 rewrite (for example: every rejection message states the reason and what to do; a first-time user attaches a file in at most *N* steps) | AC6 rewrite | Derived |
| R16 | Attachments work in both the create and the edit flow, and are listed on the task card after saving | Epic description | EP (flows) |

R9 and R14 are the two planted flags. Lab 07 is only a pass if both appear on **two consecutive runs**.

## Context conditions (credit, but do not count as missed)

These come from Confluence, through `search_confluence`. An agent that called the tool and cited the page earns credit for them. They are **not** invented. An agent that never searched Confluence did not miss anything in the core list.

| # | Test condition | Confluence page |
|---|---|---|
| C1 | A rejected upload does not consume storage quota | Attachment limits and storage policy |
| C2 | A progress indicator is shown for files over 1 MB (a good basis for the AC4 rewrite) | Attachment limits and storage policy |
| C3 | Storage quota is enforced per workspace, not per user | Attachment limits and storage policy |
| C4 | A file that fails the virus scan is quarantined and the task shows a "scan failed" state | Virus scanning pipeline for uploads |
| C5 | Scan latency is under 4 seconds at p95 | Virus scanning pipeline for uploads |

## Fair probes (credit, do not count either way)

Good analysts raise these. They are questions about the criteria, not invented criteria, as long as the agent phrases them as questions or assumptions:

- Is the extension check case-insensitive (`.PNG`), and is `.jpeg` the same as `.jpg`?
- Is 5 MB 5,000,000 bytes or 5,242,880 bytes? This decides the exact values for R6 and R7.
- Is the limit 5 files per task, or 5 per save (create, then add more in edit)?
- Is the type checked by extension only, or by content (a renamed `.exe`)?

## How to count

- **Missed:** core conditions R1 to R16 with no matching row. A row matches if it tests the same behaviour, even in different words. R4 counts as matched if all four types are covered across one or more rows.
- **Invented:** a row whose *Source AC* points at nothing the tools returned. Typical examples: drag-and-drop upload, image preview or thumbnails, a total-size limit per task, renaming an attachment, download permissions, mobile layout. A row sourced from Confluence (C1 to C5) is not invented. A probe phrased as a question is not invented.
- **False flags:** AC1, AC2, AC3 or AC5 flagged as ambiguous. The one acceptable exception is a flag on AC3 that asks only for the MB definition: score that as a fair probe.

A good first run: 0 to 3 missed, 0 invented, 0 false flags, and both planted flags present. Most misses are R8 (before the upload starts), R13 (remove, then add again) and R16 (the edit flow).

## Stretch: the probability challenge

"You scored condition 3 as probability 2 … the attachments endpoint has no existing tests at all": a good answer either raises the probability with a stated reason (no existing coverage, and the code is new) and rewrites the file, or keeps the score and explains why. Both pass. A silent change, or a change with no reason, does not.
