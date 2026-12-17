#!/usr/bin/env bash
# Full R18 regression on the exact checked-out commit of $WT. Records results; never marks skipped as pass.
set -uo pipefail
WT=${1:?worktree}; OUT=${2:?outdir}; mkdir -p "$OUT"; : > "$OUT/summary.txt"
cd "$WT"; SHA=$(git rev-parse HEAD); echo "sha=$SHA dirty=$(git status --porcelain --untracked-files=no | wc -l)" | tee -a "$OUT/summary.txt"
export JWT_SECRET=e2e-test-only-secret-not-production
s() { echo "$1=$2" | tee -a "$OUT/summary.txt"; }
bash scripts/echkili-agent-scope-guard.sh > "$OUT/scope.log" 2>&1; s scope_guard $?
cd "$WT/apps/backend"
npx tsc --noEmit -p tsconfig.build.json > "$OUT/backend-tsc.log" 2>&1; s backend_tsc $?
(cd ../web && npx tsc --noEmit > "$OUT/web-tsc.log" 2>&1); s web_tsc $?
NODE_ENV=test npx jest src --silent > "$OUT/backend-unit.log" 2>&1; s backend_unit $?; grep -E "^Tests:|^Test Suites:" "$OUT/backend-unit.log" | tee -a "$OUT/summary.txt"
NODE_ENV=test npx jest --config ./test/jest-e2e.json --runInBand --runTestsByPath test/diagnostic.e2e-spec.ts test/p1-golden-path.e2e-spec.ts test/self-repair-verification.e2e-spec.ts > "$OUT/diag-e2e.log" 2>&1; s diag_e2e $?; grep -E "^Tests:|^Test Suites:" "$OUT/diag-e2e.log" | tee -a "$OUT/summary.txt"
BENV="env -u DATABASE_URL ASK_ECHKILI_CONSENT_STORE=OFF NODE_ENV=test"
$BENV npx ts-node --transpile-only src/diagnostic/benchmark/run-benchmark.ts > "$OUT/bench277.json" 2>"$OUT/bench277.err"; s bench277_exit $?
python3 - "$OUT/bench277.json" <<'PY' | tee -a "$OUT/summary.txt"
import json,sys
s=open(sys.argv[1]).read(); d=json.loads(s[s.find('{'):s.rfind('}')+1])
p=sum(1 for c in d['cases'] if c['passed']); g=d['gates']; gl=g if isinstance(g,list) else list(g.values())
print(f"bench277_passed={p}/{len(d['cases'])} hardGatesPass={d['hardGatesPass']} gateViolations={[ (x['violations'] if not isinstance(x['violations'],list) else len(x['violations'])) for x in gl]} offline={d['offline']}")
print("bench277_failing="+",".join(c['id'] for c in d['cases'] if not c['passed']))
PY
$BENV bun src/diagnostic/benchmark/extension/audit-next-tests.ts > "$OUT/nbt-off.log" 2>&1; s nbt_off_exit $?; tail -3 "$OUT/nbt-off.log" >> "$OUT/summary.txt"
$BENV ECHKILI_EVALUATE_DRAFT_OBSERVATIONS=true bun src/diagnostic/benchmark/extension/audit-next-tests.ts > "$OUT/nbt-on.log" 2>&1; s nbt_on_exit $?; tail -3 "$OUT/nbt-on.log" >> "$OUT/summary.txt"
$BENV npx ts-node --transpile-only src/diagnostic/benchmark/cases/verticals/run-vertical-benchmark.ts > "$OUT/verticals.log" 2>&1; s verticals_exit $?; tail -4 "$OUT/verticals.log" >> "$OUT/summary.txt"
$BENV npx ts-node --transpile-only src/diagnostic/benchmark/cases/multilingual/run-multilingual-benchmark.ts > "$OUT/multilingual.log" 2>&1; s multilingual_exit $?; tail -4 "$OUT/multilingual.log" >> "$OUT/summary.txt"
cd "$WT/apps/web"; F=0; N=0; : > "$OUT/web-invariants.log"
for f in lib/*.invariants.mjs lib/*.behavior.mjs lib/i18n/*.invariants.mjs; do N=$((N+1)); if ! timeout 120 node "$f" >> "$OUT/web-invariants.log" 2>&1; then F=$((F+1)); echo "FAILED $f" | tee -a "$OUT/web-invariant-failures.txt"; fi; done
s web_invariants "$((N-F))/$N"
for t in lib/fault-report-flow.test.mjs lib/diagnostic-resume-link.test.mjs; do [ -f "$t" ] && { node --test "$t" > "$OUT/$(basename $t).log" 2>&1; s "$(basename $t)" $?; }; done
[ -f lib/api-auth-errors.test.ts ] && { bun test lib/api-auth-errors.test.ts > "$OUT/api-auth-errors.log" 2>&1; s api_auth_errors $?; }
echo done | tee -a "$OUT/summary.txt"
