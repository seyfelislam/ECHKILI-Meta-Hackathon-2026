# What to do next on the iPhone (R17, then R18) — AI-assisted (Claude Code), 2026-12-17

You only do the steps marked **YOU**. After each signature the controller promotes, deploys, verifies and records
the release; it refuses anything that does not match the signed candidate, and it rolls the app back on its own
if the post-deploy smoke test regresses (no migration in R17 or R18).

## R17 (candidate adb43b1e) — do this first
1. **YOU** Safari → https://github.com/codespaces → open your existing **echkili-platform/Echkili** codespace →
   ☰ → Terminal → New Terminal → `git pull && bash r17 status`
   - `RESULT: running` → lock the phone, check again later (same command).
   - `RESULT: PUBLISHED` → go to step 2.
   - `RESULT: not started` or `the run is no longer active` → type `bash r17` then `START` (it resumes; it never
     changes production).
   - `FAILED` → send me the output of `bash r17 log`. Do not restart.
2. **YOU** Sign in iSH (3 minutes): follow `iphone/R17-IPHONE-STEPS.md` Part 2 and paste the printed signature
   (public text) in the chat.
3. Controller: verifies your signature, then plan → promote → deploy → verify → RELEASE_ACCEPTED for R17.
4. **YOU** (2 minutes) on the phone after I report R17 accepted: open the site, start Ask EIA, reload the page — it must
   continue the same case (the "Unable to verify diagnostic session" bug is fixed).

## R18 (candidate ef3d8ac2) — only after R17 shows RELEASE_ACCEPTED
5. **YOU** In the same codespace terminal: `git pull && bash r18` then `START`. Check with `bash r18 status`.
6. **YOU** At `RESULT: PUBLISHED`: sign as in `iphone/R18-IPHONE-STEPS.md` Part 2 and paste the signature.
7. Controller: plan → promote → deploy → verify → RELEASE_ACCEPTED for R18.
8. **YOU** Acceptance on the phone (about 10 minutes; `WEBKIT-IPHONE-ACCEPTANCE.md` on the R18 branch has the list):
   - Ask EIA in Arabic: «عندي دراجة نارية ما تشعلش» → normal diagnosis, no fire alarm.
   - «الدراجة النارية فيها نار» → immediate safety stop.
   - Open one home-appliance and one industrial-machinery workspace; note photos vs neutral symbols
     (inherited checks #5 and #6 in `r18-WEB-INHERITED-FAILURES.md`).
   - No provider or model name visible in the ordinary interface.

## Not needed now
- No provider is switched on by R17 or R18. Nothing in these steps costs money.
- The optional zero-cost key check (`LIVE-VERIFICATION-RUNBOOK.md`, surface A) needs a separate go-ahead from you.
