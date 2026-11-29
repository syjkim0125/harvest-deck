# VOID CARAVAN — combat self-review campaign
2026-11-29 KST. User asks to autonomously implement, compare against Hades/Absolum and improve about ten times before requesting their next playtest. P0b supersedes repeated user approval for provisional experiments, not the GDD approval rules. Baseline v0.7, merged #24 5562d06c16d4f87f614b6c62697f165b43f0cdaa, public SHA verified in Actions 46245177097. D01–D112 approved; D113 pending at setup; re-read latest decisions each run.

## Count
**0 / 10 completed improvement cycles.** This setup is not a development cycle. Prior v0.7 work is the baseline, not a counted iteration. Latest scheduled run reported no actual GitHub work; that is NOT_RUN, not a successful cycle.

## Review method (apply every cycle)
1. Read current main, open PRs, previous evidence and approved D IDs. Resolve unfinished CI/deployment first. Choose one concrete remaining weakness based on actual current gameplay/evidence, not the next number on a checklist.
2. Examine specific reference material: Hades/Hades II direct action cadence, positional decisions and readable telegraphs; Absolum anticipation/contact/recovery, movement/attack rhythm and weight. Use official footage/dev material or existing REF-20/21/39/40 with exact source links. For deck choices use D54–59/D65–66/D108, compare against an action-only control and at least two compositions or meaningful tactical sequences once available. Never infer timing from still screenshots or pretend to play commercial games. If videos cannot be viewed, explicitly state and use actual accessible footage/stills/developer descriptions and own engine evidence.
3. Before coding record one causal diagnosis, proposed change, observable pass/fail condition, relevant approved D IDs, and comparison scenario. Prototype details are reversible; preserve approved direction. No feature creep or IP/asset copying.
4. Actually implement and run the candidate. Attempt own playable browser/engine input path, including drag + attack + evade + card input; if unavailable, actual viewport automated inputs and sequential rendered frames/traces, with real-device/audio/user perception NOT_RUN. Compare baseline vs candidate under matched conditions, not CI alone. Review the evidence critically as a separate review pass; reject or revise weak changes. Re-run existing regressions, exact-head CI, merge only when successful; verify public SHA. No new systems just to meet a count.
5. Count only a distinct, implemented, verified improvement with durable review evidence, a specific player-facing consequence, commit/PR, passing exact-head CI, and publication SHA. Failed experiments, documentation-only edits, repeated builds, waiting, unverified claims, and duplicated changes are not counted. Preserve rejected/blocked attempts separately. Do not artificially split one change into ten. If possible, complete multiple genuine sequential cycles in one execution, but only after reviewing each result and retaining distinct evidence. If time limited, save resumable state and carry on at next scheduled run.
6. Record next weakness. Do not require human feedback every cycle; ask only for necessary access/approval or after campaign. Self-evaluation is NOT human acceptance. All original GDD rules remain, final numerical/art/content decisions not approved by experiments. Do not sacrifice one-handed/mobile accessibility, optional noncombat path, save compatibility, or ship/crew state.

## Candidate review themes (adaptive, not pre-approved features)
1. A coherent direct-action + context hand slice (not just skill buttons).
2. Input intention, responsive movement/attack/evade/card transitions, avoid touch conflicts.
3. Attack anticipation, directional pose/weight, contact/reaction/recovery coherence.
4. Enemy readable threat/position windows and tactical consequences.
5. Card timing and eligibility, meaningful rotation rather than fixed skills.
6. Shared tactical resource, useful-action recovery, whiff/idle exploit checks.
7. Build/hand composition consequences, at least two distinctive play patterns; safe editing and encounter constraints.
8. Enemy/action/card audiovisual layering and mobile readability, accessibility.
9. Variation and repeatable decisions in existing encounters; optional bypass retained.
10. Integrated playtest, regressions and remaining weak point based on actual evidence.
These are review lenses, not ten mandatory features. A round may return to earlier shortcomings.

## Completion report
After 10 counted cycles, deliver one consolidated Korean report with starting vs final playable version, exact build/commit, short before/after moving evidence or sequential-frame comparison (mark limits), per-cycle change and reviewer findings, known flaws, and two short user playtest tasks. Do not claim parity with Hades/Absolum or guaranteed fun. Until then avoid requests for routine user review; concise progress/failure reports are acceptable. After delivery keep the existing development automation active, resume P1 exploration/P2 crew/P3 integration within latest approved decisions; don't repeatedly deliver the same campaign report.

## Cycle records
| Cycle | Hypothesis and source | Implementation / PR / commit | Actual comparison and QA / published SHA | Self-review outcome / remaining flaw |
|---|---|---|---|---|
| — | Setup only | No runtime change | NOT_RUN | 0 / 10 |

## Rejected / blocked attempts
- Before campaign: latest scheduled run said no actual GitHub calls or code change; underlying reason unconfirmed. Do not count. Follow existing recovery contract: discover actual tools, attempt call, use exact errors and retry alternate supported path. If access or engine execution impossible, record actual blocker, not a fictional success.

## Cycle 01 in progress (not counted)
Hypothesis: existing v0.7 attack/dodge has only one meaningful timing choice; tactical resource and rotating hand should create distinct counter/position decisions. Hades II [Unseen update](https://www.supergiantgames.com/blog/hades2-unseen-update/) official description focuses core combat/guardian encounters; Absolum [official gameplay trailer page](https://www.dotemu.com/absolum-gameplay-trailer-shows-brawler-genre-evolution/) describes distinct fighter skill sets; reference text and prior REF-39/40 evidence only, original commercial gameplay/video not played. Candidate D21–23/D54–59/D65–66/D106/D108: guard vs pressure presets, small hand, bounded shared energy, valid hit/evade bonus, brace block vs close warning interrupt vs recover spacing advance, paid cycle; no new enemy, fixed damage or final card approval. Matched control/guard/pressure capture; failure if card free reroll, no actual outcome, touch loses movement, base attack blocked, regressions or visual overload. Implementation and tests in cycle01 PR; exact-head CI/review/publication pending. 0/10 until verified. No routine human feedback requested.
