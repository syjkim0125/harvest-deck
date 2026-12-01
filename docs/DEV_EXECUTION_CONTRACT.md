# VOID CARAVAN — current development contract (2026-11-30)

## 2026-11-30 — CURRENT: sequential player-experience development (DEV-POLICY-01)
User approved separate ongoing GDD planning and step-by-step development starting at the title screen, with design choices presented and recorded like planning. The authoritative execution gate is [development/SESSION_RESUME.md](development/SESSION_RESUME.md), [PLAYABLE_JOURNEY](development/PLAYABLE_JOURNEY.md) and [development decisions](development/DECISION_HISTORY.md). This overrides any earlier combat-first or parallel development priority below; CR-01 remains the approved combat design for STEP 09. Work only on the current explicitly approved slice. If awaiting design selection or user play acceptance, do not implement unrelated work or advance; no new feature/PR in that state. Technical QA and user acceptance are distinct. Keep one hourly automation scoped to the active step. Preserve GDD, existing saves, archived runtime and other projects. Current STEP 01 / DEV-001 awaits design choice. Existing open legacy PRs are not authorization to resume them.

## General execution policy (subject to current step gate)
One integrated hourly development/design/QA task; duplicates remain paused. Read [GDD](LIVING_GALAXY_VISION.md), [planning resume](planning/SESSION_RESUME.md), [decision history](planning/DECISION_HISTORY.md), [roadmap](ROADMAP.md), [progress](DEV_PROGRESS.md), [quality gate](FUN_FIRST_QUALITY_GATE.md), [art direction](ART_DIRECTION.md). Latest CR-01 is authoritative for combat. Read the latest approved D-number and pending decision from planning/SESSION_RESUME.md and DECISION_HISTORY.md on every run; all nonconflicting approvals remain valid. Do not hard-code the current planning checkpoint. Do not implement historical action instructions or restart the prior campaign. No history rewrite, preserve archive branch, approved world, exploration, operations, saves, accessibility and noncombat paths. Examples and tentative UI/art/values are not final approvals. Read relevant visual index/gallery/theory and source evidence; distinguish verified observations from references; no copied IP.

Before implementation inspect current main, pending relevant PRs and CI; choose one meaningful approved reversible improvement, change actual code/art/tests, verify exact head CI and inspect actual renders and browser inputs. Merge only if successful and conflict-free, verify published build SHA, record exact evidence and next action in progress. Human acceptance separate from functional pass. If CI pending save PR/head/next action; on failure capture actual error and retry supported path at most three times, fix logs. No actual call = NOT_RUN. Do not count documentation or scheduled executions as gameplay. Do not modify other projects. Historical prior execution policy is retained in git history at [pre-pivot contract](https://github.com/syjkim0125/harvest-deck/blob/08be498c42c062618d8ea7f873dc4f53857f8590/docs/DEV_EXECUTION_CONTRACT.md).

## 2026-11-30 — CR-01 전투 방향 변경 (사용자 승인 C)
사용자: "전투가 너무 꾸졌는데… 차라리 슬더스나 다키스트 던전 같은 느낌으로 갈까?" → 제안 A 단일 캐릭터 덱빌딩 / B 파티 RPG / C 파티 기반 턴제 덱빌딩 → "C로 가자".
**최신 승인:** 실시간 자유 항해·행성 탐험·채집·함선 생활/운영·경제·동료/생명체 수집은 유지하고, 지상 조우 전투는 별도 턴제 파티 덱빌딩으로 전환한다. 슬더스의 카드 조합·적 행동 예고·덱 성장 + 다키스트 던전의 동료 편성·진형·부상/위험 관리. 동료/생명체·직업·장비의 차이가 카드와 전술에 실제 반영되어야 한다. 함선 전투도 코발트 코어식 승무원/모듈 카드 운용을 별도 프로토타입 방향으로 검토하되 구체 함선 턴/위치/시간 규칙은 미결. 기존 실시간 탐험과 선택적 비전투 경로 보존. 기존 v0.17.2 실시간 액션은 archive/realtime-combat-v0.17.2 (공개 검증 SHA 08be498c42c062618d8ea7f873dc4f53857f8590)에 보존, 신규 전투는 별도 feature 브랜치에서 개발.
CR-01은 D01/D09/D13/D18/D20–23/D54–59/D91/D93/D98/D101/D106/D108 중 실시간 전투·직접 공격/회피·실시간 전술 순환을 요구하는 상충 부분에 우선한다. D14–17의 피해/협상/패배/함대, D18의 쿼터뷰 탐험, D19/D24–29의 탐험·생태, D30–53의 성장·동료·함선, D55/D60–67의 역할·획득·운용·편집·소유 조건, D106의 타격 피드백 및 접근성, D108의 카드 가독성 등 비상충 원칙은 유지. 기존 D번호 기록은 역사로 보존하고 최신 결정 이력에서 미결인 항목을 임의 승인하지 않는다.
파티 인원/진형 슬롯, 공유 덱 대 개별 덱, 턴 순서/에너지/드로우, 카드 수치·명칭·종류, 적 패턴/부상 강도/패배 처리, 전투 중 세계 시간, 함선 전투 세부, 최종 UI/아트는 미결. 가역적 실험용 값만 허용. 로그라이크의 강제 런 리셋/영구 손실을 새로 승인한 것은 아니다. 바닐라웨어 회화적 표현과 귀여운 개체의 실루엣 유지.
### CR-01 첫 전투 수직 슬라이스 (가설, 최종 수치 아님)
기존 Veyra/Thornback을 사용한 격리된 연습 전투로 먼저 검증: 예시 2–3인 파티, 공격/방어/교란/지원 카드, 적 행동 예고, 제한된 턴 자원, 카드 소유자/대상/진형 조건, 드로우·버림·재순환, 턴 종료, 명확한 승패/재시도/귀환. 한 가지 유효한 동료 연계와 적 행동에 대한 두 가지 의미 있는 대응을 같은 seed에서 비교한다. 카드 탭→대상 선택→짧고 강한 원본 연출(포즈·히트스톱·소리·피격)→상태 변화. 실제 전투 결과와 화면 정보 일치, 불가 이유 표시, 모바일 터치 및 접근성. 기존 저장/항해 복원과 비전투 경로 보존; 테스트 모드의 보상을 본편에 기록하지 않는다. 첫 프로토타입부터 최종 아트·파티 규칙을 확정하지 않는다.
검증: 모델 결정론/턴 전이/자원 상한/유효 대상/다운된 동료/카드 중복 실행 방지/승패, 실제 Godot 렌더 및 브라우저 입력·저장·복귀, 정확한 PR head CI 및 공개 SHA. 인간 재미 평가는 별도. P1 탐험·P2 동료·P3 통합은 턴제 핵심 재미 검토 뒤 진행. 기존 전투 10/10은 기술 기록이며 사용자 재미 불합격, 재개하지 않는다.
### 참고 자료 (2026-11-30 공개 설명 조회, 실제 영상/이미지 원본 미검증)
- Slay the Spire: https://store.steampowered.com/app/646570/Slay_the_Spire/ — 덱 구성/다양한 조우.
- Darkest Dungeon: https://store.steampowered.com/app/262060/Darkest_Dungeon/ — 턴제 파티와 원정 위험.
- Across the Obelisk: https://store.steampowered.com/app/1385380/Across_the_Obelisk/ — 파티 기반 덱빌딩 비교.
- Cobalt Core: https://store.steampowered.com/app/2179850/Cobalt_Core/ — 승무원 명령, 보호막/회피/무장.
- Wildfrost: https://store.steampowered.com/app/1811990/Wildfrost/ — 동료의 카드 기반 성장과 커스터마이징.
이전 채팅에 표시된 원본 이미지의 정확한 URL/바이트는 미확보; 검색 문구를 복구 완료로 표시하지 말고 신규 참고와 분리한다. 원작 UI/캐릭터/카드/에셋 복제 금지.
CR-01 전투 개발은 STEP 09 승인 후 별도 브랜치에서 진행. 기존 액션 캠페인 추가 회차 중단. 매시간 개발은 현재 승인 단계만. 승인된 방향만 확정, 기술 검증과 인간 재미를 구분.

## ASSET-QUALITY-01 (2026-12-01)
Mandatory for all future art production and asset integration: [common asset quality and delivery guidelines](ASSET_QUALITY_GUIDELINES.md). Current approved step gate remains unchanged.
