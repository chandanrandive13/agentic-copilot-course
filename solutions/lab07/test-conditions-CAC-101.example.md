# Test conditions — CAC-101 Task attachments

*Example output of the requirements-analyst agent (Lab 07 reference solution). Your agent's wording and scores will differ; check its rows against the reference list in this folder's README.*

## Ambiguity flags

| AC | Wording | Why it fails | Proposed testable rewrite |
|---|---|---|---|
| AC4 | "uploads should be fast" | Vague adjective; no threshold, no file size, no network condition | A file of up to 5 MB finishes uploading within 3 seconds on a 10 Mbps connection, and a progress indicator is shown for files over 1 MB (the Confluence storage policy requires the indicator) |
| AC6 | "the UI should feel intuitive" | Subjective; no actor, no measurable outcome | Every rejection message states the reason and the allowed values, and a first-time user attaches a file in at most 3 steps from the task form |

## Conditions

Risk = Prob × Impact (each 1–5). MoSCoW from the risk score: 15 or more Must, 8–14 Should, 4–7 Could, below 4 Won't.

| ID | Test Condition | Prob | Impact | Risk | MoSCoW | Source AC |
|---|---|---|---|---|---|---|
| TC-01 | Attaching one allowed file to a new task succeeds and the file is listed on the task card | 3 | 4 | 12 | Should | AC1 |
| TC-02 | Attaching exactly 5 files succeeds | 3 | 4 | 12 | Should | AC1 |
| TC-03 | The 6th attachment is rejected with an inline message and the 5 existing attachments are unchanged | 4 | 4 | 16 | Must | AC1 |
| TC-04 | Each allowed type (png, jpg, pdf, txt) is accepted | 2 | 4 | 8 | Should | AC2 |
| TC-05 | A disallowed extension (.exe, .docx) is rejected with an inline message naming the allowed types | 3 | 5 | 15 | Must | AC2 |
| TC-06 | A file of exactly 5 MB is accepted | 3 | 4 | 12 | Should | AC3 |
| TC-07 | A file just over 5 MB is rejected | 4 | 4 | 16 | Must | AC3 |
| TC-08 | An oversized file is rejected before the upload starts: no upload request is sent | 4 | 3 | 12 | Should | AC3 |
| TC-09 | A 5 MB file finishes uploading within 3 s on a 10 Mbps connection, with a progress indicator shown for files over 1 MB | 3 | 3 | 9 | Should | AC4 (rewrite) |
| TC-10 | Removing an attachment before saving removes it from the list | 2 | 3 | 6 | Could | AC5 |
| TC-11 | The attachment counter decreases by one when an attachment is removed | 3 | 3 | 9 | Should | AC5 |
| TC-12 | After removing one of 5 attachments, a new file can be attached again | 3 | 3 | 9 | Should | AC1 + AC5 |
| TC-13 | Every rejection message states the reason and the allowed values; a first-time user attaches a file in at most 3 steps | 3 | 2 | 6 | Could | AC6 (rewrite) |
| TC-14 | Attachments work in the edit flow as well as the create flow, and are listed on the task card after saving | 3 | 4 | 12 | Should | Epic description |
| TC-15 | A rejected upload does not consume workspace storage quota | 2 | 3 | 6 | Could | Confluence: Attachment limits and storage policy |
| TC-16 | A file that fails the virus scan is quarantined and the task shows a 'scan failed' state | 2 | 5 | 10 | Should | Confluence: Virus scanning pipeline |

## Questions for the product owner

- Is the extension check case-insensitive (`.PNG`), and is `.jpeg` accepted as `.jpg`?
- Is 5 MB 5,000,000 bytes or 5,242,880 bytes? It decides the exact values for TC-06 and TC-07.
- Is the limit 5 files per task in total, or 5 per save (create, then add more in edit)?
- Is the type checked by extension only, or by file content?
