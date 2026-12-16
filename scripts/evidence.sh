#!/usr/bin/env bash
# Lab 15, step 1: produce fresh evidence for the closure agent.
# Runs the tests and the coverage, and writes:
#   reports/pytest-report.json
#   reports/coverage/coverage-summary.json
# It starts its own API on port 3003 and stops it again, so nothing needs to be running.
#
#   bash scripts/evidence.sh
#   bash scripts/evidence.sh --tests-only reports/gate-run.json     (used by merge-gate.sh)
set -u
cd "$(dirname "$0")/.."

if   [ -f .venv/Scripts/activate ]; then source .venv/Scripts/activate
elif [ -f .venv/bin/activate ];     then source .venv/bin/activate
else echo "No .venv folder found. Run: bash scripts/setup.sh"; exit 1; fi

OUT=reports/pytest-report.json; TESTS_ONLY=no
if [ "${1:-}" = "--tests-only" ]; then TESTS_ONLY=yes; OUT="${2:-reports/gate-run.json}"; fi
mkdir -p reports/coverage
rm -f "$OUT"

PORT=3003 node api/server.js >/dev/null 2>&1 &
API_PID=$!
trap 'kill $API_PID 2>/dev/null' EXIT
UP=no
for _ in $(seq 1 60); do
  if curl -fs http://localhost:3003/health >/dev/null 2>&1; then UP=yes; break; fi
  sleep 0.25
done
if [ "$UP" = no ]; then echo "The API did not start. Run: bash scripts/setup.sh"; exit 1; fi

echo "Running the tests ..."
API_BASE_URL=http://localhost:3003 python -m pytest tests/ -q -p no:cacheprovider \
  --json-report --json-report-file="$OUT" >/dev/null 2>&1
if [ ! -f "$OUT" ]; then echo "pytest did not write $OUT. Run: bash scripts/setup.sh"; exit 1; fi

node -e '
  const s = JSON.parse(require("fs").readFileSync(process.argv[1], "utf8")).summary;
  const bad = (s.failed || 0) + (s.error || 0), total = s.total || 0;
  console.log(`Tests:    ${s.passed || 0} of ${total} passed, ${bad} failing`);
  if (!total) { console.log("No tests ran."); process.exit(1); }
' "$OUT" || exit 1

if [ "$TESTS_ONLY" = yes ]; then exit 0; fi

echo "Measuring coverage ..."
rm -f reports/coverage/coverage-summary.json
npx c8 --reporter=json-summary --report-dir=reports/coverage npm test --silent >/dev/null 2>&1 || true
if [ ! -f reports/coverage/coverage-summary.json ]; then echo "Coverage was not written. Run: npm install"; exit 1; fi
node -e '
  const t = JSON.parse(require("fs").readFileSync("reports/coverage/coverage-summary.json", "utf8")).total;
  console.log(`Coverage: ${t.statements.pct}% of statements`);
'
echo "Evidence written to reports/"
