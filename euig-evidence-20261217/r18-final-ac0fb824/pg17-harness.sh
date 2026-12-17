#!/usr/bin/env bash
# Throwaway local PG17 cluster -> fresh onboarding_test -> bootstrap -> repo harness. Deleted at the end.
set -uo pipefail
WT=${1:?worktree}; OUT=${2:?outdir}
B=/usr/lib/postgresql/17/bin; D=$(mktemp -d /var/lib/postgresql/r18final-pgdata.XXXX); P=56419
chown postgres:postgres "$D" && chmod 700 "$D" || exit 9
RUN() { if [ "$(id -u)" = 0 ]; then su postgres -s /bin/bash -c "$*"; else bash -c "$*"; fi; }
RUN "$B/initdb -D $D -U postgres -A trust >/dev/null" || exit 10
RUN "$B/pg_ctl -D $D -o '-p $P -k /tmp' -l $D/log -w start >/dev/null" || exit 11
trap 'RUN "$B/pg_ctl -D $D -m fast stop >/dev/null"; rm -rf "$D"' EXIT
psql -h 127.0.0.1 -p $P -U postgres -qc "CREATE DATABASE onboarding_test" || exit 12
URL="postgresql://postgres@127.0.0.1:$P/onboarding_test"
cd "$WT/apps/backend"
ECHKILI_FRESH_DB_BASELINE_ACK=CONFIRM_EMPTY_DATABASE_ONLY DATABASE_URL="$URL" bash scripts/bootstrap-fresh-database.sh > "$OUT/pg17-bootstrap.log" 2>&1; echo "bootstrap=$?" | tee -a "$OUT/summary.txt"
DATABASE_URL="$URL" node scripts/test-marketplace-onboarding.mjs > "$OUT/pg17-harness.log" 2>&1; echo "harness=$?" | tee -a "$OUT/summary.txt"
grep -E "^Tests:|^Test Suites:" "$OUT/pg17-harness.log" | tee -a "$OUT/summary.txt"
# Verification-visit PG spec under a separate NOBYPASSRLS runtime login (not in the repo harness list).
PW=$(openssl rand -hex 24)
psql -h 127.0.0.1 -p $P -U postgres -d onboarding_test -qc "CREATE ROLE echkili_visit_fixture LOGIN PASSWORD '$PW' NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS INHERIT; GRANT echkili_runtime TO echkili_visit_fixture;" || echo "visit-role=FAILED" | tee -a "$OUT/summary.txt"
NODE_ENV=test JWT_SECRET=e2e-test-only-secret-not-production ONBOARDING_TEST_DATABASE_URL="$URL" ONBOARDING_TEST_RUNTIME_URL="postgresql://echkili_visit_fixture:$PW@127.0.0.1:$P/onboarding_test" \
  npx jest --config ./test/jest-e2e.json --runInBand --runTestsByPath test/technician-verification-visit-postgres.e2e-spec.ts > "$OUT/pg17-visit.log" 2>&1; echo "visit=$?" | tee -a "$OUT/summary.txt"
grep -E "^Tests:|^Test Suites:" "$OUT/pg17-visit.log" | tee -a "$OUT/summary.txt"
