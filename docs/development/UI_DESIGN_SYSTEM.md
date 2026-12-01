# UI-DNA-01 — VOID CARAVAN UI design system v0.1
Status: design candidate / opening component implemented in STEP 02 branch, not global visual acceptance. User requested coherent tone and a redesigned skip. Existing approved title art, layout and gameplay are preserved. This is an implementation guideline, not permission to redesign the game or a separate Figma dependency.
## Identity
Warm spacefaring craft, not a SaaS dashboard: hand-painted worlds, antique brass navigation instruments, midnight ink, restrained starlight, fine orbital geometry. UI should feel like a travel log or ship instrument. Avoid neon-heavy sci-fi, oversized rounded pills, ornate noise, repetitive boxes, and generic app iconography. Decoration yields to readability.
## Semantic tokens
| Token | Hex | Purpose |
|---|---|---|
| Ink | #101322 | dark scrim, panels, cinematic transitions |
| Ivory | #FFF8EB | primary text, neutral glyphs |
| Gold | #E6C18B | selection, focus, meaningful progress |
| Brass | #BCA27A | subtle strokes, secondary ornaments |
| Mint | #A7EBD7 | positive/available |
| Danger | #E5988E | danger/error; pair with text/icon, not color alone |
Keep art colors independent. For important text choose a local scrim or shadow and verify WCAG AA-like 4.5:1 text contrast over actual art; do not assume palette alone passes.
## Typography and layout
Display titles: existing approved serif wordmark; do not replace. Interface/captions: Noto Sans KR Medium, ko/en same family, dynamic text in Godot, no baked text. Font sizes are viewport units, scale for DPR; caption 22–34, small utility 13–15, menu body 18–21 starting candidates. Build font subset must cover every used glyph; full localization/fallback planning before applying to other surfaces. 48x48 minimum touch region, 18-unit safe edge, 4/8/12/16/24 spacing rhythm. Test portrait and wide, long Korean/English labels, accessibility and keyboard. Clear hierarchy and generous negative space.
## Components
- Cinematic cue (implemented): artwork dominates; hidden by default, tap reveals right-aligned ivory “길게 눌러 건너뛰기” / “Hold to skip”; gold/brass orbital dial and double-chevron icon; feathered navy scrim for text, no large opaque panel or pill. A 1-second hold fills the orbit clockwise, release/drag outside cancels, controls hide after 5 seconds. Keyboard Escape hold. No language/audio controls or language hotkey over cinematic. Settings retain preferences. Fade entire frame through ink: 0.55 s out / 0.65 s in, 0.30 s skip exit, reduced motion bypasses animation.
- Primary action (candidate): warm brass/ivory emphasis, sparse frame, explicit label; disabled/pressed/focused variants.
- Secondary action (candidate): ink surface or text with fine brass edge; no competing emphasis.
- Settings / inventory / ship panels (candidate): quiet ink, segmented instrument-like structure, shared spacing, glyph+label, restrained detail.
- Cards (candidate): art-first, hierarchy name/cost/effect/ownership; role colors redundant with symbols and words. No card redesign until its step.
## Motion & QA
Use purposeful easing (0.18 s reveal, cinematic fades above), avoid distracting loops and layout shifts. Reduced motion, sound-off and saved locale must still work. Review actual Godot captures over all six plates, in both languages and portrait/wide, plus accessibility and press/release/skip. Compare art untouched outside overlay, no hard-cut between art plates, no regressions to Continue or save. No release before pending assets and integration/CI evidence.
## Source of truth
`game/src/ui/visual_tokens.gd` and `game/src/ui/cinematic_skip.gd` are the first reusable implementation. New components must reuse semantic tokens; proposed changes to established look require review. [ART-POLICY-01](ART_ASSET_PIPELINE.md) remains governing asset quality. Reference patterns (interaction, not copied visuals): EA FIFA 22 settings https://www.ea.com/able/resources/fifa/fifa-22/pc/game-settings ; The Uncertain: Light At The End hold-to-skip release notes https://store.steampowered.com/news/posts/?enddate=1618921059&feed=steam_community_announcements .
