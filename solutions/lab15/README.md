# Lab 15: reference solution

| File | What it is |
|---|---|
| `.github/workflows/agent-gate.yml` | The workflow with all the TODOs done. It runs only on pull requests |
| `scripts/evidence.sh`, `scripts/verdict.sh`, `scripts/merge-gate.sh` | The local gate. These are shell scripts: run them with `bash` |
| `solutions/lab15/gate-summary.GO.example.md` | What a GO verdict file looks like |
| `solutions/lab15/gate-summary.NO-GO.example.md` | What a NO-GO verdict file looks like |

There is no `gate/gate-summary.md` in the repository on purpose: a verdict only counts for the code it judged, so you always make your own with `bash scripts/verdict.sh`.

| Run | Result |
|---|---|
| Broken test, NO-GO verdict | `MERGE BLOCKED: the verdict is NO-GO, not GO.` |
| `VERDICT=GO` typed by hand | `MERGE BLOCKED: the verdict says GO, but 1 test(s) fail.` |
| Test fixed, old verdict kept | `MERGE BLOCKED: code changed after the verdict.` |
| Test fixed, new verdict | `MERGED` |

To run the lab a second time, delete the old branch first: `git checkout main`, then `git branch -D gate-test`.
