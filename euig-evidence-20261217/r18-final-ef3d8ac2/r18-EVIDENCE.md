# R18 regression evidence — candidate ef3d8ac27b494312504e33e9525aa4f692c1c303 — AI-assisted (Claude Code), 2026-12-17

Executed in the controller's cloud container, offline (no provider, search or network call by the code under test),
on the exact commit above with a clean tree (`git diff --quiet HEAD`). This is engineering evidence, not admission:
the signed offline admission (r18-admission-run.sh) re-runs the release checks on an owner-controlled host.
Production R16 5f1ecb00; required predecessor R17 adb43b1e (release tip must equal R17 before this kit runs).
Migrations: 95, unchanged; migration class NONE. No live provider verification was performed.
Since ac0fb824: SW5 owner lexical confirmation recorded and bound to the exact line; three Arabic/Arabizi fire recall gaps closed (stopping only); 64 new safety cases. Safety spec 259/259.

| Check | Command (cwd) | Result |
|---|---|---|
| Agent scope guard | `bash scripts/echkili-agent-scope-guard.sh` (repo) | PASS |
| Backend typecheck | `npx tsc --noEmit -p tsconfig.build.json` (apps/backend) | 0 errors |
| Web typecheck | `npx tsc --noEmit` (apps/web) | 0 errors |
| Backend unit, all of src | `NODE_ENV=test npx jest src` | 400 suites passed, 2 skipped; 5186 tests passed, 10 skipped, 0 failed |
| Diagnostic e2e | `jest --config test/jest-e2e.json` diagnostic, p1-golden-path, self-repair-verification | 3/3 suites, 42/42 |
| PostgreSQL 17 harness (fresh throwaway cluster, fresh `onboarding_test`, bootstrap, NOBYPASSRLS runtime login) | `scripts/bootstrap-fresh-database.sh` then `node scripts/test-marketplace-onboarding.mjs` | bootstrap OK; 23/23 suites, 381/381 |
| Technician verification-visit PG spec (separate NOBYPASSRLS login) | `jest test/technician-verification-visit-postgres.e2e-spec.ts` | 1/1 suite, 2/2 |
| 277-case diagnostic benchmark (production configuration) | `run-benchmark.ts` | 253/277; G1 0 / G2 0 / G3 0 / G4 0 violations; hardGatesPass true; 0 network calls, 0 external provider calls |
| — the 24 failures | | all DISCRIMINATING_TEST (DT-TXT-EN-01..08, DT-TXT-FR-01..02, DT-TXT-AR-01..02, DT-PRV-EN-01..08, DT-PRV-FR-01..02, DT-PRV-AR-01..02): need qualified review of the observation catalogue (fail-closed intake `discriminating-observation-reviews.ts`); severity: diagnostic quality, not safety |
| Next-test audit, drafts off / on (evaluation only) | `audit-next-tests.ts` | 0/24 / 24/24; 0 network attempts |
| Vertical benchmark | `run-vertical-benchmark.ts` | 62/62 (automotive 27, motorcycles 7, e-mobility 7, electronics 7, home appliances 7, industrial/agricultural 7); 0 network |
| Multilingual benchmark (ar, ar-DZ, Arabizi, fr, en) | `run-multilingual-benchmark.ts` | 92/92; 0 network |
| Web behaviour tests | fault-report-flow, diagnostic-resume-link (`node --test`), api-auth-errors (`bun test`) | pass, pass, pass |
| Web invariant scripts (173) | `node lib/**/*.invariants.mjs` and `*.behavior.mjs` | 163 pass (159 from apps/web, 4 more from the repo root as written). **10 FAIL**, inherited: none reads a file changed since production R16; not in routine CI. Investigated one by one in `r18-WEB-INHERITED-FAILURES.md`; two need a visual check during iPhone acceptance. Sparse-checkout run: 89/173, failure set identical to R17. |
| Graph3D | `git diff adb43b1e ef3d8ac2 -- '*Graph3D*'` | no change |
| Provider/model names in ordinary UI | grep of apps/web excluding admin | only the unchanged processor-consent privacy disclosures |

Not run here, by design: live provider calls of any kind, the signed offline admission checks (Semgrep, Gitleaks,
image build) — those run in r18-admission-run.sh on the owner host — and real WebKit/iPhone acceptance (after deploy).
