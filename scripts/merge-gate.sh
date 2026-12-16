#!/usr/bin/env bash
# Lab 15, step 3: the merge gate, on your own machine.
# Same order and same rules as .github/workflows/agent-gate.yml:
#   1. it runs the tests itself          (the "test" job)
#   2. a person approves                 (the release-gate environment)
#   3. the verdict must be fresh         (Check 1)
#   4. the verdict must match the tests  (Check 2)
#   5. only VERDICT=GO passes            (the gate line)
# Only if all five pass is your branch merged into your local main.
#
#   bash scripts/merge-gate.sh
set -u
cd "$(dirname "$0")/.."

blocked() { echo; echo "  MERGE BLOCKED: $1"; echo; exit 1; }

BRANCH=$(git branch --show-current)
if [ -z "$BRANCH" ] || [ "$BRANCH" = main ]; then
  echo "You are on main. Switch to your branch first: git checkout gate-test"; exit 1
fi
if [ -n "$(git status --porcelain -- . ':(exclude)gate' ':(exclude)reports' ':(exclude)docs')" ]; then
  git status --short -- . ':(exclude)gate' ':(exclude)reports' ':(exclude)docs'
  blocked "you have changes that are not committed. The gate only judges committed work."
fi

echo "1. The gate runs the tests itself"
bash scripts/evidence.sh --tests-only reports/gate-run.json || blocked "the tests could not run."
FAILING=$(node -e 'const s=JSON.parse(require("fs").readFileSync("reports/gate-run.json","utf8")).summary;console.log((s.failed||0)+(s.error||0))' | tr -d '\r')

echo; echo "2. A person approves"
if git cat-file -e HEAD:gate/gate-summary.md 2>/dev/null; then
  VERDICT=$(git show HEAD:gate/gate-summary.md | tr -d '\r' | sed '/^[[:space:]]*$/d' | tail -n 1)
else
  blocked "no verdict is committed. Run bash scripts/verdict.sh, then commit the gate folder."
fi
echo "   Committed verdict: $VERDICT"
printf "   Let the gate decide on branch %s? Type yes: " "$BRANCH"
read -r ANSWER || ANSWER=""
case "$ANSWER" in yes|YES|Yes|y|Y) ;; *) blocked "not approved." ;; esac

echo; echo "3. Is the verdict fresh?"
VERDICT_COMMIT=$(git log -1 --format=%H -- gate/gate-summary.md)
if ! git diff --quiet "$VERDICT_COMMIT" HEAD -- . ':(exclude)gate'; then
  echo "   Changed after the verdict:"; git diff --name-only "$VERDICT_COMMIT" HEAD -- . ':(exclude)gate' | sed 's/^/     /'
  blocked "code changed after the verdict. Run evidence.sh and verdict.sh again, and commit the verdict last."
fi
echo "   Yes: nothing changed after it."

echo; echo "4. Does the verdict agree with the gate's own tests?"
if [ "$VERDICT" = "VERDICT=GO" ] && [ "$FAILING" != 0 ]; then
  blocked "the verdict says GO, but $FAILING test(s) fail."
fi
echo "   Yes: $FAILING failing, $VERDICT."

echo; echo "5. Is the verdict GO?"
[ "$VERDICT" = "VERDICT=GO" ] || blocked "the verdict is ${VERDICT#VERDICT=}, not GO."
echo "   Yes."

echo
git checkout -q main && git merge -q --no-ff -m "Merge $BRANCH: gate passed" "$BRANCH" \
  || blocked "git could not merge. Run git status and ask for help."
echo "  MERGED: $BRANCH is now in your local main."
