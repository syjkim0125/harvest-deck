# CHAR-PIXEL-02 — 네이티브 픽셀 캐릭터 제작 규범 v1.0

## 실행 검증 추가
[CHAR-VISUAL-QA-01](CHARACTER_VISUAL_REVIEW_PROTOCOL.md): 이론을 실제 조형 증거와 연결하는 필수 절차. 기존 30개 연구 규범과 Gate A–J 변경 없음. V07 실패 이후에도 기술 PASS를 시각 승인으로 간주하지 않음.

2026-12-03 · RESEARCH_INTEGRATED · 사용자 제공 MD/PDF 15쪽 교차 열람 기반.
[출처/페이지 매핑](PIXEL_RESEARCH_SOURCES.md) · [작업별 QA](CHARACTER_PIXEL_QA_TEMPLATE.md) · [필수 진입점](CHARACTER_DESIGN_GUIDELINES.md).
기존 GDD/CR01/DS05/07/DEV 및 VISUAL-ARCHIVE-01 유지. 실제 에셋/해상도/게임 구현 승인 아님. 이전 code-first/파츠 우선 순서는 이 규범으로 대체한다.

## 제작 철학
**pixel-map-first, code-reproduced.** 원화 → SD identity sheet 승인 → native silhouette → flat masses → face topology → hair → cluster sculpt/shading → 정지 캐릭터 승인 → 승인 픽셀 맵 코드/JSON 재현 → 표정 → 키포즈 → 애니메이션 → modular parts → 실제 화면 검증.
의도적으로 조형한 정수 격자 pixel map이 진실원본. 직접 코드/배열로 픽셀 맵을 작성하거나 Aseprite 등에서 먼저 편집 후 데이터화 가능. 코드는 보존/재현/검증. 생성형 AI 래스터·3D 모델 렌더·자동 축소/추적도 제작 방법으로 허용(DEV-027, 2026-12-09)하되, 결과는 같은 Gate A–J 시각 검토와 사용자 승인을 통과해야 하고 방법·도구·설정을 기록한다. primitive만으로 완료 금지. 도형은 보조 초안, 수작업 픽셀 조형 필수. 승인된 PNG/JSON/코드 불일치 시 승인 원본 판정 전 덮어쓰기 금지.
근거 A 연구/공식 문서, B 제작자 경험칙, C 프로젝트 가설/채택 정책. A/B에서 도출한 프로젝트 적용은 C임을 구분. 아래 R 번호는 출처 문서 참조.

## MUST (보고서 pp.11–12, 15개)
| ID | 규칙 | 근거/페이지 | 확인 |
|---|---|---|---|
| M01 | 자동 축소·생성형 AI 결과도 허용(DEV-027)하되 실제 표시 크기에서 특징이 뭉개지면 재설계/재생성/수작업 보정; 검토 없이 완료 금지 | A R01 pp.1–2,8,11 | 원화/SD/독립 픽셀 맵 |
| M02 | silhouette→flat masses→face topology→hair→shading 순 승인, 실패 시 중단 | C pp.10–12 | Gate A–E |
| M03 | 점보다 cluster 형태/경계 관계 우선 | B R02 pp.2–3,12 | 경계 검사 |
| M04 | 눈/눈썹/입의 상대 관계 우선, 모든 해부 특징 강제 금지 | A R05/06; C pp.4–5,12 | neutral/1px A/B/고글 off/on |
| M05 | 다른 native 해상도는 필요시 독립 설계, 수학적 확대/축소 아님 | A R01; C pp.5,8,12 | 1×/동일 표시 높이 |
| M06 | 정지 승인 전 full walk/run/attack 및 대량 파츠 금지 | C pp.10–12 | 사용자 수용 |
| M07 | 의미 있는 key pose 승인 후 in-between | B R07/09 pp.6,12 | 키포즈/timing |
| M08 | 사람 walk contact/down/passing/up 체중 변화 검증, frame count는 스타일/fps에 따라 | B R08 pp.6,12 | 4상태/지지발 |
| M09 | 지지발/root/pivot 추적, 발 미끄러짐 검사 | B R08; C pp.7,12 | ground/root overlay |
| M10 | 실제 게임 크기, native 1×, 여러 배경, 모바일/PC 검증 | C pp.8–9,12 | 실제 기기/카메라 |
| M11 | nearest/정수 스케일 우선 검토, fractional scaling 불균일 확인 | A R10/11, B R12 pp.8–9,12 | 필터/픽셀 폭 |
| M12 | AI 픽셀풍을 네이티브 원본으로 간주 금지 | C pp.9,12 | 제작 이력 |
| M13 | 승인 수작업 pixel map 진실원본, 코드/JSON 결정론적 재현 | A R01/B R02; C pp.9,12,14 | RGBA 일치, 동일 환경 byte hash |
| M14 | PNG/JSON/코드 불일치 시 승인 원본 판정 전 자동 덮어쓰기 금지 | C p.12 | mismatch/승인 이력 |
| M15 | 승인/거절 모든 시안/원본/코드/hash/출처 보존 | C pp.12–13 | VISUAL-ARCHIVE-01 |

## SHOULD (10개) / MAY (5개)
| ID | 규칙 | 근거/페이지 | 확인 |
|---|---|---|---|
| S01 | orphan pixel은 눈동자/specular/AA buffer 등 기능 있을 때 | B R02 pp.2–3,12 | 1px heatmap+판정 |
| S02 | 피부/얼굴/깨끗한 천 solid cluster 우선 | B R02 p.3,12 | dither 비교 |
| S03 | hair strand보다 silhouette mass/큰 shadow/highlight | B R02/03 pp.5,12 | 검정 실루엣 |
| S04 | jaggy/banding 확대 QA | B R02 p.3,12 | 경계/stair rhythm |
| S05 | grayscale로 머리/피부/옷/장비 분리 | C pp.3,12 | 회색조 |
| S06 | neutral 기준 최소 픽셀 변화로 감정 | A R05/06; C pp.5–6,12 | 무자막 판독 |
| S07 | idle 전체 1px bounce보다 내부 cluster/subpixel 우선 | B R03 p.7,12 | 호흡/실루엣 |
| S08 | 임의 sprite rotation보다 방향별 직접 조형 | B R12 p.12 | 동일 인물 |
| S09 | 장비 프레임별 pivot/occlusion | C p.12 | 합성/가림 |
| S10 | 머리 높이/얼굴 랜드마크/어깨·골반 on-model overlay | C p.12 | onion skin |
| O01 | 제한 팔레트 선택, 고정 색 수 강제 금지 | B R02 pp.3,12 | value 관계 |
| O02 | hue shifting 광원/환경에 맞게 | B R04 pp.3,12 | ramp 비교 |
| O03 | selective outline/dither/AA 기능상 필요시 | B R02 pp.3–4,12 | 실제 배경 |
| O04 | UI/초상/월드 해상도 언어 다를 수 있으나 각 영역 일관 | B R12 pp.8,12 | 픽셀 크기 |
| O05 | 편집 도구 후 승인 맵 JSON/코드 역변환 | 공식 R13; C pp.9,12,14 | RGBA 재현 |
SHOULD 생략 이유/대안 기록. MAY 선택 검증. M10/11 런타임 검증은 별도 DEV 승인 범위에서만, 미실행 NOT_RUN.

## 조형 (pp.2–6)
- 큰 클러스터가 먼저 읽히고 세부는 기능 있을 때. jaggies: 계단 길이 흐름의 의도하지 않은 깨짐(1-1-2-2-3 vs 1-1-4-1). banding: 평행 경계가 격자 강조, 턱/헤어 경계 stagger. pillow shading 대신 광원/3D 면. 얼굴/헤어 일괄 AA 금지, AA banding 확인. 디더링은 돌/먼지/직물/특수 광원 등 의도적 질감. 검정/색 있는 어두운 외곽선/선택적 외곽선 없음 실제 배경 비교. grayscale 피부·크림 천·가죽·녹슨 스카프·황동 고글 값 분리.
- 대상별로 먼저 “어디를 향하고 어떤 상태인지 무엇으로 읽는가?”를 정한다. 사람은 시선, 드론은 센서와 본체 기울기, 생물은 귀와 무게중심처럼 승인된 형태에 맞는 단서를 고른다. 아래 얼굴 예시의 고글 off/on은 눈과 장비가 시각적으로 경쟁하는 시안에 적용한다.
- 얼굴: 머리 실루엣→눈썹/눈매/시선→입 방향/위치→코/볼/귀(도움 될 때만). hairline, 턱, eye line, mouth line, 선택 nose, 가까운/먼 눈 관계를 승인 face topology template에 저장. 고정 눈 px 금지. [얼굴·고글 지침](PIXEL_FACE_READABILITY.md)의 피부 면/고글 off/on/렌즈·빛 순서 적용.
- SD 3–4등신은 승인 V04 출발점이지 공통 규격 아님. 머리/얼굴 방향, 상체/골반 방향, 발 위치/무게중심 1× 판독. 역할/생태/위험별 DS05 유지.
- 헤어: 외곽→큰 그림자→선택 하이라이트/갈라짐. strand 수 강제 금지. 묶은 머리/헝클어진 앞머리 외곽 차이 실루엣 검증.
- 고글 두 덩어리+브리지→렌즈/황동→반사. 눈과 경쟁 금지. 스카프 큰 매듭/꼬리, 가죽 스트랩 등 식별 신호 우선; 과잉 주름/버클 생략.
- 같은 머리/포즈의 neutral, warm smile, concerned, determined, surprised, hurt 6 정지 표정(캡틴 기준). 눈/눈썹/입 최소 변경으로 무자막 판독. blink open→compressed/closed→open. 종/역할별 예외, 고정 frame count 금지.

## 모션 (pp.6–7)

반응 키포즈(M07) 또는 필드·초상 표현(O04)을 설계할 때 [《아르티스 임팩트》 사례와 장면별 검토 질문](PIXEL_RESEARCH_SOURCES.md#artis-impact)을 참고한다.
12 principles: staging, anticipation, timing/spacing, arcs 우선; squash/stretch, follow-through, ease, secondary action, exaggeration, solid drawing, appeal, pose-to-pose 목적별 적용. 고정 fps/프레임 수 금지.
- Walk: contact 착지→down 체중 수용→passing 자유발 통과→up 밀어 올림. 한 방향 4 key states 승인 후 in-between; 양발 접촉/월드 지지발, root/pivot, 셀/프레임 길이, 카메라/이동 속도 검증.
- Idle: 호흡 가슴/스카프 cluster→blink→머리/스카프 overlap→필요시 몸 중심. 실루엣 유지/내부 경계·색으로 subpixel illusion. 전신 1px bounce 기본값 금지.
- Run: flight/jump→fall→contact→lowest/recovery. 충격/회복. walk 단순 배속 기본 정책 금지.
- 턴제 공격/상호작용: 준비→의도 방향→contact/impact→follow-through→복귀. 손/도구 arc, 실제 결과와 접촉 동기화, on-model. CR01/DS07 유지, 실시간 공격 재도입 금지.
- 펫/생물: 인간 cycle 복제 금지. 실제 생물 reference, 기관/다리별 접촉 순서와 locomotion. 몸체 선행, 귀/안테나/꼬리/털 다른 지연/진폭. 동일 위상 금지.
- 키포즈 판독, onion skin, on-model overlay, cluster tracking, pivot/contact, timing, 장비 가림, 재현/실제 화면 검증.

## 해상도·렌더링 (pp.8–9,11)
| 후보 C | 초점 | 얼굴/색 |
|---|---|---|
| 32 | 실루엣/장비 1–2개 | 핵심 눈/입, 큰 value |
| 48 | 머리/상체 방향 | 눈+최소 입, 일부 재질 |
| 64 | 얼굴/헤어 | 눈썹/눈/입, 피부/천/가죽 |
| 96 | 고글/스카프/손 | 표정 폭, 재질 ramp |
| 128 | 세부 장비/연기 | 추가 특징, cluster 유지 |
각 후보 독립 조형, native 1× sheet + gameplay equal-height sheet. 정수 확대는 경계 검사, 동일 표시 높이는 가독성 검사. 캔버스/실제 캐릭터 높이/피벗/여백 기록. 해상도/색 수/등신/프레임 수 미확정.
Godot 4.2+ integer stretch scale mode, viewport 정수 확대 및 CanvasItem TEXTURE_FILTER_NEAREST 검토. linear는 픽셀 혼합. 기존 480×854/ canvas_items 자동 변경 금지. 정상 카메라, 밝은/어두운/일몰/복잡한 배경, UI 겹침, 모바일 portrait/PC, 이동 카메라 확인. 월드/초상/UI 각각 일관된 pixel scale. 메모리/성능/DEV 승인 별도.

## Gate A–J (pp.10–11)
| Gate | 승인 기준 |
|---|---|
| A silhouette | 재시험 남주 한 명/한 방향/한 포즈 검정 단색, 머리/고글/스카프/몸통/손발 방향 판독 |
| B flat color | 명암 없이 피부/머리/상의/가죽/스카프 큰 색면, 명도 분리 |
| C face | neutral topology, 눈/눈썹/입 1px A/B, 코/볼 필요시, 고글 off/on |
| D hair | 외곽 mass 먼저, 내부 하이라이트 마지막 |
| E shading | 한 광원/큰 그림자, jaggy/banding/pillow/AA, 원화/SD 동일성·얼굴 매력·실루엣·실제 표시 크기. 정지 사용자 승인 및 승인 맵 재현 |
| F expressions | 캡틴 6 정지 표정/blink 최소 상태, 역할별 예외 |
| G movement keys | 사람 walk contact/down/passing/up 한 방향, 지지발/피벗; 종별 키포즈 |
| H full animation | 승인 키포즈 후 필요한 in-between/timing, on-model/접촉 |
| I modular parts | 기본 몸/모션 기준 승인 후 머리/옷/고글/스카프 등 파츠, 방향별 조형/호환/가림 |
| J runtime | 실제 Godot 필터/스케일/배경/카메라/기기, 별도 DEV 승인 |
실패 Gate 중단·수정·재검토, 다음 자동 진입 금지. 기술 PASS와 사용자 시각 수용 별도. A–E 승인 전 F–I 금지. 첫 재시험 남녀×5해상도×4방향 대량 제작 금지.

## V06 진단 가설 (p.10)
| 증상 | 가능 원인 | 진단 | 수정 후보 |
|---|---|---|---|
| 얼굴 녹음 | 특징 과밀/명도 충돌 | 눈·입만 남긴 비교 | topology |
| 눈 기괴 | 위치/간격/눈썹 관계 | 1px A/B | 관계 우선 |
| 머리 뭉침 | 내부 선/작은 cluster | 검정 실루엣 | 2–3 mass |
| 턱 찌그러짐 | 불규칙 stair | outline | rhythm |
| 층층이 얼굴 | banding/hugging | 색 경계 | stagger |
| 피부 지저분 | AA/dither/orphan | 1px heatmap | 불필요 픽셀 제거 |
| 옷·몸 합침 | 명도/실루엣 유사 | grayscale | value 분리 |
| 고글 벌레눈 | 렌즈가 눈과 경쟁 | off/on | accessory 실루엣 |
| 96도 이상 | 동일 실패 논리 확대 | 독립 native 96 | 새 sculpt |
| 움직임 떨림 | cluster topology 변화 | onion skin/tracking | 핵심 cluster 유지 |
정밀 계측 미실행, 원인 가설. 연결성/밴딩/명도/랜드마크 검사 후 새 버전. V06 HUMAN_REJECTED 보존, 덮어쓰기 금지. V04 SD 승인 유지, V03/V05 최종 시각 승인 없음.
[QA 양식](CHARACTER_PIXEL_QA_TEMPLATE.md)의 10 평가항목/21문항 적용. 얼굴 매력/동일 인물성/실루엣/실제 크기 가독성 실패 시 파츠/모션 금지. 색 수/orphan count 경고 지표, 자동 탈락 아님. 이번 문서 편입에서 새 시안/Godot/기기/CI/배포 NOT_RUN.
