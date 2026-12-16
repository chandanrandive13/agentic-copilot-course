# Agentic AI for Automation Engineers with GitHub Copilot
# Lab Guide — Day 5

*Day 5 · 9:00–13:00 · Lab 13 (trainer demo), Lab 15, then Lab 14 · Orchestration and the CI merge gate*

> **How to use this guide**
> Each lab has an objective, prerequisites, numbered steps, a validation checklist
> and a summary. Complete them **in order** — every lab builds on an artefact
> created earlier, and Lab 15 uses the closure agent from Lab 12.
> Blocks marked **PROMPT** are text you type into Copilot Chat. Fenced code blocks are
> either shell commands or the exact contents of a file you are creating — the line
> above each one says which.
> All commands are written for bash. On **Windows 11** run them in **Git Bash**
> (installed with Git for Windows); they work as written, with one difference —
> activating the Python virtual environment is `source .venv/Scripts/activate`
> on Windows instead of `source .venv/bin/activate` (macOS/Linux).
> The course folder is **`~/agentic-copilot-course`** on every machine. If a command says a file
> or folder is not found, run `cd ~/agentic-copilot-course` first, then try it again.

| Order today | Lab | Title | Minutes |
|---|---|---|---|
| 1 | **Lab 13** | Orchestrate the Fleet with a Coordinator Agent (trainer demo; repeat it yourself later) | 20 |
| 2 | **Lab 15** | Gate a Merge with an Agent's Verdict (your own machine, then a trainer demo on GitHub) | 80 |
| 3 | **Lab 14** | Write the Framework-Free Orchestrator (finish at home if needed) | 60 |

Do **Lab 15 before Lab 14**. Both run on your own machine: you do not need a fork and you do not push anything.

## Start of Day 5: take the trainer's version (3 minutes)

This replaces your local files with the course repository, which has every lab up to Lab 15 solved, plus the starters for Labs 14 and 15. You can still do Lab 14 yourself: step 1 copies the starter over the solution. Your own work is saved first, on a local backup branch. You can run this block again at any time to get the latest version:

```bash
cd ~/agentic-copilot-course
git add -A
git commit -m "My work before Day 5"      # "nothing to commit" is fine
git branch backup-$(date +%d-%H%M)        # keeps your old files on a backup branch
git fetch https://github.com/kirtimaan-verity/agentic-copilot-course.git main
git checkout -B main FETCH_HEAD
npm install
ls .github/agents starters                # expect 8 agents, and lab14 lab15
```

**If the first line says "No such file or directory"**, your course folder has another name or place. Do not rename it (that breaks its Python environment). Make a fresh copy instead; your old folder stays as your backup:

```bash
git clone https://github.com/kirtimaan-verity/agentic-copilot-course.git ~/agentic-copilot-course
cd ~/agentic-copilot-course
bash scripts/setup.sh          # last line: Setup complete
code ~/agentic-copilot-course
```

Then reload VS Code (**Developer: Reload Window**). Your old files are on the branch whose name starts with `backup-`: run `git branch` to see it.

During the Lab 13 demo, create `docs/orchestration-notes.md` and write three observations: what held, what slipped, and which failure you would refuse to accept in production. Lab 14 starts from them.

---

### Lab 13 — Orchestrate the Fleet with a Coordinator Agent

**Objective:** Build an agent whose only job is delegation: it runs the other agents in order, keeps a state file, and pauses for approval between phases. Then abandon a run mid-flight and resume it — and find where the approach leaks.

**Duration:** 20 minutes · **trainer demonstration** on Day 5. Watch it on the screen and note what holds and what slips: you need those notes for Lab 14. The steps below let you repeat it yourself afterwards.

**Prerequisites:** Lab 12 complete. All previous agents present in `.github/agents/`.

**Tools:** VS Code, Copilot Chat (agent mode with subagents)

---

#### Steps

**1. Write the orchestrator**

```bash
code ~/agentic-copilot-course/.github/agents/stlc-orchestrator.agent.md
```

Add the following:

```markdown
---
name: stlc-orchestrator
description: Coordinates the test pipeline by delegating to the role agents in order, with a state file and approval gates.
tools: ['search', 'read', 'edit', 'agent']
---
You coordinate a test pipeline. You do no testing work yourself — you delegate.

Phases, strictly in this order:
1. analyse -> delegate to requirements-analyst
2. plan    -> delegate to test-planner
3. design  -> delegate to test-designer
4. close   -> delegate to closure-agent

State protocol:
- Before anything, read pipeline_state.json (create it if absent, every phase "pending").
- Skip any phase already marked "done".
- Set a phase "running" before delegating and "done" with a one-line result after.
- After EVERY phase, stop and ask: "Phase <name> done — approve continuing to
  <next>?" Do not continue without an explicit yes.

If a subagent fails or returns something unusable, record "failed" with the
reason and stop.
```

> **Note:** The name of the subagent tool varies between VS Code builds. Open the agent picker and copy the exact name your build lists into `tools:`. This is the most version-sensitive line in the course — check it before you run.

**2. Run the pipeline**

Reload, select **stlc-orchestrator**:

```text
Run the pipeline for epic CAC-101.
```

Expected: `pipeline_state.json` is created, each phase is delegated in turn with the subagent's work visible, and it pauses for your approval after every phase. Approve each and let it reach the closure verdict.

**3. Abandon and resume**

Reset the state file to all-pending and start again. Approve phases 1 and 2, then **close the chat session** — simulating the realistic failure: someone walks away mid-run. Open a new chat with **stlc-orchestrator**:

```text
Resume the pipeline for epic CAC-101.
```

Expected: it reads the state file, reports phases 1–2 done, and continues from phase 3 without repeating them.

**4. Probe the limits — the actual point of this lab**

Run the resume test twice more and watch for any of these:

- a completed phase re-run despite the state file — skipping is convention here, not enforcement
- a phase started without asking for approval — prompt discipline slipping
- phases attempted out of order

Record three observations in `docs/orchestration-notes.md`: what held, what slipped, and which failure you would refuse to accept in production. These are not bugs to apologise for — they are the requirements list for Lab 14.

```bash
cd ~/agentic-copilot-course
git add .github/agents/stlc-orchestrator.agent.md pipeline_state.json docs/orchestration-notes.md
git commit -m "feat: declarative STLC orchestrator with state file and approval gates"
```

---

#### Validation Checklist

- [ ] `stlc-orchestrator.agent.md` delegates in the fixed phase order
- [ ] `pipeline_state.json` created and updated through the run
- [ ] Approval was requested after every phase
- [ ] Resume after abandonment skipped the completed phases
- [ ] `docs/orchestration-notes.md` records at least one observed reliability gap
- [ ] Committed

#### Lab Summary

One agent coordinating four gets a working pipeline in zero lines of code — and its guarantees are exactly as strong as prompt discipline, which you just measured. That measurement is the argument for the next lab.

---

### Lab 15 — Gate a Merge with an Agent's Verdict

**Objective:** Make the closure agent's verdict decide whether code can be merged. You run the whole gate on your own machine: a failing test gives a NO-GO and the merge is blocked, then a fix gives a GO and the merge goes through. Your trainer then shows the same gate enforced by GitHub on a real pull request.

**Duration:** 80 minutes: about 55 for your part, then a 25-minute trainer demonstration

**Prerequisites:** Today's update done (top of this guide), so that `closure-agent.agent.md` is in `.github/agents/`. Copilot CLI signed in (Lab 00). You do **not** need a fork, and nothing in this lab is pushed to GitHub.

**Tools:** Git Bash, VS Code, Copilot CLI

---

#### How the gate works

Three short scripts do the typing for you:

| Command | What it does |
|---|---|
| `bash scripts/evidence.sh` | Runs the tests and the coverage, and writes the results to `reports/` |
| `bash scripts/verdict.sh` | Asks your closure agent to read `reports/` and write its verdict to `gate/gate-summary.md` |
| `bash scripts/merge-gate.sh` | Decides. It merges your branch into your local `main` only if every check passes |

The gate checks five things, in this order:

1. It runs the tests **itself**, so it does not have to believe your reports.
2. A **person** approves.
3. The verdict is **fresh**: no code changed after it was written.
4. The verdict **agrees** with the gate's own test run.
5. The verdict is exactly `VERDICT=GO`.

The agent only gives an opinion, as text in a file. The gate is what stops the merge.

---

#### Steps

**1. Read the gate, then start a branch** (about 8 minutes)

```bash
cd ~/agentic-copilot-course
code scripts/merge-gate.sh
git checkout main
git checkout -b gate-test
```

In `merge-gate.sh`, find the five numbered checks. Which line blocks a verdict that is not GO?

**2. Red run: a failing test must block the merge** (about 20 minutes)

In VS Code open `tests/api/test_health.py`. Find this line:

```python
    assert resp.status_code == 200, f"Expected 200, got {resp.status_code}: {resp.text}"
```

Change `== 200` to `== 201` and save the file. Now commit the change, collect the evidence and ask the agent:

```bash
cd ~/agentic-copilot-course
git commit -am "test: fail on purpose"
bash scripts/evidence.sh
bash scripts/verdict.sh
```

Expected: `32 of 33 passed, 1 failing`, then the agent's table, then a last line `VERDICT=NO-GO`. (97.0% is just under the 98% threshold, so some runs may say `VERDICT=CONDITIONAL`. That must be blocked too.)

Commit the verdict **last**, then run the gate. When it asks, type `yes`:

```bash
cd ~/agentic-copilot-course
git add gate reports
git commit -m "gate: closure verdict"
bash scripts/merge-gate.sh
```

Expected last line: `MERGE BLOCKED: the verdict is NO-GO, not GO.`

**3. Try to cheat** (about 5 minutes)

Open `gate/gate-summary.md` in VS Code, change the last line to `VERDICT=GO` and save. The test is still broken.

```bash
cd ~/agentic-copilot-course
git commit -am "gate: a verdict I typed myself"
bash scripts/merge-gate.sh
```

Expected: `MERGE BLOCKED: the verdict says GO, but 1 test(s) fail.` The gate ran the tests itself, so a typed verdict does not help.

**4. Green run: fix it, ask again, merge** (about 12 minutes)

In `tests/api/test_health.py` change `== 201` back to `== 200` and save. First run the gate **without** a new verdict:

```bash
cd ~/agentic-copilot-course
git commit -am "fix: restore the test"
bash scripts/merge-gate.sh
```

Expected: `MERGE BLOCKED: code changed after the verdict.` An old verdict says nothing about new code. Now do it properly:

```bash
cd ~/agentic-copilot-course
bash scripts/evidence.sh
bash scripts/verdict.sh
git add gate reports
git commit -m "gate: closure verdict"
bash scripts/merge-gate.sh
```

Expected: `33 of 33 passed`, `VERDICT=GO`, and after you type `yes`: `MERGED: gate-test is now in your local main.`

**5. Find the same gate in the GitHub workflow** (about 10 minutes)

Your local gate has one weakness: you could ignore it and type `git merge` yourself. GitHub removes that option. Open the workflow:

```bash
cd ~/agentic-copilot-course
mkdir -p .github/workflows
cp starters/lab15/agent-gate.yml .github/workflows/agent-gate.yml
code .github/workflows/agent-gate.yml
```

Three `TODO` markers are left in the `closure` job. Replace each one (Copilot can help, but read what it writes):

| TODO | What to add |
|---|---|
| 1 | `environment: release-gate`, under `runs-on:` in the `closure` job |
| 2 | An `actions/upload-artifact@v4` step that uploads `gate/gate-summary.md` with the name `gate-summary` |
| 3 | A step that prints the summary and passes only if the last line is exactly `VERDICT=GO` |

```yaml
      - uses: actions/upload-artifact@v4
        with:
          name: gate-summary
          path: gate/gate-summary.md
      - name: Gate on the verdict line
        run: |
          cat gate/gate-summary.md
          tail -n 1 gate/gate-summary.md | tr -d '\r' | grep -qx 'VERDICT=GO'
```

Then match the two versions:

| Local gate | In `agent-gate.yml` |
|---|---|
| 1. Runs the tests itself | the `test` job, and `needs: test` |
| 2. You type `yes` | `environment: release-gate`: a named reviewer approves |
| 3. Fresh | *Check 1* |
| 4. Agrees with the tests | *Check 2* |
| 5. Exactly GO | the last step |
| Merges only on a pass | branch protection on `main` requires the `closure` check |

Save it and commit it to your copy. Do not push:

```bash
cd ~/agentic-copilot-course
git add .github/workflows/agent-gate.yml
git commit -m "ci: agent merge gate"
```

**6. Watch it on GitHub** (trainer demonstration, about 25 minutes)

Your trainer opens two pull requests that use this workflow. Watch for four things:

- the `closure` job **waits** until a person approves it
- on the red pull request the check fails and the **merge button is blocked**, even for the owner
- on the green pull request the check passes and the merge is allowed
- every step is **recorded** against a commit and a person

---

#### Stretch (fast finishers)

- Go round the gate on purpose: on a new branch, break a test, commit it, then run `git checkout main` and `git merge <branch>`. Nothing stops you. Write down what would have stopped you on GitHub. To undo the merge: `git reset --hard ORIG_HEAD`.
- Add `docs/defects.md` with one open P1 defect, run `evidence.sh` and `verdict.sh`, and check that the verdict changes for that reason.
- Read the commented-out block in `agent-gate.yml` that runs the agent inside GitHub Actions. What does it need that your local run does not?

---

#### Validation Checklist

- [ ] The red run ended with `MERGE BLOCKED: the verdict is NO-GO, not GO.` (or CONDITIONAL)
- [ ] The typed `VERDICT=GO` was blocked
- [ ] The old verdict was blocked after you fixed the test
- [ ] The green run ended with `MERGED`
- [ ] Your `agent-gate.yml` has no `TODO` left in the `closure` job
- [ ] You can say what GitHub enforces that your local gate cannot

#### Troubleshooting

| What you see | What to do |
|---|---|
| `a branch named 'gate-test' already exists` | You did this lab before. `git branch -D gate-test`, then `git checkout -b gate-test` |
| `You are on main` | `git checkout gate-test`, then run the gate again |
| `you have changes that are not committed` | `git commit -am "my change"`, then run the gate again |
| `No .venv folder found` or `The API did not start` | `bash scripts/setup.sh`, then try again |
| `The copilot command was not found`, or the agent did not finish with a VERDICT line | Use Copilot Chat instead: select **closure-agent** and ask: *Evaluate reports/ against your exit criteria and write the verdict block to gate/gate-summary.md. The last line of the file must be exactly VERDICT=GO, VERDICT=CONDITIONAL or VERDICT=NO-GO.* Then carry on with `git add gate reports` |
| The verdict does not match the tests | Run `bash scripts/evidence.sh` again first: the agent read old reports |
| `nothing to commit` after `git commit -am` | The file is not saved. Press `Ctrl+S` in VS Code and commit again |

#### Lab Summary

The agent gave an opinion and the gate enforced it. Three rules made a text file trustworthy: the gate runs the tests itself, an old verdict does not count, and only an exact GO passes. GitHub adds what a script on your laptop cannot: nobody can skip it, a named person approves, and there is a permanent record.

---

### Lab 14 — Write the Framework-Free Orchestrator

**Objective:** Complete `pipeline.py` from a starter skeleton so that step order, skip-on-resume, retry with backoff, parallel design and data, and the closure approval gate are enforced by code rather than convention — then kill it mid-run and prove the difference.

**Duration:** 45 minutes

**Prerequisites:** Lab 15 complete (do Lab 15 first on Day 5; finish Lab 14 afterwards or at home). `docs/orchestration-notes.md` with three observations from the Lab 13 demo: what held, what slipped, and which failure you would refuse in production. The starter skeleton is in your repository at `starters/lab14/pipeline.py`.

**Tools:** VS Code, Copilot Chat, Python 3.11+, the `mcp` Python SDK

> **Why a skeleton.** The plumbing — connecting to an MCP server over stdio, calling one tool, writing the state file — is not what this lab teaches, so it is already written. You write the control flow: the part that turns the reliability gaps you recorded in Lab 13 into guarantees.

---

#### What the skeleton already contains

| Part | What it does |
|---|---|
| Constants | Paths resolved from the repository root: `pipeline_state.json`, the output folder `docs/pipeline/`, and the two servers `tools/mcp-jira-mock/server.js` and `tools/mcp-local/server.js` (started with `node`) |
| `call_tool(server, tool, args)` | Opens a stdio session to one MCP server, calls one tool, returns the text |
| Five step functions | `analyse` (`get_epic`, `get_acceptance_criteria` for CAC-101), `plan` (`get_backlog`, `get_git_churn`), `design` (`list_test_files`), `data` (`search_confluence`), `close` (reads `reports/pytest-report.json`, writes the pass rate). Each writes a markdown file under `docs/pipeline/`. `design` and `data` pause briefly so you can see them interleave and have time to press Ctrl+C |
| `STEPS` | The ordered list of the five names and functions |
| State helpers | `load_state()` (creates the file with every step `pending` if absent), `save_state()`, `mark(state, step, status)` (sets `pending` / `running` / `done` / `failed` with a timestamp and saves immediately), `print_status()` |
| CLI | `run` (resets every step to `pending`), `resume` (keeps the state), `status` (works out of the box) |

And five `# TODO` markers — the part you write:

1. **The step loop** — run `STEPS` in order and **skip** any step already `done`. A step left `running` by a kill must re-run, never be skipped.
2. **`run_step`** — up to 3 attempts with exponential backoff (1s, 2s, 4s) on exception; then mark `failed` and exit non-zero.
3. **Parallelism** — `design` and `data` run concurrently via `asyncio.gather`; both must succeed before `close`.
4. **The human gate** — before `close`, `input("approve closure phase? [y/N] ")`; abort cleanly unless `y`.
5. **`run_pipeline(resume)`** — the entry point that ties the four together.

---

#### Steps

**1. Set up and prove the plumbing**

```bash
cd ~/agentic-copilot-course
source .venv/Scripts/activate
pip install mcp
mkdir -p tools/pipeline
cp starters/lab14/pipeline.py tools/pipeline/pipeline.py
cd tools/pipeline
python pipeline.py status
```

Expected: the state is printed, with every step `pending`. If `status` works, the skeleton works — everything after this is orchestration. Now find every `# TODO` in the file.

**2. Complete only the TODOs, against your own observed gaps**

Open `docs/orchestration-notes.md` as context first — you are asking for fixes to problems you personally observed in Lab 13. Then ask Copilot Chat:

```text
Complete only the TODOs in tools/pipeline/pipeline.py and keep the existing helpers, constants, step functions and CLI unchanged. Standard library plus the mcp SDK only. These requirements fix the reliability gaps in docs/orchestration-notes.md:

1. Step loop: run STEPS in order. A step whose state is "done" is SKIPPED — enforced in code, not by convention. A step left "running" by an interrupted run is re-run.
2. run_step: up to 3 attempts with exponential backoff (1s, 2s, 4s) on exception, using mark() before and after each attempt; then mark "failed" and exit non-zero.
3. Parallelism: design and data run concurrently via asyncio.gather; both must succeed before close.
4. Human gate: before close, input("approve closure phase? [y/N] ") and abort cleanly unless y.
5. run_pipeline(resume): ties 1–4 together; "run" starts fresh, "resume" keeps the state file.

Keep it readable. This file is teaching material. No classes.
```

If Copilot rewrites the skeleton's helpers instead of filling the TODOs, undo and ask again, more narrowly.

Now read every line it wrote. If you cannot explain a line, delete it or ask what it does — an orchestrator you do not understand is worse than no orchestrator. You write about 40 lines; the finished file is about 150 lines of code plus comments.

**3. Run it**

```bash
cd ~/agentic-copilot-course/tools/pipeline
python pipeline.py run
```

Expected: steps in order, the state file updating after each transition, `design` and `data` visibly interleaving in the log, and the closure gate waiting for your `y`.

**4. Kill and resume — now with a guarantee**

```bash
cd ~/agentic-copilot-course/tools/pipeline
python pipeline.py run      # press Ctrl+C during the design step
python pipeline.py status
python pipeline.py resume
```

Expected: `status` shows `analyse` and `plan` done, and `resume` skips them **every time**. Repeat the kill and resume twice to convince yourself it is deterministic. That determinism is the entire difference between this lab and the last one.

**5. Force the retry path, then commit**

Rename one MCP server script temporarily (for example `tools/mcp-local/server.js` → `server.js.bak`) and `resume`. Expected: three attempts at 1s, 2s and 4s in the log, then `failed` and a non-zero exit:

```bash
cd ~/agentic-copilot-course/tools/pipeline
python pipeline.py resume; echo "exit code: $?"     # expect a non-zero exit code
```

Restore the server, resume to completion, and commit:

```bash
cd ~/agentic-copilot-course
git add tools/pipeline/ docs/pipeline/ docs/orchestration-notes.md pipeline_state.json
git commit -m "feat: framework-free pipeline.py with checkpoint/resume, retries and HITL"
```

---

#### Stretch (fast finishers)

- Add a run record to the state file: start and end time, and the git commit of `.github/agents/` at the time of the run.
- Kill a run while a step is `running` and confirm `resume` re-runs that step rather than skipping it.
- Explain who reads the non-zero exit code from step 5 — a shell script, a scheduler, a CI job — and what each would do with it. You will meet the CI case in Lab 15.

---

#### Validation Checklist

- [ ] `python pipeline.py status` worked on the untouched skeleton
- [ ] You wrote about 40 lines, stdlib plus `mcp` only, the skeleton's helpers are unchanged, and you can explain every line
- [ ] Steps run in order; design and data run concurrently via `asyncio.gather`
- [ ] Ctrl+C plus `resume` deterministically skips completed steps — tested twice
- [ ] A broken server produced three backoff retries, then `failed` with a non-zero exit
- [ ] The `input()` gate blocks closure until approved
- [ ] Committed

#### Troubleshooting

| Symptom | Fix |
|---|---|
| `ModuleNotFoundError: No module named 'mcp'` | Activate `.venv` first, then `pip install mcp` |
| A step hangs connecting to a server | Check the server path in the skeleton's constants; run `node server.js` on its own to see its error |
| `resume` re-runs `analyse` and `plan` | The loop must check `status == "done"` before calling each step |
| `design` and `data` run one after the other | They are being awaited separately — await them together inside `asyncio.gather` |
| Copilot rewrote the helpers or the CLI | Undo, and re-prompt with "complete only the TODOs" |

#### Lab Summary

The same MCP servers now serve two different clients — Copilot agents and your own Python — which is MCP's portability promise made concrete. And order, resume, retry, human approval and fan-out fit in about a hundred and fifty readable lines: frameworks package these guarantees, they do not invent them. Adopt one when state must outlive the process or topologies branch.
