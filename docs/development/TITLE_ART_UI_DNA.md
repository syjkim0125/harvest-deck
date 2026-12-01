# DS-01 — Title-derived visual identity / B-3 extraction
Status: direction requested 2026-12-01; visual system candidate v0.2, component proposals pending review. User: “디자인 시스템은 우리 메인 타이틀 이미지에서 뽑아봐 너무 ai같애. 길게 눌러 건너뛰기 디자인은 저렇게 하자”. The existing orbital cinematic skip cue in PR #42 is APPROVED visually; preserve it, not a wholesale UI approval. Supersedes the generic UI-DNA v0.1 aesthetic proposal, not its approved skip or engineering/accessibility rules. No change to approved title, opening illustrations, gameplay or release gates.
## 1. Exact reference
DEV-001 B-3, the approved traveler touching noses with a small companion, ship, dawn landscape. Library `/VOID CARAVAN/Development/STEP 01 - Title/B-3.png`, libfile_f6e972547bfc8191af08490920bbec2c, file_000000008278821180c6b04a60c7cf37. Actual retrieved PNG: 1672×941, SHA256 f7a475ace2e02b015027d218c17c0a405ff86a86860f5fa7be7355be947478a4. Not a different title, web reference or regenerated substitute.
Extraction board (actual source crops and swatches, no generated textures): conversation artifact file_000000000e5482099e0bb49aa38d69ac, SHA256 738577440ed3c2ce31fa648868c00f2e5a98cb7aea81958745b9b4c4a3ee7650. Git binary not added. Source image and extraction are observations, not final component art.
## 2. Identity: lived-in frontier
The primary emotional contrast is the intimacy of traveler and companion versus a vast unknown landscape. Soft silhouettes, weathered travel gear, sunset warmth, lilac/blue atmosphere, natural material variation and restrained technical detail. Not a generic gold-on-black sci-fi dashboard. The ship is home and a practical tool, not a pristine futuristic control center. Avoid decorative excess, identical panels, shiny plastic, ubiquitous gradients, artificially ornate fantasy frames, and texture applied indiscriminately. Warm light is a meaningful accent, not a gold outline everywhere.
## 3. Source palette — measured, not invented
RGB medians from 17×17 patches at (x,y) in the 1672×941 original, sRGB. These are material/light references, not final UI tokens or a claim that every pair passes contrast.
| Sample | RGB hex | Center x,y | Visual source |
|---|---|---|---|
| Sunlight | #FDF5D4 | 1141,535 | setting sun |
| Sky blue | #7D88C3 | 1116,61 | distant atmosphere |
| Lilac | #BBA7CD | 1055,254 | twilight sky |
| Fabric rim light | #FCAB68 | 1055,866 | sunlit blanket |
| Scarf rust | #74281A | 269,380 | worn scarf |
| Compass brass | #AC6E3E | 400,866 | compass edge |
| Leather shadow | #331916 | 456,242 | dark travel gear/hair area |
| Companion mauve | #936075 | 868,744 | companion fur |
Use daylight cream / deep umber for readable paper, blue/lilac for distant world/map layers, amber for focused affordance, rust for selective travel accents; do not assign all material colors semantic status by default. Danger/recovery require redundant symbols and testable contrast. Existing opening skip colors remain frozen; derive future semantic pairs using actual screens, rather than globally replacing old tokens.
## 4. Material and shape grammar
- Folded chart and hand-drawn map: journal, discovery logs, quest/route records. Fine marks and fold lines only in margins or low contrast; clean text fields. Avoid noisy parchment under body text.
- Compass, buckles, goggles: tactile brass/metal for interactive navigation and controls, thin ticks, beveled edge only at key affordances, limited highlights. Circular geometry reserved for real circular/hold/progress/navigation functions, not every UI element.
- Faded scarf and stitched pack: weathered fabric and stitched leather for occasional inventory/companion accents; not universal leather buttons or thick borders. Soft asymmetric shape and warmth without artificial grunge.
- Painted ship hull: slightly worn painted metal for operational panels, functional seams and fasteners where plausible, clear flat information area. Distinguish materials by function, not decorative copy.
- Companion: rounded silhouette, gentle asymmetry, soft mauve/cream contrast, expressive face and warm rim light. No fixed companion identity or starting character inferred.
- Landscape: broad open space, large silhouettes, atmospheric depth, golden backlight; reserve open space and do not cover illustration with panels. Region palettes may differ within common light/material language.
## 5. UI application proposals (not approved layouts)
Journal/character creation: paper record or open page, ink text; choose lightweight readable surfaces rather than form-dashboard visuals. Inventory: clear item grid inside simple travel-kit organization, limited leather accents. Cards: illustrated record, clean cost/effect/owner hierarchy; test with D108/CR-01, not a fixed layout. Ship/navigation: restrained instrument cues on painted hull/ink, no giant generic neon HUD. Dialog: artwork and text first, small contextual prompts. Settings: quiet functional layout; existing language/audio preferences stay there. Keep approved wordmark and Noto Sans KR Medium independent runtime text; source art contains no UI type specimens, so typography cannot be extracted from it. Existing D90–95 and D103–108/CR-01 retained.
## 6. Approved skip exception / baseline
PR #42 orbital cue: no big pill, no left controls, ivory localized text + dark local scrim + small round brass orbit dial and chevrons. Tap reveals, 1s hold fills circle, release cancels; five-second hide, Escape hold. Existing 0.55s out/0.65s in, 0.30s skip exit unchanged. Keep exact implemented component until device QA; user visual approval does not imply build or public deployment verified.
## 7. Next design-system checkpoints
DS-01 review this source extraction; DS-02 typography, color semantic mapping and contrast; DS-03 component anatomy and material usage; DS-04 screen application comparisons (journal, inventory, ship, cards); DS-05 motion, accessibility and Godot component specs. IDs are proposed sequence only; coordinate with design session before creating duplicate decisions. Each candidate requires source-linked crops, comparison at actual viewport size, before/after and user approval. No global redesign or implementation before scoped approval. Design direction does not imply title HQ or opening PR release readiness.
