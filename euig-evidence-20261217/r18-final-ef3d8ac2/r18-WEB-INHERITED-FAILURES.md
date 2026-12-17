# The 10 inherited web-check failures: investigation before production acceptance

AI-assisted (Claude Code), 2026-12-17. Candidate `ef3d8ac27b494312504e33e9525aa4f692c1c303`. Investigated in a full,
non-sparse checkout of that commit (all 608 MB of `apps/web/public` present). Each script was run from both `apps/web`
and the repository root. No check was changed, skipped or weakened. Nothing here is hidden from the release record.

## Summary

- **Pre-existing, not introduced by R17 or R18.** None of the 10 scripts reads a file that changed between production
  R16 `5f1ecb00` and the R18 candidate. The R16→R18 web changes are 12 files, all on the Ask EIA, API proxy and
  fault-report paths. With assets absent, the failure set is byte-identical on R17 `adb43b1e` and on R18.
- **Not part of any routine CI or package script.**
  - 8 of the 10 are referenced nowhere outside their own file.
  - The tractor `wave01` and `wave02` checks each have a dedicated workflow. Those workflows trigger only on one
    historical `codex/...` branch, or on pull requests that touch specific tractor asset and registry paths.
- **What they are.** These are static source/registry checks written for earlier visual batches. The code or assets they
  pin have since been changed on purpose, by governance removals and later UI refactors.
- **Classification.** None shows an R18 behaviour regression. Two need a visual confirmation during iPhone acceptance
  (marked **CHECK**). One concerns Graph3D, which is deliberately untouched.

## Per check

| # | Check | What fails | Since | Classification |
|---|---|---|---|---|
| 1 | `all-day-professional-visuals` | Four sub-checks fail; see note 1. | 2026-10-06 → 2026-11-14 | Stale static check. The two concrete paths are provenance fields, not image sources. No runtime defect found. |
| 2 | `enterprise-overview` | Expects the literal text `requestId !== requestIdRef.current`. | `0f99828f` 2026-11-14 refactor | Stale text match. The stale-tenant guard is still present as `isCurrent = () => requestId === requestIdRef.current` and checked at every await (`app/enterprise/page.tsx` lines 64–148). Read only, not exercised in a browser. |
| 3 | `functional-workspace-mobile-release` | Expects `NEXT_PUBLIC_ECHKILI_FUNCTIONAL_GRAPH_PREVIEW_ENABLED === "true"`. | `bcd07a06` "Keep Graph3D previews disabled for the V1 launch", then `32ca980b` 2026-12-10 | Superseded by a deliberate product decision. **Graph3D area; not modified** (owner instruction). |
| 4 | `home-appliance-final-visuals` | From the repo root: `HOME_INDEPENDENT_REGISTRY_MISSING:ha-ac-airflow`. From `apps/web`: resolves `apps/web/apps/web/...`. | `38bfcb07` 2026-11-19 removed the registry entry | Stale check against a removed entry, plus a working-directory assumption. |
| 5 | `home-appliance-independent-visuals` | 42 registry assets missing, 63 hash mismatches. | 2026-12-02 (`c2e269b8`, `668a949c`: representative photos staged, then moved behind an isolated QA configuration) | **CHECK.** The renderer has neutral fallback symbols (`PartThumbnail.tsx`: "Safe neutral fallback symbols"). Whether any home-appliance part in production shows the fallback instead of a photo is UNKNOWN until viewed. |
| 6 | `industrial-machinery-reference-components` | 40 mapping errors (`ma-im-core`, `ma-im-frame`, ...). | 2026-11-14 or earlier | Stale mapping check. **CHECK** a machinery workspace visually during acceptance. |
| 7 | `tractor-raster-integrity` | From `apps/web`: renderer order assertion ("exact-photo selection must precede generic direct/atlas fallback") no longer matches `FunctionalPartVisual.tsx`. From the root: path assumption. | `0f99828f` 2026-11-14 or earlier | Stale source-order check. The renderer was refactored. |
| 8 | `tractors-meta-shared-wave01` | Expects `data-functional-approved-image={previewVisible ? undefined : node.id}`. | `9d044cc9` 2026-12-02 "distinguish reference illustrations and localize image states" | Stale attribute check after a deliberate UI change. Its workflow does not run on R18 paths. |
| 9 | `tractors-meta-shared-wave02` | Same as #8. | Same | Same. |
| 10 | `tractors-reference-components` | Reads `docs/REFERENCE_COMPONENTS/AGRICULTURE_VISUAL_QA.json`, which no longer exists (and from `apps/web` it resolves the wrong root). | `38bfcb07` 2026-11-19 removed the file | Stale check against a removed QA file. |

**Note 1, the four failing sub-checks in check #1:**
- **Count thresholds.** Prefix counts in one sprite file: `computers 0<89`, `electricMobility 61<65`.
- **"missing-raster-assets:8".** Six of the eight are template literals that the static scanner reads as file paths, for example `${node.id}-openai-20261019.webp`. The other two are `sourcePage` provenance fields for `hvac-evaporator.webp` and `hvac-expansion-valve.webp`. Those images were removed on purpose in governance commit `bc0e97f6` (2026-10-06, chain-of-title closure).
- **"automotive-svg-guard-missing".** The check expects the literal text `endsWith(".svg")`, which is no longer in `PartThumbnail.tsx`.

## What happens next (no check is weakened)

1. **R17 and R18 acceptance on iPhone.** Open one home-appliance workspace and one industrial-machinery workspace. Note
   whether the parts show photos or neutral symbols (checks #5 and #6). This is recorded as acceptance evidence. It does not
   block R17 or R18, because the behaviour is identical in production R16 today.
2. **A separate, reviewed web-QA change (not part of R17 or R18).** Each of the 10 scripts must either be updated to the
   current, intended code and assets, or be retired with a recorded reason. Any check found to protect a real
   behaviour must be fixed in code, not removed. Check #3 touches Graph3D and needs your explicit decision.
3. Until then, these 10 stay listed as failing in every evidence record (`r18-EVIDENCE.md`, #3248).
