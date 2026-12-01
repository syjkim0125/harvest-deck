# FUN FIRST — current quality gates (2026-11-30)

User rejected v0.6 and the later realtime action campaign despite ten verified technical cycles. Historical P0/P0b instructions are retired; see [archived quality gate](https://github.com/syjkim0125/harvest-deck/blob/08be498c42c062618d8ea7f873dc4f53857f8590/docs/FUN_FIRST_QUALITY_GATE.md) and [campaign ledger](COMBAT_ITERATION_LEDGER.md). No technical pass implies fun.

## CR-01 최신 사용자 평가 (2026-11-30)
실시간 전투 10회 기술 검증 후 사용자 재미 불합격(HUMAN_REJECTED). 기존 P0/P0b 액션 방향은 종료; CR-01이 상충 지시보다 우선.
### CR-01 첫 전투 수직 슬라이스 (가설, 최종 수치 아님)
기존 Veyra/Thornback을 사용한 격리된 연습 전투로 먼저 검증: D120의 기본 3~4인 파티 (격리 실험용 축소 파티는 명시적인 테스트 후보), 공격/방어/교란/지원 카드, 적 행동 예고, 제한된 턴 자원, 카드 소유자/대상/진형 조건, 드로우·버림·재순환, 턴 종료, 명확한 승패/재시도/귀환. 한 가지 유효한 동료 연계와 적 행동에 대한 두 가지 의미 있는 대응을 같은 seed에서 비교한다. 카드 탭→대상 선택→짧고 강한 원본 연출(포즈·히트스톱·소리·피격)→상태 변화. 실제 전투 결과와 화면 정보 일치, 불가 이유 표시, 모바일 터치 및 접근성. 기존 저장/항해 복원과 비전투 경로 보존; 테스트 모드의 보상을 본편에 기록하지 않는다. 첫 프로토타입부터 최종 아트·파티 규칙을 확정하지 않는다.
검증: 모델 결정론/턴 전이/자원 상한/유효 대상/다운된 동료/카드 중복 실행 방지/승패, 실제 Godot 렌더 및 브라우저 입력·저장·복귀, 정확한 PR head CI 및 공개 SHA. 인간 재미 평가는 별도. P1/P2/P3는 품질 검증 범위 명칭이며 실행 순서는 DEV-POLICY-01의 STEP 01부터 순차 진행을 따른다. 전투는 STEP 09 승인 이후에만 개발한다. 기존 전투 10/10은 기술 기록이며 사용자 재미 불합격, 재개하지 않는다.
### 참고 자료 (2026-11-30 공개 설명 조회, 실제 영상/이미지 원본 미검증)
- Slay the Spire: https://store.steampowered.com/app/646570/Slay_the_Spire/ — 덱 구성/다양한 조우.
- Darkest Dungeon: https://store.steampowered.com/app/262060/Darkest_Dungeon/ — 턴제 파티와 원정 위험.
- Across the Obelisk: https://store.steampowered.com/app/1385380/Across_the_Obelisk/ — 파티 기반 덱빌딩 비교.
- Cobalt Core: https://store.steampowered.com/app/2179850/Cobalt_Core/ — 승무원 명령, 보호막/회피/무장.
- Wildfrost: https://store.steampowered.com/app/1811990/Wildfrost/ — 동료의 카드 기반 성장과 커스터마이징.
이전 채팅에 표시된 원본 이미지의 정확한 URL/바이트는 미확보; 검색 문구를 복구 완료로 표시하지 말고 신규 참고와 분리한다. 원작 UI/캐릭터/카드/에셋 복제 금지.


## Preserved exploration/crew/integration goals and general quality gates
- Exploration: walking to named objects, one explicit survey/pickup, no information that materially changes a later choice. Landscape is too sparse and clues are largely labels.
- Cabin/crew: autonomous movement, sorting and checks/XP counters work, but sorting has no useful downstream consequence and work priorities have little opportunity cost. Ship is a corridor with an order menu rather than a home with useful outcomes. No forced chores.
P1: one 60–120s voluntary exploration loop in existing Veyra (not new map). A discoverable clue should change a choice; two meaningful alternatives with actual downstream value. Test without quest arrows/tutorial text, maintain bypass and return. Candidate mechanics only if already approved; otherwise isolate reversible prototype and request approval for final details.
P2: one useful ship/crew loop connecting a recovered resource or information to a real preparation outcome. Observe priority trade-off, visible behavior, actual consequence; no meaningless counters, chores, new recruitment/starting character assumptions. Reuse existing assets/space.
P3: integrate the successful parts into a short coherent repeatable slice (flight -> notice -> choose -> explore -> return -> useful consequence -> next goal), compare human playtest before expanding new milestones. Start flow follows planning D109+ only after approval.
## Required deliverable / pass criteria per run
- Before implementation: one named player emotion/decision, one observed reference mechanic with evidence link, one reason the current build fails, hypothesis, approved D IDs, precise baseline/candidate behavior and failure criterion.
- Implement one meaningful improvement, not number of features/files/assets/tests. Maintain current regressions, actual engine runs and public build SHA. Store before/after clips or sequential rendered frames plus event traces when actual video capture unavailable (mark NOT_RUN for actual video), no still screenshot as evidence of impact. Verify actual controls end-to-end, no fabricated results.
- Record separate status: FUNCTIONAL_PASS, FEEL_CANDIDATE (evidence available), HUMAN_ACCEPTED (explicit user feedback only), HUMAN_REJECTED, NOT_RUN. Do not declare a quality gate passed because CI passes or mark subjective enjoyment objectively. If user says not fun, keep iteration on that loop; identify next improvement, do not keep adding unrelated systems. Only improve the explicitly approved active step under DEV-POLICY-01; while awaiting selection or human acceptance do not advance or implement unrelated features. Historical P1/P2/P3 are quality hypotheses, not a combat-first schedule.
- User-facing reports: what changed in actual player's decisions/feel, baseline/candidate, specific evidence and playable link, what remains rough and exactly what to evaluate (one or two brief tasks). CI count secondary.

The current combat experiment is CR-01 only. Prior real-time action comparison is historical, not an implementation requirement. Preserve actual engine/browser regression, mobile accessibility and human acceptance gate.
