# Orchestration notes: the coordinator agent (Lab 13)

*Reference version. Your own three observations may differ: what matters is that each one names a behaviour and what would fix it.*

| # | Observation | Why it happens | What Lab 14 does about it |
|---|---|---|---|
| 1 | **Held:** after the chat was closed, a new chat could read `pipeline_state.json` and continue from the next phase | The state is in a file, not in the chat | Keeps the state file, and saves it at every change |
| 2 | **Can slip:** a phase marked `done` may be run again, or a phase may start without asking | Skipping and asking are sentences in a prompt. Nothing enforces them | The `status == "done"` check and the `input()` gate are code, so they happen every time |
| 3 | **Refuse in production:** closing without a person's approval | A missed question looks the same as a yes | Anything except `y` stops the run before `close` |

Also missing from the agent version: a retry when a tool call fails, and an exit code that another program can read.
