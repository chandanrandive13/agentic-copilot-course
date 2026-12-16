# Lab 13: reference solution

| File | What it is |
|---|---|
| `.github/agents/stlc-orchestrator.agent.md` | The coordinator agent from step 1 |
| `docs/orchestration-notes.md` | Example observations |

`pipeline_state.json` in the repository comes from the Lab 14 run, and every step in it is `done`. Delete it before you run the coordinator agent, or the agent will skip every phase:

```bash
cd ~/agentic-copilot-course
rm -f pipeline_state.json
```

If the agent does not delegate, check the name of the subagent tool in `tools:` against your VS Code tool picker.
