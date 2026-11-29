# Sprite sheet pipeline review — 2026-11-29

## Decision
- User video https://youtu.be/_srMXMIRVA8?si=RK2hhX8uIFam7Dl5: **HOLD / PENDING_SOURCE_VERIFICATION**. Direct access and exact ID search failed; vidIQ credits 0, no charge. No video-specific technique asserted.
- Independent production workflow: **EXPERIMENT** when relevant approved slice reaches character animation/VFX. No final tool/style adoption, no purchase or install. Do not restore discarded assets/code. D109 remains pending.

## Sources actually checked
- Pixel Composer official [render sprite sheet](https://docs.pixel-composer.com/nodes/compose/render_sprite_sheet.html), [image sheet converter](https://docs.pixel-composer.com/nodes/io/image/converter/image_sheet.html), [export](https://docs.pixel-composer.com/exporting), [overview](https://docs.pixel-composer.com/): node-based VFX compositor, keyframe animation, image array/sheet conversion and export; not evidence it automatically makes consistent character motion.
- Aseprite official [sprite sheet](https://aseprite.org/docs/sprite-sheet/), [CLI](https://aseprite.org/docs/cli/), [tags](https://aseprite.com/docs/tags/): animation grouping and sheet/JSON export.
- Godot stable official [2D sprite animation](https://docs.godotengine.org/en/stable/tutorials/2d/2d_sprite_animation.html), [AnimatedSprite2D](https://docs.godotengine.org/en/stable/classes/class_animatedsprite2d.html): SpriteFrames can animate sheet/individual frames.

## Candidate pipeline
1. Original character master: model sheet, palette, proportions, light direction, material, silhouette. Keep source editable and provenance/license manifest.
2. Key poses: idle, walk, attack preparation/contact/recovery, hit; optional direction variants as needed. Anchor at feet/ground contact (creature-specific equivalent). Same canvas/pivot, stable proportions and costume details, transparent background, no cropped limbs. AI-generated frames are drafts; reject drift/extra limbs. Prioritize authored key poses over blind interpolation.
3. Compare matching original character in low-res pixel and higher-res painterly sprites against the same approved environment at actual screen scale. Nearest for pixel candidate, suitable filtering for painterly candidate. Do not mix without intentional consistency. 64/128 px cells or 4–8 frames are possible trial values, not mandated standards. Frame count follows action/readability.
4. Optional Pixel Composer for procedural glow, smoke, particles, thruster, impact effects and sheet assembly, not mandatory primary character drawing. Aseprite or equivalent for frame edits/tags/export. Separate VFX from body to avoid occlusion, retain event timing.
5. Export transparent PNG sheet + metadata (frame rectangles, per-frame duration, action/direction, loop, pivot, contact event, source version); stable frame order, padding/extrusion where applicable, avoid texture bleed. Godot SpriteFrames playback and animation events tied to actual state/contact, gameplay collision and damage authoritative, not duplicate damage by rendered frame. Do not introduce tool dependencies until licenses/security/export reproducibility reviewed.

## Acceptance gates
- Same silhouette, proportions, colors, light direction, pivot throughout; no visible jitter, flicker, clipping, frame bleed or foot sliding at actual screen scale.
- Idle/walk loop seamless; anticipation/contact/recovery readable; miss not reported as hit; D106 synchronized impact and D94 accessibility maintained. Responsive controls and correct direction changes.
- Test 360x640 and 393x852 portrait examples, side-by-side identical scene; test target mobile build for frame time, atlas size/texture memory, readability, and human perceived feel. Record actual asset creation/edit time, rejection count, repeatability; compare manual baseline. No claimed measured result yet.
- Retain editable sources, exported sheet/metadata, GIF or capture preview, reproduction steps and review outcome. Accept only after actual playback and comparison; no global pixel-art switch. User final art approval separate.

## Status
Video review blocked. Tool capabilities checked via official documentation only; no tools installed, assets generated, or game tests run. The integrated development session may review at its next relevant approved animation task; do not change milestone order or assume video endorsed.
