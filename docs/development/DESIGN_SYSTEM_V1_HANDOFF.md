# VOID CARAVAN — Design System v1.0 개발 인계

## 2026-12-03 현행 캐릭터 픽셀 기준
[CHAR-PIXEL-02](../design-system/NATIVE_PIXEL_CHARACTER_STANDARD.md) · [출처](../design-system/PIXEL_RESEARCH_SOURCES.md) · [QA](../design-system/CHARACTER_PIXEL_QA_TEMPLATE.md) 필수 열람. pixel-map-first, code-reproduced; Gate A–E 정지 승인→F 표정→G 키포즈→H 애니메이션→I 파츠→J 런타임. 아래 과거 code-first/파츠 우선 기록은 역사. V04 SD 승인 유지, V06 시각 불합격 보존. 다음 남주 한 명/한 방향/한 포즈 Gate A. 기존 DS/DEV 게이트 유지.


## 캐릭터 작업 필수 확인 (2026-12-03)
[CHAR-DESIGN-GATE-01](../design-system/CHARACTER_DESIGN_GUIDELINES.md)에서 최신 연구 편입 상태, 승인 원본, 사용자 피드백 및 세션 확인표를 먼저 확인한다. V06 시각 불합격; V04 SD 승인 유지. 연구 규범 편입 완료(RESEARCH_INTEGRATED); 원본/참고 이미지 Library 재다운로드 및 SHA-256 검증 완료(SOURCE_ARCHIVE_VERIFIED). 기존 DS/DEV 게이트 유지.

2026-12-02 · DESIGN_BASELINE_APPROVED (DS01~09). [통합 실행 지침](../design-system/DESIGN_SYSTEM_V1_EXECUTION.md) / [상세 승인 인덱스](../design-system/DESIGN_SYSTEM.md) / [정합성 감사](../design-system/DS_V1_CONSISTENCY_AUDIT_20261202.md).
**이 문서는 개발 실행 승인/새 단계 잠금 해제/PR merge/공개 배포 승인 아님.** [SESSION_RESUME](SESSION_RESUME.md), [DEV 결정 이력](DECISION_HISTORY.md), [DEV 계약](../DEV_EXECUTION_CONTRACT.md) 최신 지시가 실행 권한. [GDD 인계](GDD_V1_HANDOFF.md) 및 [GDD](../LIVING_GALAXY_VISION.md) 게임 규칙 우선. 현재 main 기록의 STEP01/DEV010 STEP02 제한 예외는 역사적 스냅샷과 실제 PR/배포 상태를 재확인; 이 인계로 변경 없음.
## 신규 개발 세션 시작 순서
1. 저장소 main/현재 작업 브랜치/PR, 최신 DEV 승인 및 실제 실행 상태·CI·배포 SHA, 기존 변경 중복 확인. 사용자 수용 대기면 unrelated 코드 변경 금지.
2. GDD/CR01 및 해당 D/IR, 승인 STEP의 목표(의도한 감정, 선택, 결과)를 확인. 실행 지침과 해당 DS 상세 읽기.
3. [원본 기준 DS01](../design-system/DS-01-source-extraction.md), [시각 인덱스](../design-system/VISUAL_ARCHIVE_INDEX.md), [개발 시각 기록](VISUAL_REFERENCES.md), [GDD 시각 인덱스](../planning/DECISION_VISUAL_INDEX.md)에서 정확한 승인 원본/시안/역사/미확보 구분. B-3/DEV-003 Library 파일 ID 및 해시는 DS01 문서. 원본이 없으면 임의 대체하지 않음.
4. [에셋 실행 표준](ART_ASSET_PIPELINE.md), [코드 도트](../design-system/PIXEL_BY_CODE.md), [시각 보존](../design-system/VISUAL_ARCHIVE_POLICY.md), [토큰 후보](../design-system/ds02-tokens.candidate.json), [컴포넌트 후보](../design-system/ds09-component-contract.candidate.json), [재미 품질 게이트](../FUN_FIRST_QUALITY_GATE.md). 후보/실제 규격/권리/미결 구분.
5. 작업 범위 내 실제 필요한 UI/아트만 설계하고 선택지·원본·근거 보존, 구체안 승인 후 변경. 필요 시 격리 fixture에서 검증; 실제 game state/세이브/보상과 분리. 기존 코드와 타이틀/오프닝/배포 정책 유지.
## STEP별 DS 적용 지도 (의존성 참고, 일정/기능 승인 아님)
| STEP | 우선 DS | 시각·행동 검증 |
|---|---|---|
| 01 타이틀/첫 실행 | 01/02/03/07/08/09 | B-3/로고/메뉴 상태·HiDPI·모바일 구도·입력·저장 보호 |
| 02 오프닝 | 01/02/03/07/08/09 | 기존 6컷 무자막/런타임 텍스트·스킵/페이드·한영/음량 설정, 최신 DEV 타이밍/승인 유지 |
| 03 캐릭터 | 03/05/08/09 | 역할·외형·선택 결과·실제 크기, 최종 종/직업/설정 미결 별도 |
| 04 함선 | 03/06/08/09 | 초기 3종 선택/역할·모듈 실루엣, 구체 함선 별도 |
| 05 항해 | 03/06/07/08/09 | 넓은 시야·직접 조작·환경 단서, 선택적 알려진 목표 안내 |
| 06 발견/착륙 | 03/06/07/08 | 실제 조우/착륙 조건, 위험/발견 단서, 강제 진행 방지 |
| 07 탐험/채집 | 03/05/06/07/08 | 환경 동선·자원/생물 판독·행동 결과/귀환 |
| 08 동료 | 03/05/07/08 | 관계/역할/자율 행동의 실제 상태, 영입 가능성·위험 구분 |
| 09 턴제 전투 | 02/03/04/05/06/07/08/09 | 지상/함선 카드·소유/행동 자원/전력·예고·실제 결과·명중감, CR01, 해당 DEV 게이트 |
| 10 귀환/성장/운영 | 03/04/05/06/07/08/09 | 실제 재고/시간/조건/성장/동료 위임, 직접/위임 결과 일치 |
| 11 통합 루프 | 01~09 | 전체 선택/결과·반복 플레이·시각 정합성, 새 단계 자동 승인 금지 |
## 변경 제출 체크리스트
- [ ] 승인 STEP/DEV ID, GDD/CR01/D/IR, 관련 DS, 정확한 수정 범위. 의도 감정/선택/실제 결과.
- [ ] B-3 기반 시각 기준, 예시와 원본/승인 분리. 텍스트/폰트/실제 정보, 후보 토큰 및 컴포넌트 변경 근거/버전.
- [ ] 소스/원본/파생/제작 방식/해시/크기/권리/시안 전체 저장, 문서/인덱스 상호 링크, 미확보 및 이유. 게임에 미승인 아트 포함 금지.
- [ ] 동일 상태 fixture·입력/결과·반응형/ko/en/확대/감소 모션·무음·저장/복귀/중복 방지. 시각/성능 실제 기기 테스트 및 결과·실패 원인 기록. 미실행 NOT_RUN.
- [ ] 실제 파일 변경과 PR head·CI/배포 SHA, 사용자 평가 링크 및 검증할 행동. FUNCTIONAL_PASS/FEEL_CANDIDATE/HUMAN_ACCEPTED 구별. 공개/다음 단계 권한 재확인.
## 맥락 없는 새 세션에 전달할 프롬프트
VOID CARAVAN 개발을 이어서 진행해. syjkim0125/harvest-deck main의 docs/development/SESSION_RESUME.md, GDD_V1_HANDOFF.md, DESIGN_SYSTEM_V1_HANDOFF.md, docs/design-system/DESIGN_SYSTEM_V1_EXECUTION.md, 관련 DS/제작·보존 표준을 읽고 최신 승인과 PR/CI/배포를 확인해. GDD v1.0 및 DS v1.0 승인 방향을 유지하되 현재 승인 단계의 요청 범위만 진행해. 최종 아트/토큰/폰트/카드/수치/코드 미결은 시안과 근거로 승인 받고, VISUAL-ARCHIVE-01로 보여준 모든 시각 자료를 보존해. “픽셀로 디자인”은 PIXEL-ART-01 코드 기반. 기존 타이틀/로고/게임 상태 보존, CR01 턴제 유지, 실제 기능/감각/사용자 수용 검증을 구분하고 다음 단계 자동 진입 금지.


## STEP03 사전 상세 디자인
[CHAR-01](../design-system/starter/CHAR-01.md) 사용자 B 모듈형 외형 방향 승인, 남녀 원화 검토 대기. 원본 Library와 해시/생성 ID, 후속 모델시트 및 파츠 검증 경계 기록. STEP03 구현 착수/원화 채택/펫·함선 상세·배포 승인 아님.


[CHAR-01 네이티브 남주 픽셀 연구](../design-system/starter/char01-native-male/README.md): 승인 원화/픽셀풍 참고 보드 Library 보존; 코드 기반 32/48px 비교, 4방향/6포즈/6레이어, PNG/JSON/소스/검증 전체 ZIP GitHub 보존. 실제 런타임·여주·교체 파츠·해상도 미승인; STEP03 잠금 유지.


## CHAR-PIPELINE-01 — 캐릭터 기본 제작 순서 (2026-12-02 승인)
[필수 캐릭터 제작 Flow](../design-system/CHARACTER_PRODUCTION_FLOW.md): 원화/정체성 → SD/게임용 단순화 시안 및 방향 승인 → 코드 기반 네이티브 정지 포즈(주인공 64/96px 비교 후보) 및 외형 확인 → 모델시트/파츠 → 필요한 애니메이션 → 기술/시각 QA 및 VISUAL-ARCHIVE-01 보존. 이미 승인된 동일 SD 재사용 가능. SD는 역할별 조절, 실제 픽셀은 직접 좌표/색 코드 또는 생성형 AI·자동 축소(DEV-027), 어느 쪽이든 같은 게이트와 사용자 승인. CHAR-01 32/48px v1 기술 PASS이나 생김새 차이 사용자 지적, 시각 승인 보류/연구 보존. 다음 SD→64/96 정지 포즈 비교부터. 새 시안/런타임/DEV 승인 아님.


[CHAR01-V04 SD 시안](../design-system/starter/CHAR-01-SD-v1.md) 제작·원본 보존 완료, 외형 검토 대기. 64/96px 및 실제 STEP03 구현 미승인.


CHAR01-V04 SD 사용자 승인, [CHAR01-V05 64/96px 네이티브 남녀 정지 포즈](../design-system/starter/char01-sd-native/README.md) 원본/코드/검증 보존, 시각 및 해상도 검토 대기. 실제 STEP03/게임 적용 미승인.

CHAR01-V06 [Work 지침 참조 재설계](../design-system/starter/char01-v06/README.md): 64/96 남녀 정지 포즈, 코드/검증/원본 보존. 시각 검토 대기, 실제 모션/피벗/게임 배경·기기 검증 미실행. 기존 DEV 게이트 유지.
