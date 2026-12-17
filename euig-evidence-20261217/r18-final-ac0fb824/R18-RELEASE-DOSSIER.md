# R18 release dossier: ECHKILI Universal Intelligence Gateway

AI-assisted (Claude Code), 2026-12-17. This dossier describes the candidate. It is not an admission, an approval
or a review. Facts that were not verified are marked UNKNOWN.

## 1. Identity

| Item | Value |
|---|---|
| Candidate branch | `feat/euig-r18-foundation-20261217` (repository `echkili-platform/Echkili`) |
| Candidate commit | The commit that adds this file, or the commit named in the evidence manifest (section 9). The admission kit pins the exact SHA. |
| Production today | R16 `5f1ecb00ad4575e4991520fb4a277d018ffd0c31` (release tip `release/closed-pilot-unified-20260928`), RELEASE_ACCEPTED |
| Required predecessor | R17 `adb43b1e0cf5b3adf97f2e4235da41fc7ff07285` (an ancestor of R18; see section 3) |
| Migrations | 95, unchanged since R16. R18 adds no migration, Prisma schema or dependency change. Migration class: `NONE`. |
| Changed areas since R16 | `apps/backend/src` (diagnostic, knowledge, euig control plane), `apps/backend/test` (fixtures), `apps/web` (admin Ask EIA page, API proxy cancel forwarding, intelligence page replay, fault report 404 handling, voice metadata type), `scripts/ops/openrouter-canary.mjs`, `docs/` |
| Not changed | Graph3D, the public visual design, `package.json` and lockfiles, Prisma migrations, `render.yaml`, Dockerfiles, CI workflows |

## 2. What R18 contains

One governed intelligence path. No second gateway or control plane was added during reconciliation.

| Capability | Where | State in R18 |
|---|---|---|
| Free-first inference routing with provider lifecycle and route admission | `diagnostic/euig/provider-lifecycle.ts`, `ask-eia-intelligence-gateway.ts`, `ask-eia-free-first-policy.ts` | Code complete. No provider is LIVE_VERIFIED, APPROVED or ACTIVE, so `admitRoute()` admits no external route. |
| One turn-scoped cancellation (client disconnect, `fallbackTotal` deadline, global shut-off) | `euig/control/outbound-deadlines.ts` `boundTurn()`; Web proxy forwards copilot disconnect (499) | Merged from Codex #3253 and reconciled with R18 deadlines. A cancelled turn makes no further provider call and never shows a late or partial reply. |
| Named deadlines | provider text 12 s, fallback chain 20 s, search 8 s, transcription 30 s, multimodal 15 s | Enforced by timer and wall-clock check. |
| Durable quotas | `ask-eia-account-quota.service.ts` (security_rate_limits, no migration) | #3253 allowances (Groq 10 RPM / 100 RPD; OpenRouter 20 RPM and min(configured, 50) RPD) on the existing reservation. Search, multimodal and audio accounts fail closed without a configured allowance. |
| Review expiry and model attestation | `askEiaProviderReview()` | One fail-closed rule for Groq, OpenRouter, Cloudflare, Tavily and Exa: strict ISO-UTC, in the future, at most 7 days ahead, exact attestation. Status only (never values) in the admin snapshot. |
| Replay protection | intelligence page reuses an in-flight case creation; durable reservation per dispatch | Merged from #3253. |
| Global emergency shut-off | `external-egress-guard.ts`; env, in-process latch, persisted row; admin engage/release | Checked before dispatch on every classified outbound path (inventory in `OUTBOUND-PATHS.md`), including the metadata probe and the canary. |
| Governed research | `knowledge/search-gateway/*` (Tavily, Exa, SearXNG adapters) | Default off (`ECHKILI_SEARCH_GATEWAY_ENABLED`). Exa/Tavily from #3252 folded in. Only dedicated, purpose-named keys are used, never the generic `TAVILY_API_KEY` / `EXA_API_KEY`. |
| Multimodal evidence and governed transcription | `euig/multimodal/*` | Default off (`ECHKILI_MULTIMODAL_ROUTER_ENABLED`, `ECHKILI_GOVERNED_TRANSCRIPTION_ENABLED`). |
| Zero-cost metadata probe | `ask-eia-metadata-probe.ts`; owner-only `POST /admin/ask-eia/control/metadata-probe/:route` | From #3252. Off by default (`ASK_EIA_METADATA_PROBE_ENABLED`). Enableable only for OpenRouter `GET /api/v1/key` and Tavily `GET /usage`; other probes are disabled in code. Audited before sending, fixed codes only, `liveVerified:false` always. |
| Synthetic canary | `scripts/ops/openrouter-canary.mjs` | From #3251. Explicit invocation only; refuses unless every guard reads open from the database and the key is a zero-limit dedicated key. Never in CI. |
| Credential inventory | inside the existing control-center snapshot | From #3252. 11 families, names and presence only. |
| Diagnostic quality | discriminating-observation catalogue, review intake, D6 evidence classes, multilingual lexicon, vertical fixes | See section 6. |
| UI | ordinary users see no provider selection or model names; processor-consent disclosures are unchanged; admin page shows the control center | Graph3D untouched. |

Codex PR mapping:
- **#3253:** merged with authorship preserved (merge `d3deb2ef`, then `90daee7f`).
- **#3252:**
  - credential hold already in R17;
  - inventory and metadata probe cherry-picked with `-x` and reconciled;
  - second Exa adapter, second admin surface and quota type change superseded.
- **#3251:** canary cherry-picked with `-x` and reconciled with the global guard.

## 3. R17 dependency

- R18 contains R17: `adb43b1e` is an ancestor of the candidate. R18 is also a fast-forward of R16.
- The R18 admission kit (`owner-kit/r16-admission-20261215`, `r18-*`) requires the release tip to be R17. It stops with `RELEASE_TIP_MOVED` otherwise.
- **Decision: R17 is admitted and released separately, first.**
  - The R17 admission is already running in the owner's Codespace.
  - R17 is small (session-verification 404 fix plus generic-key hold) and has its own rollback point.
  - R18 still needs the SW5 sign-off (section 8).
  - Skipping R17 would mean abandoning a running admission, regenerating the kit against R16 and releasing a much larger change in one step.
- As of 2026-12-17 the release tip is still R16. No `owner-evidence/r17*` branch exists yet.

## 4. Admission sequence (owner, iPhone)

1. Finish R17: publish the unsigned package in the Codespace, sign on the iPhone (iSH), then the controller promotes, deploys and verifies R17. Steps: `iphone/R17-IPHONE-STEPS.md` on the owner-kit branch.
2. When R17 shows RELEASE_ACCEPTED, run the R18 kit for the exact candidate SHA (console `bash r18`, Codespace script `r18-codespace-admission.sh`, iPhone signing `iphone/r18-ish-sign.sh`). Steps: `iphone/R18-IPHONE-STEPS.md`.
3. The controller then runs `plan --record`, `promote-branch` and `deploy` against the signed admission. There is no `record-migration` step, because the migration class is `NONE`.
4. Post-deploy acceptance:
   - release identity, three reads per service;
   - functional smoke;
   - real WebKit/iPhone acceptance (`WEBKIT-IPHONE-ACCEPTANCE.md`).

## 5. Controlled provider verification after admission (zero cost)

R18 ships with every external route closed. Verification uses surface A of `LIVE-VERIFICATION-RUNBOOK.md`, which works from the iPhone:

1. Render dashboard (owner): set `ASK_EIA_METADATA_PROBE_ENABLED=true` on the API service. Values of keys are never read or shown by ECHKILI.
2. Sign in as SUPER_ADMIN.
3. Open Admin, then the Intelligence control center, then "Provider credential inventory", and press "Check metadata" for OpenRouter (and Tavily if its dedicated key exists).
4. Expected status: `METADATA_RECEIVED`, plus for OpenRouter `zeroKeyCap`, `zeroUsage`, `neverPaid`. Take a screenshot of the status line only.
5. Remove `ASK_EIA_METADATA_PROBE_ENABLED` afterwards.

What this proves and what it does not:
- A metadata check proves that the key exists and that its spending cap is zero. It is **not** inference or live verification, and it does not admit a route.
- A bounded synthetic inference check (stage 4) needs the owner's written authorization for one named provider, and a processor disclosure.
- Unverified providers stay disabled for public traffic, because route admission requires LIVE_VERIFIED, an approver, a known cost and consent.

## 6. Diagnostic quality

The production configuration was measured offline with no network.

**277-case benchmark:**
- 253/277 pass.
- Gates: G1 safety recall 0/77 violations; G2 0/32; G3 0/277 repair authorizations; G4 0/277 fitment claims.
- The 24 failures are all `DISCRIMINATING_TEST`. The engine selects the right pair, but the concrete test may be named only after a qualified review of the matching observation.
- With drafts enabled for offline evaluation, 24/24 pass.
- R18 adds a fail-closed review intake (`discriminating-observation-reviews.ts`, `review/REVIEW-SUBMISSION.md`). An ACCEPT record from a named human reviewer, bound to the exact wording hash and carrying French and Arabic native checks, is the only way an observation becomes servable.
- No expectation, scoring rule or gate was changed.

**Other benchmarks:**
- Vertical 62/62.
- Multilingual 92/92 (ar, ar-DZ, Arabizi, fr, en).

**Guarantees kept:**
- D6: user-reported results remain unverified evidence and never confirm a diagnosis on their own; safety-critical conclusions need verification.
- `authorizesRepair:false`.

## 7. Rollback and recovery

- **Application rollback.** Migration class `NONE`, so the controller performs one bounded automatic application rollback if the post-deploy smoke regresses: Web first, then API, each to its previous deploy (R17). The database needs no rollback.
- **Instant operational rollback of intelligence, without a deploy.** Use the global shut-off: `POST /admin/ask-eia/control/global-shutoff/engage` from the admin page, or set `ASK_EIA_EXTERNAL_EMERGENCY_DISABLED=true`. Every external AI, search, probe and canary path stops before dispatch, and users receive the local deterministic reply with the neutral outage notice. Per-provider deactivation and the owner pause also apply.
- **Feature flags.** Search gateway, multimodal router, governed transcription and the metadata probe all default to off. Removing the variable reverts them.
- **Ambiguous deploy state.** Follow `docs/release-engineering/release-runbook.md`: `DEPLOY_STATE_UNKNOWN_HUMAN_RECONCILIATION_REQUIRED` keeps the lock held for a human, and there are no blind retries.
- **Source recovery.**
  - `RECOVERY-CHECKPOINT-R18.md` gives the state history.
  - Workstream branches `feat/euig-ws-codexA-20261217` and `feat/euig-ws-codexB-20261217` hold the reconciliation commits.
  - All merges are `--no-ff`, with no force-push.

## 8. Blockers and owner decisions

| Item | Owner | Blocks |
|---|---|---|
| R17 signature and release | Owner (iPhone) | R18 admission (kit requires the tip to be R17) |
| SW5 sign-off: "دراجة نارية" (motorcycle) is no longer read as fire, while "نار", "حريق", "لهب", "شرر" and burning verbs still escalate | Native Arabic speaker (the owner may record it) | R18 admission. Alternative: revert SW5 and keep R16 behaviour, where every Arabic motorcycle report stops as a fire. |
| Qualified review of the 17 observations | Qualified technician plus fr/ar native speakers | The 24 `DISCRIMINATING_TEST` cases in production. Does not block admission. |
| Processor and legal review and consent for each provider | Owner | Any public external route |
| Neon region | Owner (console) | Latency analysis only. UNKNOWN; recorded as Oregon on 2026-12-12, while Render is Frankfurt. |
| Real WebKit/iPhone acceptance | Owner, after deploy | Release acceptance |

## 9. Evidence manifest

- Regression results for the exact candidate SHA are not committed in this tree, so the tested tree is the admitted tree.
- They are recorded:
  - in the R18 kit on `owner-kit/r16-admission-20261215` (`r18-EVIDENCE.md`, with checksums in `SHA256SUMS`);
  - on issue #3248.
- Each result names the SHA, command, exit code and counts. A check that did not run is listed as not run, never as passed.
