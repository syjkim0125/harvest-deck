# PIXEL-ART-01 — Pixel-by-Code 제작 지침

## 2026-12-03 현행 우선 기준
[CHAR-PIXEL-02](NATIVE_PIXEL_CHARACTER_STANDARD.md) · [출처](PIXEL_RESEARCH_SOURCES.md) · [QA](CHARACTER_PIXEL_QA_TEMPLATE.md). RESEARCH_INTEGRATED. pixel-map-first, code-reproduced: 승인 native pixel map이 진실원본, 코드/JSON 정확 재현. Gate A–E 정지 승인→F 표정→G 키포즈→H 애니메이션→I 파츠→J 런타임. 아래 과거 code-first/파츠 우선 순서는 역사이며 현행 규범 우선. V04 SD 유지, V06 시각 불합격 보존. 다음 남주 한 명/한 방향/한 포즈 Gate A. DEV 게이트 유지.


## 2026-12-03 캐릭터 디자인 필수 확인
[CHAR-DESIGN-GATE-01](CHARACTER_DESIGN_GUIDELINES.md)을 먼저 열고 연구 편입 상태·최신 피드백·세션 확인표를 기록한다. V04 SD 승인 유지, V06 사용자 “모든게 뭉개저서 기괴해”로 HUMAN_REJECTED (시각); 기술 PASS 별도. 이전 검토 대기는 당시 기록. V03/V05/V06 최종 에셋 사용/미승인 파츠·모션 확장 금지, 기존 시안 보존. 얼굴·고글 지침은 기존 등록, 심층 리서치 규범 편입 완료(RESEARCH_INTEGRATED); 원본/참고 이미지 Library 재다운로드 및 SHA-256 검증 완료(SOURCE_ARCHIVE_VERIFIED). 기존 승인 및 DEV 게이트 유지.

사용자 승인: 2026-12-01~02. “픽셀로 ~~디자인해줘”를 코드 기반 픽셀 제작 요청으로 해석한다. 다른 세션에서도 이 문서를 먼저 읽고 작업한다. 제작 방법 승인이지 게임 전체 픽셀 스타일, 실제 에셋 채택, 개발 단계 해제 승인이 아니다.
## 1. 요청 처리
- "픽셀로", "도트로", "코드로 도트" 요청: 이미지 생성 AI 없이 정수 픽셀 격자와 수동 정의 좌표/색으로 제작한다. 기존 그림은 시각 참조로만 사용하며 자동 픽셀 변환·단순 다운샘플·업스케일을 새 원본이라고 부르지 않는다.
- 대상/용도/기준 이미지/표시 크기 확인. 캐릭터는 [CHAR-PIPELINE-01](CHARACTER_PRODUCTION_FLOW.md)의 승인 SD/정체성 게이트를 먼저 확인하고, 그 외 대상은 명확하면 바로 제작. 요청 해상도 우선, 미지정이면 32/64/128 비교 또는 용도에 적합한 해상도 선택. 16 아이콘, 32 소형 펫, 64 캐릭터, 128 고밀도, 256 실험 후보이며 고정 런타임 규격 아님.
- DS-01 B-3/DEV-003 시각 기준, DS-02 색 역할, DS-05 역할·생태·위험 실루엣, DS-06 C 승인 대상별 원칙, ART-POLICY-01 유지. 회화적 타이틀/배경/카드 원화 대체 금지. 화면별 스타일 혼용은 실제 비교 후 승인.
## 2. 제작 실행
1. 원본과 권리, 역할, 특징을 기록하고 실루엣부터 설계한다.
2. 제한 팔레트, 명암 덩어리, 광원과 외곽선 지정. 정수 픽셀 맵 직접 조형. 캐릭터의 폴리곤/선/점은 보조 초안에만 사용하고 최종 픽셀 배치를 의도적으로 수정·승인. 승인 맵을 코드/JSON으로 정확 재현. 해상도별 디테일과 외곽선 분기; 난수 사용 시 seed 기록. 각 프레임 동일 캐릭터의 형태/팔레트/기준점 유지.
3. PNG RGBA 투명 배경, 무손실, 픽셀 경계 선명. 확대 미리보기만 nearest 정수 배율; 원본과 구별. 실제 게임용 필터/스케일은 ART-POLICY-01 및 기기 검증.
4. 눈·귀·꼬리·장비의 별도 레이어/파츠는 필요 시 설계. 예제는 단일 정지 포즈로 파츠 분리/애니메이션을 구현하지 않았다. 새로운 포즈/스프라이트 시트는 동일 셀 크기·피벗·투명 여백·프레임 순서/타이밍 기록, DS-07/09 및 현재 승인 범위에서 검증.
5. 소스 코드, 팔레트/픽셀 JSON, PNG, 비교 보드, 출처/해시, 재현 방법을 함께 보관. 실제 새 에셋은 ART-POLICY-01 매니페스트 작성. 연구 예제는 docs 아래만 보관하여 runtime 패키지에 포함하지 않는다.
## 3. 실행 가능한 예제: B-3 펫
[예제 폴더](pixel-by-code/) · [비교 보드](pixel-by-code/comparison.png)
![B-3 펫 32/64/128 비교](pixel-by-code/comparison.png)
- B-3 승인 원본(1672×941, SHA256 f7a475ace2e02b015027d218c17c0a405ff86a86860f5fa7be7355be947478a4, Library /VOID CARAVAN/Development/STEP 01 - Title/B-3.png). 보라 털, 크림색 주둥이, 귀, 더듬이, 목도리, 배낭, 깃털형 꼬리 참고. 원본 전체가 아닌 자체 비교 보드 안의 참조 크롭 보존.
- 사용자가 올린 16×16 동물 도트 제작 예시: "그림도 코드로, 한 픽셀씩", 이미지 파일 없이 16×16 동물 영웅. 타 작품 캐릭터/소스/음원 사용 승인 아님. 외부 캡처는 권리 확인 전 공개 저장소 파일로 연결하지 않는다. 방법 자체는 본 예제만으로 재현 가능.
- Python 3 + Pillow. 코드가 128-unit 좌표계를 각 32/64/128 네이티브 격자로 정수 매핑하고 해상도별 디테일을 별도로 그린다. 이미지 생성/원본 래스터 변환 없음.
```sh
python -m pip install Pillow
python docs/design-system/pixel-by-code/draw_pet.py --out /tmp/void-pet
```
코드는 PNG 및 384px 미리보기를 출력한다. JSON은 기존 실험에서 별도로 내보낸 픽셀 데이터 스냅샷이며 draw_pet.py가 JSON을 생성한다고 주장하지 않는다. Python/Pillow 버전 차이로 PNG 압축 바이트는 달라질 수 있으므로 디코딩 RGBA 비교 우선.
- [32 PNG](pixel-by-code/pet_32.png) · [32 JSON](pixel-by-code/pet_32.json)
- [64 PNG](pixel-by-code/pet_64.png) · [64 JSON](pixel-by-code/pet_64.json)
- [128 PNG](pixel-by-code/pet_128.png) · [128 JSON](pixel-by-code/pet_128.json)
- [제작 코드](pixel-by-code/draw_pet.py).
## 4. 검증 및 승인
이전 로컬 실행: 세 PNG 재생성 바이트 일치, JSON 픽셀 일치. 실제 Godot/모바일/애니메이션 미검증. 코드 기반 방법은 추가 선택지이며 128px 추천도 실험 가설.
작업마다 네이티브 크기·RGBA 투명도·팔레트·윤곽·원본 특징·해상도별 차이를 확인. 실제 표시 크기 및 배경에서 시인성, 프레임 일관성, 메모리/필터 검증. 승인 전 원본 교체/게임 적용 금지. 최종 아트·기능·배포는 기존 DEV 게이트.
## 5. 새 세션 체크리스트
DESIGN_SYSTEM.md → 캐릭터는 CHARACTER_PRODUCTION_FLOW.md → 이 문서 → 해당 DS 및 ART_ASSET_PIPELINE.md → 예제 코드 확인 → 요청한 대상 제작 → 원본/미리보기/코드/검증 제공 → 별도 승인 후 실제 게임 적용. 이전 대화 접근 필요 없음.


## Design System v1.0 — 승인 방향 확정 (2026-12-02)
[통합 실행 지침](DESIGN_SYSTEM_V1_EXECUTION.md) · [개발 인계](../development/DESIGN_SYSTEM_V1_HANDOFF.md) · [정합성 감사](DS_V1_CONSISTENCY_AUDIT_20261202.md) · [시각 자료 인덱스](VISUAL_ARCHIVE_INDEX.md). DS01/02 방향 및 DS03~09 C 승인(9/9); 현재 명시적 DEV 게이트 우선. 최종 폰트/토큰/아트/실제 코드·엔진·다음 단계·배포 승인 아님. 과거 날짜의 상태 기록은 역사. 제작 시 ART-POLICY-01, PIXEL-ART-01, VISUAL-ARCHIVE-01 준수. 실제 확인/검증/사용자 수용 구분.


## CHAR-PIPELINE-01 — 캐릭터 기본 제작 순서 (2026-12-02 승인)
[필수 캐릭터 제작 Flow](CHARACTER_PRODUCTION_FLOW.md): 원화/정체성 → SD/게임용 단순화 시안 및 방향 승인 → 코드 기반 네이티브 정지 포즈(주인공 64/96px 비교 후보) 및 외형 확인 → 모델시트/파츠 → 필요한 애니메이션 → 기술/시각 QA 및 VISUAL-ARCHIVE-01 보존. 이미 승인된 동일 SD 재사용 가능. SD는 역할별 조절, 생성 AI는 참고 원화/SD에만; 실제 픽셀은 PIXEL-ART-01 직접 좌표/색 코드. CHAR-01 32/48px v1 기술 PASS이나 생김새 차이 사용자 지적, 시각 승인 보류/연구 보존. 다음 SD→64/96 정지 포즈 비교부터. 새 시안/런타임/DEV 승인 아님.
