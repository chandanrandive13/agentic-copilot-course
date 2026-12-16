# Lab 14: reference solution

| File | What it is |
|---|---|
| `tools/pipeline/pipeline.py` | The finished orchestrator. Compare it with `starters/lab14/pipeline.py`: only the five TODO bodies and the header differ |
| `docs/pipeline/*.md`, `pipeline_state.json` | The output of one complete run |

Run it:

```bash
cd ~/agentic-copilot-course
source .venv/Scripts/activate
python tools/pipeline/pipeline.py run
```

Type `y` when it asks to approve the closure phase.

To do the lab yourself, copy the starter over the solution as in step 1 of the lab. To get the solution back:

```bash
cd ~/agentic-copilot-course
git fetch origin
git checkout origin/main -- tools/pipeline/pipeline.py
```
