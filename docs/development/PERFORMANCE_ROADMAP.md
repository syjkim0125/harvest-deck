# VOID CARAVAN performance roadmap
Status: proposed budgets and staged implementation; measurements must be attached before marking a stage complete.

| ID | Scope | Acceptance / guardrail |
| --- | --- | --- |
| OPT-01 | CI and deploy | focused draft checks, bounded per-test time, full release regression, successful public Pages commit check |
| OPT-02 | asset delivery | preserve source art SHA256; measure actual transfer bytes, first usable title, and scene readiness; generate quality-checked mobile/desktop derivatives only after baseline |
| OPT-03 | memory | compressed transport until Godot decode, at most current/next opening textures, cancel stale requests, release native/JS buffers, measure peak/residual memory |
| OPT-04 | render | profile frame time and draw calls before altering visuals; dirty-region or event-driven static UI; preserve timing and combat feel |
| OPT-05 | mobile | representative physical devices, viewport/DPR and quality tiers, 30 FPS baseline target |
| OPT-06 | regressions | store reproducible device/network/commit-specific metrics; PC 60 FPS and 3 s first usable title are targets, not measured facts |
| OPT-07 | galaxy | bound active-region work; coarse offscreen simulation only after deterministic equivalence tests |

Current work: OPT-01 in progress, OPT-03 compressed WebP transport and cancellation candidate. Original six lossless plates remain unchanged (14.144 MB decimal total). For RGBA8, one 1672x941 decoded image occupies about 6.29 MB before overhead; 3840x2160 occupies 33.18 MB. Avoid the former browser-side RGBA canvas staging copy. Native decoder support and actual WebGL playback must pass CI. No claim of measured memory/FPS improvement yet. Initial total network transfer includes WASM and JS, not only PCK; record each separately before choosing a hard download budget.

## Next measured checkpoint
- Added headless checks for manifest-parsed landscape, Retina, 4K, portrait, save-data and max texture tier selection.
- Browser QA collects both title and opening failures independently instead of stopping after title failure.
- Opening QA records scene-ready timestamps and verifies a maximum of two retained textures and two pending jobs at each scene start. These are count assertions, not a measurement of process RSS or GPU memory.
- No source art or timing changes. OPT-01 remains blocked on browser validation; OPT-02/03 candidates are unverified until CI passes.

## OPT-04 first implementation
- Reuse immutable, exact-color StyleBoxFlat resources in title and flight UI (scene-local, 64-entry bound). Test same-style identity, distinct border geometry, cache cap.
- Build title menu row strings once per draw; retain button geometry and colors.
- Do not submit entirely offscreen flight marker textures; keep navigation hints and model simulation.
- Rebuild the cinematic skip dial only when text/progress changes; opacity-only changes use CanvasItem modulation. Stop repeating zero-alpha writes after fade-in. Keep existing timing, input, art and dial geometry.
- Focused browser CI previously timed out during Chromium installation (not a game runtime verdict). Cache pinned headless Chromium separately and extend install deadline; skip downloading the unused full browser binary. OPT-04 remains candidate until regression tests and real performance profiling pass; no claimed FPS gain. Other scenes and combat drawing are unchanged.

## Verified baseline and OPT-05 candidate (2026-12-02)
- Focused preview run 46892815228 on aa79ff45 passed: all title tiers, real six-plate opening, natural flight entry, and bounded opening texture/job assertions. Verified web artifact 15610516804 (45,820,896 bytes compressed archive; not initial page download size). Full release regression and production deployment were not run for this draft.
- OPT-05: cap mobile presentation to 60 FPS (preserve any existing lower cap and all desktop preferences). Detect native mobile or browser mobile/touch hint. Preserve delta-based simulation and approved animation timings; no forced low-quality image replacements. Existing save-data tier selection remains unchanged.
- Add deterministic mobile policy tests and browser profile/cap assertions. This is a configured frame cap, not a measured FPS, power, or temperature improvement. Physical iOS/Android profiling and sustained play checks remain open.
- Integrate latest main with a merge commit without overwriting other sessions; after focused verification, mark ready for full regression. Do not merge or deploy a failing release.

## OPT-06 performance regression implementation
- Mobile candidate a2e1d0d passed focused CI 46895329567, including mobile profile/cap assertions. Physical-device measurements remain unverified.
- Collect first-title and settled-title timestamps, per-origin ResourceTiming bytes, browser requestAnimationFrame p50/p95/max, scene-ready timestamps, and bounded texture/job counts. Browser cadence is explicitly not engine FPS.
- Report stored core/PCK/WASM and opening sizes separately from HTTP bytes and estimated gzip. Initial budgets: existing PCK <16 MB, opening lossless plates <=15 MB, five title profiles and six opening scenes, <=2 live opening textures/requests. Source hashes remain gated in CI.
- Persist JSON and Markdown artifacts per commit; compare the last compatible green focused run using scoped Actions cache. Warn at >25% plus 300ms timing increase, >30% plus 5ms p95 cadence increase, >15% plus 250KB file growth. These are conservative initial alert thresholds, not production SLAs. Deterministic budget breaches fail CI, noisy timing alerts do not. Cache miss records first reference. Release CI also checks absolute budgets.
- No real battery/thermal or GPU memory measurement. Review first actual report before declaring OPT-06 verified; expand to flight/combat and physical-device profiling later.

## OPT-07 first sector-local scaling implementation
- Prior full and focused runs (46897074680, 46897075124) reached flight after all six plates but failed on browser RAF telemetry page errors. Move cadence sampling into a Chromium isolated execution world; preserve genuine page-error gates. Measurement failures produce advisory no-sample reports, not fabricated frame timings.
- Current game contains a single local star system and two discovery POIs, not a populated galaxy. Keep exact simulation time, movement, discovery radius/order, contact priority, surface combat, crew work, and v1 saves. Memoize analytic NPC locations per simulation timestamp, and avoid repeated distance computation in nearby interaction selection.
- Add a sector-local static point grid with small-set direct-scan fallback, exact distance check, stable registration order and broad-query direct-scan fallback. Use for discovery; do not use a static index for moving ships. Tests cover negative cells, strict boundaries, 10,000 synthetic points, candidate counts and randomized brute-force equivalence. This is a scaling foundation, not a benchmark of actual 10k live NPCs.
- Future inactive-sector economy and event processing must use simulation time (not wall time), persisted deterministic events, and equivalence tests before reducing tick frequency. No unapproved changes to active combat, offscreen progression, or save schema. Physical profiling and populated galaxy integration remain open.
