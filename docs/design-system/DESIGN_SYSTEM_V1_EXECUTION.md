# VOID CARAVAN — Design System v1.0 통합 실행 지침

색·선·생활감은 [우주 배달원 전신 및 얼굴 원화](../ART_DIRECTION.md#courier-style)와 대조한다. 타이틀·로고의 구도와 인터랙션은 해당 화면의 승인 시안을 따른다.


## 2026-12-03 현행 캐릭터 픽셀 기준
[CHAR-PIXEL-02](NATIVE_PIXEL_CHARACTER_STANDARD.md) · [출처](PIXEL_RESEARCH_SOURCES.md) · [QA](CHARACTER_PIXEL_QA_TEMPLATE.md) 필수 열람. pixel-map-first, code-reproduced; Gate A–E 정지 승인→F 표정→G 키포즈→H 애니메이션→I 파츠→J 런타임. 아래 과거 code-first/파츠 우선 기록은 역사. V04 SD 승인 유지, V06 시각 불합격 보존. 다음 남주 한 명/한 방향/한 포즈 Gate A. 기존 DS/DEV 게이트 유지.


## 캐릭터 작업 필수 확인 (2026-12-03)
[CHAR-DESIGN-GATE-01](CHARACTER_DESIGN_GUIDELINES.md)에서 최신 연구 편입 상태, 승인 원본, 사용자 피드백 및 세션 확인표를 먼저 확인한다. V06 시각 불합격; V04 SD 승인 유지. 연구 규범 편입 완료(RESEARCH_INTEGRATED); 원본/참고 이미지 Library 재다운로드 및 SHA-256 검증 완료(SOURCE_ARCHIVE_VERIFIED). 기존 DS/DEV 게이트 유지.

2026-12-02 · DESIGN_BASELINE_APPROVED · DS-01~09 승인 완료 (DS01/02 방향, DS03~09 C). 사용자 DS09 C 승인. 이 문서는 새 세션용 실행 기준선이며 [상세 승인 인덱스](DESIGN_SYSTEM.md), [개발 인계](../development/DESIGN_SYSTEM_V1_HANDOFF.md), [정합성 감사](DS_V1_CONSISTENCY_AUDIT_20261202.md)를 함께 사용한다. 게임 구현/최종 에셋/수치/다음 단계/배포 승인과 다르다. 

## 0. 먼저 읽을 것 / 우선순위
1. 최신 명시적 사용자 지시, [DEV 재개 위치](../development/SESSION_RESUME.md), [DEV 결정 이력](../development/DECISION_HISTORY.md), [실행 계약](../DEV_EXECUTION_CONTRACT.md)으로 작업 승인 범위 결정. 현재 main·진행 PR·CI·배포·사용자 수용 별도 조회. 역사적 DEV 기록을 현행 게이트로 쓰지 않는다.
2. [GDD](../LIVING_GALAXY_VISION.md), [GDD 인계](../development/GDD_V1_HANDOFF.md), [통합 검토](../planning/INTEGRATION_REVIEW.md) D01–158/IR01–05/CR01. CR01은 상충 실시간 전투를 대체; 실시간 항해·탐험/비전투/지속 세계는 유지. 승인된 게임 규칙보다 UI 편의를 우선하지 않는다.
3. 이 문서와 해당 DS 승인 상세, [아트 방향](../ART_DIRECTION.md), [시각 자료 라우터](../DESIGN_REFERENCE_ROUTER.md). 원본 B-3/DEV-003 우선, 초기 일반 SF 시안·미선택·외부 참조는 역사/관찰용.
4. [ART-POLICY-01](../development/ART_ASSET_PIPELINE.md), [PIXEL-ART-01](PIXEL_BY_CODE.md), [VISUAL-ARCHIVE-01](VISUAL_ARCHIVE_POLICY.md), [시각 인덱스](VISUAL_ARCHIVE_INDEX.md), [재미 품질 게이트](../FUN_FIRST_QUALITY_GATE.md). 설계/제작/실행/검증 범위를 섞지 않는다.
5. 충돌하면 중단 후 근거 및 사용자 선택 제시; 최신 명시 승인 외에 조용히 수정/삭제/새 기능 도입 금지.

## 1. 시각 기준: The Warmth of a Distant Star
[DS01 원본 역추출](DS-01-source-extraction.md) B-3 원본(1672×941, SHA256 f7a475ace2e02b015027d218c17c0a405ff86a86860f5fa7be7355be947478a4), DEV-003 로고 콘셉트(1672×941, SHA256 ad84b98ef70d3419a1585d0a623c120b2da8d2b85e71c5747246b080275be93d). Library /VOID CARAVAN/Development/STEP 01 - Title/에 원본 파일. 실제 원본/선택 보드 확인 후 작업. 기존 승인 타이틀/로고 교체 금지.
회화적 깊이·따뜻한 석양·청보라 외계 풍경·손때 묻은 여행 도구·친근한 동료. 화면의 주인공은 세계와 인물. 서사/선택의 황금 붓터치·작은 별/나침반·아이보리 세리프·가는 황동 선. 기능 UI는 절제된 가독성, 모든 버튼 카드/캡슐/금박/네온 대시보드화 금지. 모든 문화/행성/개체에 동일 색·재질·귀여움 강제 금지. 원작 게임 IP/시각 복제 금지.

## 2. UI 토큰 및 역할
[DS02](DS-02.md) / [토큰 후보 JSON](ds02-tokens.candidate.json) 단일 출발점. 원본 팔레트 10색 및 황동 보조 샘플: Ink Night #1C1D2A, Twilight #808CC6, Dusk Lilac #C3ABCA, Pet Violet #896791, Scarf Rust #843332, Leather #603426, Map Light #F9BC94, Brush Gold #F8CB8C, Logo Ivory #FAE1BD, Sunlight #FDF5D4, Brass #956647. 파생 Surface #252330, Danger #E6A19B 후보. 아트 색과 의미 상태 구별; 금색 선택 위 어두운 글자, 본문 아이보리/보조 라일락, 색 외 아이콘/텍스트/형태. 작은 글자에 낮은 대비 원본색 금지. 제목/서사 세리프, 본문/수치 산세리프, ko/en 균형. 간격 4/8/12/16/24/32 논리 단위. 폰트 파일/크기/행간/기능색/터치 영역/실제 렌더 토큰 미확정. 후보를 변경할 때 실제 비교 근거/버전/영향 범위 기록.
[DS03](DS-03.md): idle/hover/focus/pressed/selected/disabled(reason)/danger/hold 상태 표현, 선택/포커스 분리. 숨은 hover/복합 제스처 필수 금지. 최소 핵심 HUD, 알려진 선택 목표에만 필요한 안내; 발견되지 않은 정보/상시 강제 경로 금지.
[DS04](DS-04.md): 비용, 소유자/출처, 아트/이름/핵심 효과 우선. 대상/조건/불가 이유 및 동일 데이터 상세. 선택→대상/비용/예상 결과→의도적 확정→실제 해결, 확정 전 취소, 선택 소비 없음. 지상 소유자별 카드 및 파티 공용 손패, 함선 전력/행동 자원 및 실제 모듈 출처 구별, 운용 비용/시간/권한/재고 유지. 고정 카드 희귀도나 샘플 수치 도입 금지.

## 3. 아트 제작 경로
| 대상 | 승인 방향 | 제작/검증 |
|---|---|---|
| 캐릭터·동료·생명체 | [DS05](DS-05.md), 역할별 조절형 | 원화→SD/게임용 단순화 시안 승인→네이티브 픽셀 정지 포즈 비교(픽셀 요청 시)→모델시트/파츠→필요 동작→실제 크기 검증. [CHAR-PIPELINE-01](CHARACTER_PRODUCTION_FLOW.md) 우선. 생태/직업/기관/위험·관계 구분, 귀여움≠영입 가능/안전. 새 종·턴어라운드/스프라이트 별도 승인 |
| 함선·시설 | [DS06](DS-06.md), 역할·모듈·문화 | 방향/조종실/추진/실제 모듈 및 손상, 외형·내부·동선 일치. 초기 3종 구체안 별도 |
| 환경·지역 | DS06, 회화적 전중후경 및 고유 생태/문화 | 지형·랜드마크·실제 이동/발견 단서, 배경/충돌 구분, 재방문 정합성. 전 행성 랜덤/동일 재색 금지 |
| 자원·아이템·장비 | DS06, 기능/재질/실제 상태 | 실루엣→원본→월드/인벤토리/카드 일관 파생. 실제 수량/소유/손상, 희귀도/레시피 신규 승인 아님 |
| 히어로·배경·로고 | DS01/02 + ART-POLICY-01 | 원본 유지, 가로 4K급 후보/모바일 별도 구도, 무손실 WebP/PNG, HiDPI·선택 로딩·메모리/화질 실측. 업스케일과 네이티브 구분 |
| 코드 기반 도트 | [PIXEL-ART-01](PIXEL_BY_CODE.md) | “픽셀로/도트로 디자인” 요청 시 네이티브 정수 좌표/색상 코드 또는 생성형 AI·자동 축소(DEV-027, 생성 원본·도구·설정 기록), 해상도별 분기, RGBA PNG/JSON/소스/미리보기 및 해시. [펫 재현 예제](pixel-by-code/), 32/64/128 테스트 후보, nearest 정수 확대; 회화 원화 대체/전 게임 픽셀 전환 금지 |
클래스별 실제 해상도·필터·파생본·라이선스·생성 ID/도구·해시·피벗·아틀라스·프레임/이벤트/용도를 ART-POLICY-01에 기록. 기존 아트와 원본 보존. 에셋 생성과 게임 적용을 구별.

## 4. 표현과 기기 적응
[DS07](DS-07.md): 탐험 잔잔함, UI 즉시 피드백, 의미 있는 발견 강조, 턴제 준비/가속/접촉/피격/회복; 명중/회피/방어/손상/복구의 실제 결과와 시청각 동기화. 국소 히트스톱 강약 후보(0/0–25/25–50/50–90ms), UI 80–150ms 등은 실측 전 후보. 전역 time_scale/게임 시간 변경 금지. D134/D157 실제 행동/턴 시간은 권위 상태에서 한 번. 음악/환경음/효과음/음성 분리, 정적과 레이어, 감소/무음에서도 정보 유지; 음원/타이밍/작곡/기본값 미확정.
[DS08](DS-08.md): 세로 모바일 한 손 우선, PC/가로는 재배치 및 상세 확장; 카메라와 HUD 분리, 안전영역·회전·키보드/터치·포커스/취소. 코어 정보 손실·자동 확정 금지. 44–48 논리 터치 단위, 100/125/150/200% 텍스트, 4.5:1 일반 텍스트/3:1 큰 텍스트 및 필수 비텍스트 대비 참고 후보, 실기기 검증 필수, 게임 AA 인증 아님. 색 외 표시·감소 모션/섬광/진동·자막·독립 음량. 접근성은 난이도 보조(D118)와 구별, 접근성 사용 자체로 보상/시간/콘텐츠 손실 금지. ko/en 런타임 번역 키, 실제 동일 값과 조건, 길이/줄바꿈/누락 글리프/가상 지역화 검증. 언어/BGM 토글은 설정, 오프닝 기존 최신 승인 우선, 화면 내 임의 재도입 금지. 추가 언어/폰트/스크린리더/게임패드 전면 지원은 미결.

## 5. Godot 구현 계약 (DS09 C)
[DS09](DS-09.md) / [계약 후보 JSON](ds09-component-contract.candidate.json). 프로젝트 스냅샷은 Godot 4.6 대상/GL Compatibility/480×854, canvas_items expand. 실제 실행 버전/최신 브랜치 재확인. Theme/type variations·조합 가능한 Control/Container. 공통화는 필요한 최소 범위부터; 후보 경로 game/ui/theme/, components/, screens/, localization/, game/tests/ui/ 는 실제 승인 후 기존 구조에 맞춤. 기존 파일 이동/대규모 리팩터링 강제 금지.
UI는 표시 모델(read-only), 사용자 intent signal; 기존 권위 로직이 조건/비용/피해/보상/시간/저장 확정 1회, 갱신 상태 전달. UI/Theme/모션 자체에서 상태 변경 금지. 기본 후보 MenuChoice/ActionButton/IconAction/HoldAction/ContextPanel/ConfirmDialog/StateIndicator/ResourceGauge/ExpeditionCard/CardHand/IntentMarker/TargetIndicator/SettingsRow/SubtitleView. 전체 14개 선행 구현/최종 API 승인 아님. 테스트 Component Gallery는 격리 fixture, live save/보상/공개 자동 진입 금지. 실제 개발 승인 후 headless 기능 + graphical capture + 기기/사용자 수용 분리.
 
## 6. 제작 완료 절차
- 승인 ID·현재 STEP·요청 목표(감정/선택/결과) 확인 → 관련 DS/원본/참조 상태 확인 → 시안과 후보 비교 및 실제 원본 저장 → 구체 변경 승인 → 필요한 최소 범위 구현 → 같은 seed/상태/언어/뷰포트 등으로 비교/회귀 → 보고 및 사용자 수용. 승인 대기에는 unrelated implementation 금지.
- 검증: 360×640,390×844 DPR3,480×854,844×390,1280×720 DPR2,1920×1080 DPR1/2 후보, ko/en/긴 번역/텍스트 확대/무음/감소 모션·터치·키보드/회전. 실제 렌더·대비·로딩·메모리·프레임/오입력·세이브/동일 결과. 캡처는 SHA/engine/renderer/viewport+canvas/DPR/locale/text scale/input/settings/fixture/seed, 원본/파생 해시 포함. 게임 코드 변경 시 실제 CI/head/공개 SHA 검증. NOT_RUN/ FUNCTIONAL_PASS/ FEEL_CANDIDATE/ HUMAN_ACCEPTED/ HUMAN_REJECTED 구분. 문서 완료≠런타임 통과.
- VISUAL-ARCHIVE-01: 보여준 모든 A/B/C(미선택 포함), 직접 그린 도식·UI·코드·PNG/SVG·스프라이트·캡처 보존. 공개 가능 자체 파일 repo, 큰 원본 Library+경로/ID/해시. 외부 이미지 정확한 원본/출처/권리·실제 바이트 확인; 허용 범위 Library, 공개 권리 미확인 재호스팅 금지. 미확보는 명시하고 유사 이미지로 대체하지 않음. [인덱스](VISUAL_ARCHIVE_INDEX.md), [이전 회수 감사](VISUAL_RECOVERY_AUDIT_20261202.md), [회수 매니페스트](visual-recovery-20261202.json), [전체 GDD 시각 인덱스](../planning/DECISION_VISUAL_INDEX.md), [레퍼런스 매니페스트](../planning/reference-images/manifest.json), [개발 시각 기록](../development/VISUAL_REFERENCES.md). 기존 미확보는 그대로 유지.
- 연구: [BOB 24개](../planning/BOBTHIEF_GAMEDEV_RESEARCH.md), [연구 범위 감사](../planning/AUDIT_GDD_V1_DS_BOBTHIEF_20261201.md), [재미 연구](../planning/FUN_FIRST_DESIGN_STUDY.md), [스프라이트 제작 검토](../planning/SPRITE_SHEET_PIPELINE_REVIEW_20261129.md). 참고 가설만, 신규 기능/엔진/시각 복제/실행 순서 아님.

## 7. 다음 단계
9/9 디자인 방향 승인 완료. [개발 인계](../development/DESIGN_SYSTEM_V1_HANDOFF.md) 및 최신 DEV 게이트에서 해당 승인 단계만 진행. 문서상 승인과 실제 제품 승인 분리. 새로운 DS나 D번호 자동 신설 없음. 디자인 시스템 변경은 사용자 승인, 관련 DS/토큰/원본/인덱스/회귀 증거 기록 후 버전 갱신.


## CHAR-PIPELINE-01 — 캐릭터 기본 제작 순서 (2026-12-02 승인)
[필수 캐릭터 제작 Flow](CHARACTER_PRODUCTION_FLOW.md): 원화/정체성 → SD/게임용 단순화 시안 및 방향 승인 → 코드 기반 네이티브 정지 포즈(주인공 64/96px 비교 후보) 및 외형 확인 → 모델시트/파츠 → 필요한 애니메이션 → 기술/시각 QA 및 VISUAL-ARCHIVE-01 보존. 이미 승인된 동일 SD 재사용 가능. SD는 역할별 조절, 실제 픽셀은 직접 좌표/색 코드 또는 생성형 AI·자동 축소(DEV-027), 어느 쪽이든 같은 게이트와 사용자 승인. CHAR-01 32/48px v1 기술 PASS이나 생김새 차이 사용자 지적, 시각 승인 보류/연구 보존. 다음 SD→64/96 정지 포즈 비교부터. 새 시안/런타임/DEV 승인 아님.
