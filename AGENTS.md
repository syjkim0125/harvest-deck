# VOID CARAVAN — repository instructions

## Mandatory evidence before character design progression
Read [CHAR-VISUAL-QA-01](docs/design-system/CHARACTER_VISUAL_REVIEW_PROTOCOL.md) and apply it before pixel-character design. Do the actual reference inspection, landmark/proportion comparison, visual critique and before/after comparison; write the per-task evidence record (and run the structural validator) only for work the user asks to record or approve. A technical PASS or guideline read is not aesthetic PASS. Failed/rejected work stays at its Gate; never advance without the explicit user approval of that exact artifact. If repeated visual failures persist, change the production method or report the limitation rather than repeating the same approach. This is a repository workflow, not automated CI or proof of artistic quality.


## Recording and commits (2026-12-09, user)
Experiments, trials, drafts, comparison boards and rejected work are shown to the user in chat only. Do not commit them, write README/evidence records for them, or update archive indexes, unless the user explicitly asks to record or save that work. Commit approved results, code/assets the user asked for, and planning decisions (GDD/D-numbers/DEV decisions). This overrides any older "preserve/archive everything" wording in linked documents.

Read this file at the start of every repository session, including design-only work. Do not rely on previous chats. Latest explicit user authorization, GDD and DEV gates govern scope; this file does not authorize implementation, merge, deployment or STEP progression.

## Startup
Read [development resume](docs/development/SESSION_RESUME.md), [planning resume](docs/planning/SESSION_RESUME.md), [execution contract](docs/DEV_EXECUTION_CONTRACT.md). For design, read [design system](docs/design-system/DESIGN_SYSTEM.md), [execution guide](docs/design-system/DESIGN_SYSTEM_V1_EXECUTION.md), [art direction](docs/ART_DIRECTION.md), [visual archive policy](docs/design-system/VISUAL_ARCHIVE_POLICY.md).

## Character, creature, sprite, expression, animation and pixel art
Before creating or reviewing any such design, MUST open:
1. [Character design entrypoint](docs/design-system/CHARACTER_DESIGN_GUIDELINES.md), [CHAR-PIXEL-02](docs/design-system/NATIVE_PIXEL_CHARACTER_STANDARD.md), [source/page mapping](docs/design-system/PIXEL_RESEARCH_SOURCES.md), [QA template](docs/design-system/CHARACTER_PIXEL_QA_TEMPLATE.md). Read actual files.
2. [Character production flow](docs/design-system/CHARACTER_PRODUCTION_FLOW.md), [DS-05](docs/design-system/DS-05.md), [DS-07](docs/design-system/DS-07.md).
3. For pixels: [Pixel-by-Code](docs/design-system/PIXEL_BY_CODE.md), [face and goggles readability](docs/design-system/PIXEL_FACE_READABILITY.md), [asset pipeline](docs/development/ART_ASSET_PIPELINE.md).
4. [Visual archive index](docs/design-system/VISUAL_ARCHIVE_INDEX.md), exact approved source and target-specific latest feedback; starter captain: [CHAR-01](docs/design-system/starter/CHAR-01.md).

When a design record is kept, state revision, files actually read, applicable rules, approved identity, gate, evidence and unverified items. Missing sources must be disclosed; never invent research findings. RESEARCH_INTEGRATED; SOURCE_ARCHIVE_VERIFIED (original MD/PDF and 4 embedded examples in Library; [archive](docs/design-system/PIXEL_RESEARCH_ARCHIVE.md)). The approved pixel map or image is authoritative, whether drawn by code or made with generative AI (image or 3D model), automatic pixelization/downsampling or an editor (DEV-027). Apply Gate A–J and record rule IDs; no later gate after failure. No primitive-only completion or expansion before static visual approval. Do not expand visually rejected sprites into directions, parts or animation. Technical PASS is not visual acceptance. Generative AI and automatic downsampling are allowed production methods (DEV-027, 2026-12-09); record the tool, model, prompt/settings, generation ID and license terms, keep the generated original, and label the method honestly. Code-drawn pixels stay reproducible from their code. No fixed resolution, palette or universal SD proportions. Record shown assets only when the user asks (see Recording and commits). Keep runtime and STEP authorization separate.

If a client does not automatically load AGENTS.md, explicitly open it from README or the design entrypoint. An unrelated chat without repository access cannot be guaranteed to read it.
