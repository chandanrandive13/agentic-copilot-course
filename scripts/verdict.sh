#!/usr/bin/env bash
# Lab 15, step 2: the closure agent (Lab 12) reads reports/ and writes its verdict
# to gate/gate-summary.md. The last line is VERDICT=GO, VERDICT=CONDITIONAL or VERDICT=NO-GO.
#
#   bash scripts/verdict.sh
set -u
cd "$(dirname "$0")/.."

PROMPT="Evaluate reports/ against your exit criteria and print the verdict block. End with one final line: VERDICT=GO, VERDICT=CONDITIONAL or VERDICT=NO-GO"

if ! command -v copilot >/dev/null 2>&1; then
  echo "The copilot command was not found. Use the Copilot Chat route in the Lab Guide (Lab 15, Troubleshooting)."; exit 1
fi
[ -f .github/agents/closure-agent.agent.md ] || { echo "closure-agent.agent.md is missing from .github/agents/"; exit 1; }

# --allow-tool read: the agent may read files and nothing else
ARGS=(--agent closure-agent --allow-tool read)
# trust this folder for this one run, if this version of the CLI has the option
if copilot --help 2>&1 | grep -q -- '--trust-folder'; then ARGS+=(--trust-folder); fi

echo "Asking the closure agent for a verdict (this can take a minute) ..."
RAW=$(copilot -p "$PROMPT" "${ARGS[@]}" </dev/null 2>&1)

mkdir -p gate
# Keep everything up to the verdict line, and drop what follows (usage statistics).
# The first line records when, and for which commit, so every verdict is a new change in git.
{ echo "Verdict written $(date '+%Y-%m-%d %H:%M:%S') for commit $(git rev-parse --short HEAD)"; echo; printf '%s\n' "$RAW"; } | tr -d '\r' \
  | sed -E 's/^[[:space:]*`]*(VERDICT=(GO|CONDITIONAL|NO-GO))[[:space:]*`]*$/\1/' \
  | sed '/^VERDICT=/q' > gate/gate-summary.md

LAST=$(tail -n 1 gate/gate-summary.md)
case "$LAST" in
  VERDICT=GO|VERDICT=CONDITIONAL|VERDICT=NO-GO)
    cat gate/gate-summary.md; echo; echo "Saved to gate/gate-summary.md" ;;
  *)
    rm -f gate/gate-summary.md
    echo "The agent did not finish with a VERDICT line. This is what it said:"; echo
    printf '%s\n' "$RAW"; exit 1 ;;
esac
