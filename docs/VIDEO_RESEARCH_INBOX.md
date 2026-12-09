> **연구/기술 기록 전용 (2026-11-26):** [통합 GDD](LIVING_GALAXY_VISION.md)가 우선. 기존 시간별 실행 규칙, 구현 요청과 우선순위는 폐기. 연구 결과는 가설이며 구현 승인 아님. 자동화는 최신 실행 계약 기준. CR-01과 상충하는 과거 액션 전투 구현 제안은 폐기; 일반 명중·가독성·애니메이션 연구만 참고. 원본 검증 없는 주장 금지; vidIQ 잔액 부족 시 반복 호출 금지.

# VOID CARAVAN — YouTube Game Design Research (Six user videos verified)

> **Last audit: 2026-11-25 KST.** The original six user-supplied YouTube videos are now resolved via **vidIQ**. **All six original Korean/English caption tracks actually retrieved** (timed transcripts); **all six visually analyzed** via timestamped vidIQ walkthroughs. Every video now has both original-caption and automated scene-analysis evidence; **gameplay implementation itself remains unverified**. The old statement "YouTube could not be accessed" is now superseded.
>
> **Work split:** [Playable-vision review](SF_VISION_GAP_REVIEW.md) → [Theory & acceptance tests](GAME_DESIGN_THEORY.md) → [mechanic routing](REFERENCE_ROUTER.md) or [design routing](DESIGN_REFERENCE_ROUTER.md) → development/design PR. No copying of original game footage or artwork. Public YouTube presenter claims are **not independently proven scientific/market facts**.

## 1. Video registry / evidence status

| ID | Verified actual title · channel | Length | Direct video | What we verified and decision |
| --- | --- | --- | --- | --- |
| **U-001** | **잘 팔리는 인디 게임의 6가지 유형 (히트작 26개로 보기)** · MGD - Midnight Game Devs | 9:12 | [YouTube](https://youtu.be/gLtH71EnKBU?si=ZIdQ1uJfbE9H-543) | `TRANSCRIPT_AND_VISUAL_VERIFIED`: six marketing archetypes. **EXPERIMENT**: one sentence/gameplay GIF hook; not "six guaranteed success formulas". |
| **U-002** | **결과가 뻔한 게임이 재미없는 이유 · 눈덩이 vs 아무 장치 없음 vs 역전** · 밥따뚜 | 2:08 | [YouTube Short](https://youtube.com/shorts/kHjA7wGAa_g?si=kX-K6G2kC-fsgLTA) | `TRANSCRIPT_AND_VISUAL_VERIFIED`: simulated auto-battle comeback comparison; **HOLD** for future ship/boss fights, no forced rubberbanding in current exploration. |
| **U-003** | **비가 오면 캐릭터가 젖는 도트 인디게임** · Lunacy | 0:22 | [YouTube Short](https://youtube.com/shorts/loCtLnNPDtE?si=PQckC5z9H35Judbd) | `TRANSCRIPT_AND_VISUAL_VERIFIED`: staged rainfall, wet palette, atmosphere. **HOLD until meaningful exploration exists**. |
| **U-004** | **AI티 안나게 게임 캐릭터 만드는 방법 ┃미친 노하우 전수** · 개발자 김뽑희 | 12:02 | [YouTube](https://youtu.be/U-M_cP3Nw1Q?si=Xl3m0yaUVu39Vt_H) | `TRANSCRIPT_AND_VISUAL_VERIFIED`: visual style guide, silhouette tests, rejection log, side-by-side in-game previews. **ADOPT now for design pipeline.** |
| **U-005** | **때리는 순간 게임이 멈춘다? 손맛의 비밀은 0.15초, 9프레임** · 몬티 | 1:21 | [YouTube Short](https://youtube.com/shorts/QeXYjJFFF_E?si=t-iRB0cMm0WzHGqS) | `TRANSCRIPT_AND_VISUAL_VERIFIED`: 0 vs 3 vs 9 hit-stop *claimed* frame differences in examples. **HYPOTHESIS** for later D23 validation; 9 frames is not a universal optimum. |
| **U-006** | **AI 게임 리소스 제작에 사용할 수 있는 오픈소스 8가지 · 1편** · 오늘코딩 Todaycoding | 1:59 | [YouTube Short](https://youtube.com/shorts/_U5wuMhZXI0?si=PBcufKWirtUEzCl6) | `TRANSCRIPT_AND_VISUAL_VERIFIED`: four actual tools in **part 1**. **PILOT** only on proper asset pipeline; PixelOE may conflict with painterly 2D art. |

**Evidence lexicon:** `METADATA_VERIFIED` = known title/creator/description; `TRANSCRIPT_VERIFIED` = timestamped original caption data obtained via vidIQ; `TRANSCRIPT_AND_VISUAL_VERIFIED` = vidIQ also returned a timestamped visual/scene analysis; `IN_GAME_VALIDATED` = verified in our own Godot build + user play observation (none yet). vidIQ scene interpretations are **automated analyses**, not ground truth on exact physics/frame measurement. Preserve source quotes as short paraphrases and links rather than pasting complete YouTube captions.

## 2. U-001 · Six kinds of indie games: marketability is not the same as game feel

**Source video:** [gLtH71EnKBU](https://youtu.be/gLtH71EnKBU). Both original caption track and timestamped video-scene overview were retrieved with vidIQ; its examples visually include Tiny Glade, ANIMAL WELL, Untitled Goose Game, Dome Keeper and others. Presenter's framing is attributed to [Chris Zukowski, How To Market A Game](https://howtomarketagame.com/2022/11/21/six-types-of-best-selling-games/), *not* an academically proven taxonomy or a guarantee of sales. Sales figures in the video are **presenter-reported**, not independently audited here.

- **00:35–01:49: Visually beautiful:** Tiny Glade and ANIMAL WELL; a compelling screenshot/GIF can communicate the fantasy. **Our test**: actual *gameplay* capture must visibly show an inviting alien biome/companion; poster mockup alone fails.
- **01:49–03:16: High concept:** a one-sentence visual hook recognizable immediately. **Our candidate:** "작은 외계 친구들과 함께 살아 움직이는 은하를 항해하고, 위험한 행성을 탐험해 우주선을 키운다". Too many themes at launch dilute comprehension; A/B test an 8-second first-play GIF rather than listing 26 features.
- **03:16–04:50: Strong replay loop:** Dome Keeper, Balatro, etc.; the *consequence* of one risk/reward decision should tempt a new run. **Our test**: do players voluntarily choose one more planet after first return?
- **04:50–05:41: Systemic depth:** Factorio/RimWorld, emergent systems. **Danger**: huge simulation before a satisfying first 90 seconds. Add deeper factions only after a playable choice→result loop.
- **05:41–07:30: Underserved fans & funny sandboxes** plus **07:30–09:00: co-op/friendslop**: potentially relevant market positioning only; **do not change** the approved solo mobile SF RPG into a multiplayer meme sandbox just because it sold in other contexts.
- **Decision:** `EXPERIMENT`, **owner: independent review** for positioning and **development** for a first 90-sec visible player loop. No new marketing claims or revenue targets from cited examples.

## 3. U-002 · Outcomes decided too early, mild comeback instead of forced rubberbanding

**Source:** [kHjA7wGAa_g](https://youtube.com/shorts/kHjA7wGAa_g), by 밥따뚜. Original captions **and visual analysis of changing 3v3 match scenes + Monte Carlo probability graph** were retrieved; visual timing notes include **00:29–00:54 snowball, 00:55–01:09 no modifier, 01:10–01:40 comeback/over-tuned case**. Creator's score definition is invented for their demo, not a scientific metric.

- **00:15–00:31:** author models estimated win probability by continuing a copied 3v3 auto-battle state **160 Monte Carlo simulations** per instant, then plots its movement; the "dramatic match score" is **their invented visualization metric**, not an industry-wide established quality measure.
- **00:31–01:03:** runaway advantage (snowballing) and unmodified battles often became predictable before they actually ended.
- **01:03–01:34:** losing side gets a charge mechanic and final-survivor attack opportunity; the presenter reports **60 simulation runs per condition** and more reversals. These numbers are not independently reproduced here.
- **01:34–02:08:** overly strong comeback mechanisms shortened battles/undermined prior decisions; a losing player needs a *chance* to respond, not guaranteed rescue.
- **Transfer to VOID CARAVAN:** `HOLD` until ship duel/boss encounter with meaningful active player control is built. Then test whether the player still has a meaningful last defensive decision at 70–90% boss phase, without artificial HP-rubberbanding. **Avoid** adding arbitrary rubberbanding to faction wars, a simulation where outcomes should be consequential.

## 4. U-003 · Weather should interact with sprites and decisions, not be a passive background toggle

**Source:** [loCtLnNPDtE](https://youtube.com/shorts/loCtLnNPDtE). The visual analysis checked the original 22-second Short; around **0:00–0:05** sky lighting shifts/rain streaks arrive, and **0:06–0:12** wetness darkens visible clothing/pieces progressively. The narration claims a fuller weather/day-night system; the analysis **did not verify** all underlying climate algorithms.

- **Extracted principle:** environment → character **visible consequence**. A storm has time, physical presence, and local effect.
- **Our candidate:** on one alien planet, rain enters gradually, changes visor/cloth/foliage shading and weakens one environmental signal (while another emerges). A player responds by choosing a sheltered route or returning.
- **Actual priority:** `HOLD/P1`. A beautiful "wet" sprite with no playable path/discovery is inferior to an interactable two-route planet stage. Don't reuse Lunacy original pixels, characters, images or animation.

## 5. U-004 · Repeatable AI art quality comes from a visual system + rejection record

**Source:** [U-M_cP3Nw1Q](https://youtu.be/U-M_cP3Nw1Q). **Both Korean captions and vidIQ visual walkthrough were inspected**, including the creator's own Damaged Spirit project examples. These are **creator experiences** (not a controlled generalizable study).

- **00:47–01:18:** attractive isolated designs still became visually interchangeable; vague "make it better" produced random differences.
- **01:29–02:47:** a single punch needed **34 iterations** over roughly **19 hours** (creator-reported). Arm-only interpolation and composites broke body/face consistency; pose continuity mattered more than sheer frame count.
- **02:47–03:49:** accumulated **style/negative-choice document**; assign reference-image roles explicitly: one is **style authority**, another **pose/shape only**. For our project, style authority = **original approved VOID CARAVAN art sheet**, not a copyrighted Vanillaware screenshot.
- **04:39–05:06:** **solid-black silhouette test** exposed why superficially cute characters looked similar. Different species should have different volume architecture: shell/wing/antenna/plant/fungal/material.
- **05:07–06:35:** one boss design used creature identity, contrasting eye/motif, and differentiated idle/attack/hit/reaction pose timing.
- **07:07–08:43:** very concrete **in-game comparison against existing cards/assets**; isolated art approval is not enough. Side-by-side at target display size exposes over-large wings, outline mismatch and cramped framing.
- **09:20–10:07:** add consistent outlines, effect origins and projectile sizing; **do not patch unmatched frames by cutting/stretching limbs** if it corrupts pose anatomy.
- **10:08–11:41:** base creature variety on **materials/construction** (ink, paper, string instrument etc.), not simply new animal faces/colors.
- **Our immediate rule `ADOPT`:** every design PR needs a **style lock** (approved original), a 3–5 silhouette **black-fill contact sheet**, a **rejection log**, at least **two states that preserve head/limb identity** and **side-by-side 360×640 screenshot with one existing game character**. Do not merge a lovely isolated poster as finished sprite integration. Preserve cute Kindchenschema cues but avoid making all aliens identical baby dolls.

## 6. U-005 · Hitstop: impact differentiation, not magic 9-frame hardcode

**Source:** [QeXYjJFFF_E](https://youtube.com/shorts/QeXYjJFFF_E). Visual review:
- **00:00–00:30:** presenter demonstrates a strike with a freeze indicator and without freeze; both parties freeze on **actual hit**, not on miss.
- **00:31–00:51:** frames shown for light (3) vs heavy (9) attacks; 9 frames at 60fps would be 150ms. These are the presenter's design **illustrations**, *not a measured optimal value for our game*.
- **00:52–01:13:** tiny impact motion/spark on release and avoiding overly long pauses that interrupt rapid combos.
- **Our game:** the rejected SF prototype historically contained a ~55ms confirmed-contact pause (not a current baseline requirement). Test variants around `historical 55ms` vs `shorter on quick hit` and `moderately longer only on a heavy finisher`, while preserving input buffering and distinguishing **HIT / MISS / EVADE**. **No automatic 150ms everywhere**. Test at 60fps and unstable mobile fps, with reduced-motion setting. Compare the same encounter by recorded input and ask an actual player to identify increased punch without loss of responsiveness.
- **Historical decision:** earlier P0 experiment, superseded as an execution instruction. Retain D23 validation hypothesis only. **Avoid** claiming visual hitstop inherently guarantees a fun battle.

## 7. U-006 · Real animation pipelines, but don't force pixel art onto the painterly project

**Source:** [_U5wuMhZXI0](https://youtube.com/shorts/_U5wuMhZXI0), 1:59. The video says "**8 open-source tools**" but **this Part 1 introduces exactly 4**. Their public project sites were independently located and checked for existence:
- [2dimg2motion](https://github.com/WU-HAOTIAN34/2dimg2motion) — example 14-frame key-pose → inbetween sequence with alpha sprite sheets; candidate for original 2D creature **motion consistency pilot**, check code license and third-party model requirements before integration.
- [sprite-gen](https://github.com/aldegad/sprite-gen) — clean up alpha/background, extract generated video frames, assemble atlases; possible **post-processing** for Godot import. It does not by itself guarantee consistent anatomy across frames.
- [pixelfx](https://github.com/patch-gg/pixelfx) — library of **244 code-rendered pixel effects**; candidate only if its granularity, gamma and style match approved painterly 2D combat. Verify license before reuse.
- [PixelOE](https://github.com/KohakuBlueleaf/PixelOE) — contrast-aware pixelization/outline retention. **HOLD by default** because VOID CARAVAN's latest approval favors painterly, layered higher-resolution 2D **over forcing every image to a low-res pixel grid**.
- **Practical pipeline:** original approved style sheet → one creature with 3 distinct silhouette/pose states → a single animation tool pilot → clean transparent atlas → Godot import + linear/nearest compatibility and alignment check → mobile 360×640 preview → side-by-side with existing actual game art → PR. **No wholesale switch of rendering style, no copy of demo sprites and no assumed zero cost for external AI APIs.**

## U-007 — Synchronized impact feedback (2026-11-26)
Source: https://youtube.com/shorts/cv0-_-mYhsU ; 74 seconds; title/author/publication date not independently verified. vidIQ automated scene analysis, 10 credits previously charged, zero additional polling credits. 00:19–00:27 flat damage demo; 00:28–00:39 hitstop, knockback and synchronized sound comparison; 01:00–01:02 hit flash. Not direct gameplay or proof of universal optimal timing. EXPERIMENT, extends U-005 with audio synchronization. P0-VISION-002: after existing exploration priority, inspect sf_belt_scroll.gd strike/impact_pause and route confirmed hits through one synchronized feedback event; misses must not trigger it. Compare existing ~55ms baseline with light 40–60ms and heavy 90–120ms as proposed trial values only. Test hit/miss/evade, input buffering and 60fps/variable mobile fps; capture identical encounter A/B with audio and obtain human feedback. Design: Amber Mantis PR #5 contact/recoil poses, compare in actual 360×640 screen, not poster. No game code changed or play verification performed. Development and design sessions should read this PR; retain P0-VISION-001 as first priority.

## U-008 — Mobile UX (2026-11-26)
Source https://youtu.be/bnN0bVD4KgY. Korean transcript previously verified 0:00–8:07; visuals not independently inspected. ADOPT consistent roles, smaller HUD, contextual hints, touch state and clear waiting/undo safeguards. See design PR #4 docs/design/u008-mobile-ux-acceptance-20261126.md. #11 integrates exploration/combat hints and extraction waiting; navigation HUD experiment in next development PR. Native capture and human mobile acceptance remain separate.

## U-009 — pending source verification
Source https://youtu.be/-nomd_TO3pg. PENDING_SOURCE_VERIFICATION; vidIQ credit balance exhausted and direct source unavailable in prior sessions. No interpretation, title, claims or adoption until source verified. Do not buy additional credits or repeat paid calls.

## User video — P35fOgNdx_k
[P35fOgNdx_k](https://youtu.be/P35fOgNdx_k): PENDING_SOURCE_VERIFICATION. No title, transcript, timestamp or scene claim. Zelda design research based on developer sources in GDD. No vidIQ credit used.

## User video — _srMXMIRVA8 (2026-11-29)
Source https://youtu.be/_srMXMIRVA8?si=RK2hhX8uIFam7Dl5. User requested review for pixel sprite sheet production before adoption. PENDING_SOURCE_VERIFICATION: direct YouTube access failed, exact ID web search returned no result, vidIQ transcript request rejected for insufficient credits; balance confirmed 0, refill 2026-12-25, no credits charged. No title, method, scene, timestamp or adoption claim. Do not repeat paid calls unless user confirms new credits; no purchase. Independent official-doc-based candidate workflow and A/B acceptance gates: [sprite sheet pipeline review](planning/SPRITE_SHEET_PIPELINE_REVIEW_20261129.md). Keep D109 pending; not a new design decision.

## U-010~U-012 — AI 픽셀 아트 도구 영상 3편 (2026-12-09, 사용자가 스크립트 붙여넣음)
근거: 사용자가 YouTube '스크립트 표시' 내용을 붙여넣음(`TRANSCRIPT_USER_PASTED`). 영상 화면·설명란 링크는 확인 못 함(이 서버에서 YouTube 페이지는 봇 확인으로 막힘, 제목·채널만 oEmbed로 확인). 발표자 주장은 검증된 사실이 아님.

| ID | 영상 | 핵심 내용(스크립트 기준) | 우리 게임 관련성 |
|---|---|---|---|
| U-010 | [I Created a NEW 4K Pixel Animation Style With Claude AI (FREE Plugin)](https://www.youtube.com/watch?v=80A7nWA3LJY) · Grow With Kaz · 10:36 | 유튜브 이야기 영상(역사·동기부여)용. 대본 → ElevenLabs 음성 → 설명란의 무료 Claude 스킬 설치 → Claude가 등장인물·소품 '캐릭터 시트'를 먼저 만들고 승인받은 뒤 영상 생성. 유료 커뮤니티 홍보 비중 큼 | **낮음.** 게임 스프라이트가 아니라 영상 제작. 배울 점은 "애니메이션 전에 캐릭터 시트 승인" 하나 — 이미 우리 Gate 절차와 같음. 플러그인 자체는 링크 미확인 |
| U-011 | [Claude Opus 5.5 Creates … Pixel Art Godot Game At Two Resolutions (Pixel Engine)](https://www.youtube.com/watch?v=OEhwzNVn5Ds) · Letta Corporation · 15:00 | **Pixel Engine MCP**(claude.ai '사용자 지정 커넥터'로 추가, Pixel Engine 계정 로그인)로 Claude가 캐릭터·소품·애니메이션 직접 생성. 같은 게임을 저해상도(예 30×33)·고해상도(예 82×95) 두 벌로. 걷기 앞·뒤·옆, 대기, 휘파람 동작. Godot 편집기를 조작하는 무료 오픈소스 MCP(Godot 에셋 라이브러리 'Godot AI')도 사용. 안드로이드에서 실행. 비용 주장: Pixel Engine 약 $5(2,000크레딧 $12), Claude Max로 약 3시간 | **높음.** Godot·모바일·방향별 걷기가 우리와 같음. 교훈: "모든 에셋의 픽셀 크기를 하나로 통일"(32/64/128 섞지 말 것) — 우리 roster의 높이 기준과 같은 원칙 |
| U-012 | [I Created a Pixel Art Godot Game With Claude Opus 5.5 and Meowa](https://www.youtube.com/watch?v=QDF3eGyTy5A) · Letta Corporation · 13:33 | **Meowa**(웹 화이트보드 + 내장 AI 에이전트): 원화 한 장에서 특정 캐릭터만 뽑아 픽셀화, '애니메이트'(8프레임·720p·배경 제거·루프), 해상도 최대 256, 소품·UI 시트, '유니버설 편집'(무기 교체 등), **Godot 패키지 내보내기**(AnimatedSprite2D 장면 + SpriteFrames 자동 구성). 그 뒤 Claude + Godot AI MCP로 게임 제작 | **높음.** "원화 → 픽셀 캐릭터 → 동작 → Godot" 전 과정이 우리 요구와 가장 가까움. 가격·라이선스 미확인 |

### 판정·주의
- 두 도구(Pixel Engine, Meowa)는 **AI가 그린 래스터**다. 저장소 규칙 CHAR-PIXEL-02(M01/M12)는 AI 래스터를 '승인된 원본 픽셀 지도'로 인정하지 않으므로, 쓰려면 앞서 Gemini 정리본과 같은 **예외 범위를 사용자가 결정**해야 함.
- 다음 시험 후보(사용자 결정 대기): 렌 원화로 Meowa 또는 Pixel Engine에서 걷기 4방향 생성 → pixel-roster·KayKit+FormFrame 결과와 같은 크기로 비교. 계정·크레딧은 사용자 몫. Pixel Engine은 커넥터로 추가되면 이 세션에서 직접 호출 가능할 수 있음(미확인).
- 'Godot AI' 편집기 MCP는 로컬 편집기 작업용 — 클라우드 세션은 파일을 직접 고치므로 필수 아님.

## U-013 — "AI로 2D 게임 만들 때의 실전 공식" 발췌 (2026-12-09, 사용자 붙여넣기 8:17~9:48, 영상 제목·채널 미확인)
근거: `TRANSCRIPT_USER_PASTED`(일부 구간). 발표자 경험담이며 검증된 사실 아님.

| 발표자 주장 | 우리 실험 근거와 대조 | 우리 프로젝트 적용 |
|---|---|---|
| 움직이는 캐릭터·몬스터는 에셋을 사거나 외주, 배경·UI는 그 화풍에 AI로 맞춰라 | 일치: AI 생성 3D·2D 캐릭터는 정체성이 무너짐(3d-trial E1~E12) | **이름 있는 동료 6명**: 산 에셋으로는 우리 원화를 대체 못 함 → 현행(원화→pixel-roster→조각 이동 동작, 2d-anim-trial) 유지, 예산이 생기면 핵심 캐릭터만 외주 검토. **이름 없는 적·몬스터·NPC**: 무료 CC0 팩(OpenGameArt·Kenney 등)을 우리 팔레트로 재채색해 쓰는 안을 후보로 |
| 아이콘은 AI로 쉬움, 스킬 이펙트는 PixelFX류가 대부분 해결하지만 톤이 획일적이면 AI 티 | 저장소에 pixelfx 스킬(244 이펙트) 이미 있음, 시험만 승인 상태 | 이펙트는 pixelfx 사용 가능 후보. 단 **우리 팔레트로 재채색·타이밍 조정·종류 최소화**로 획일감 제거. 아이콘의 AI 생성 허용 여부는 사용자 결정(현 규칙은 캐릭터에만 명시) |
| 3D 소품은 Opus가 코드로 만든 게 산 것보다 나을 때도 있음 | 일치: 코드 조립 모델(E11)이 AI 생성(E12)보다 원화 요소를 잘 지킴 | 소품·함선 부품·UI 장식처럼 **단순 형태는 코드 제작**이 유리(재현 가능, 규칙 부합) |
| AI는 3D는 꽤 잘하지만 2D 픽셀은 약함, 캐릭터는 아직. 동작은 Mixamo가 쓸 만 | 부분 일치: 3D→픽셀 렌더 자체는 깨끗했으나 캐릭터 모델이 병목 | 3D 캐릭터 경로는 보류(3d-trial 결론). Mixamo는 무료지만 Adobe 계정 필요 — 다시 3D를 열 때 후보 |
| 픽셀 게임은 에셋 구매 아니면 AI 티를 벗기 어렵고, Tripo(유료)로 3D가 낫다 | Tripo는 유료라 사용자 방침("유료는 쓰지 말자")으로 제외 | 해당 없음 |
| 마지막 AI 티를 벗기는 건 사람의 눈과 시간 | 일치: U-004(거절 기록·나란히 비교), Gate 승인 절차 | 모든 산출물은 **사용자 눈 확인 후 채택** 유지. 거절도 기록 |
