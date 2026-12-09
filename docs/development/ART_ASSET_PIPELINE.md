# ART-POLICY-01 — 아트 에셋 제작·최적화 실행 표준 v1.0

## 2026-12-03 현행 캐릭터 픽셀 기준
[CHAR-PIXEL-02](../design-system/NATIVE_PIXEL_CHARACTER_STANDARD.md) · [출처](../design-system/PIXEL_RESEARCH_SOURCES.md) · [QA](../design-system/CHARACTER_PIXEL_QA_TEMPLATE.md) 필수 열람. pixel-map-first, code-reproduced; Gate A–E 정지 승인→F 표정→G 키포즈→H 애니메이션→I 파츠→J 런타임. 아래 과거 code-first/파츠 우선 기록은 역사. V04 SD 승인 유지, V06 시각 불합격 보존. 다음 남주 한 명/한 방향/한 포즈 Gate A. 기존 DS/DEV 게이트 유지.


## 캐릭터 작업 필수 확인 (2026-12-03)
[CHAR-DESIGN-GATE-01](../design-system/CHARACTER_DESIGN_GUIDELINES.md)에서 최신 연구 편입 상태, 승인 원본, 사용자 피드백 및 세션 확인표를 먼저 확인한다. V06 시각 불합격; V04 SD 승인 유지. 연구 규범 편입 완료(RESEARCH_INTEGRATED); 원본/참고 이미지 Library 재다운로드 및 SHA-256 검증 완료(SOURCE_ARCHIVE_VERIFIED). 기존 DS/DEV 게이트 유지.

승인: 2026-12-01 사용자 요청. 신규/변경 에셋과 해당 화면의 QA에 의무 적용. 기존 승인 아트의 스타일·구도·게임 기획을 변경할 권한이 아님. 승인 당시 STEP 01 범위였으며 현재 실행 범위는 최신 SESSION_RESUME.md/DEV 결정 이력 우선(DEV-010 STEP 02 제한 feature 예외 포함). 기존 공개 및 다음 단계 잠금 유지.

## 1. 클래스별 산출물 및 예산
| 클래스 | 제작/배포 기준 | 포맷/전송 목표 (초기 예산, 실측 후 조정) |
|---|---|---|
| Hero: 타이틀/로딩/지역 대표 아트 | 3840×2160급 가로 마스터; 1920×1080 / 2560×1440 / 3840×2160 가로 파생 후보; 1080×1920 / 1440×2560 세로 후보 | 무손실 WebP 우선, PNG 대안. 초기 화면 선택 1장 목표 1–2 MiB PC, 0.5–1 MiB 모바일. 4K 추가 다운로드는 별도 계측 |
| Support: 일반 메뉴 배경 | 실제 표시 물리 픽셀에 맞춤, 보통 ≤1920×1080 | 무손실 우선, 장식 사진류만 비교 검증 후 손실 허용 |
| UI: 로고/아이콘/텍스트/패널 | 별도 투명 원본, 벡터 또는 1x/2x/필요 시 3x, 안전 여백 | SVG(지원 확인)/PNG/무손실 WebP, 가독성 최우선 |
| In-game: 카드/초상/함선/행성 | 표시 크기와 최대 줌 기준, 아틀라스/지역 단위 관리 | 회화적 2D 무손실 우선; 합리적 품질·메모리 예산 |
| Pixel art/sprite | 원본 픽셀 격자, 정수 배율, 애니메이션 프레임 보존 | 무손실, nearest, 일반 업스케일·샤프닝 금지 |

예산은 품질을 훼손하면서 맞출 강제 용량이 아님. 초과 시 실제 전송/메모리 비용과 대안을 기록하고 필요한 경우 사용자와 합의. 4K 해상도는 출력 픽셀 수이지 네이티브 4K 디테일을 의미하지 않는다.

## 2. 제작 파이프라인 (에셋마다 반복)
1. 승인된 원본/생성 ID/Library 경로/권리/해시/원본 해상도를 확인해 보존한다. 원본 미확보 시 저해상도 손실본 확대를 고품질 원본 복원이라고 부르지 않는다.
2. 가로·세로 별도 구도, 로고/인물/핵심 오브젝트 안전 영역을 정한다. 기존 색감, 비율, 내용 유지. 원본에 로고가 합성돼 있으면 중복 로고 금지; 신규 제작물은 가능한 로고 분리.
3. 원본에서 직접 고품질 리샘플링(Lanczos 등) 및 절제된 샤프닝; 신뢰 가능한 초해상도 도구가 있으면 비교 후보로만 사용. 원본과 100%/200% 크롭 대조, 로고 철자/별/얼굴/함선/광원 형태 변형·halo·과도한 노이즈 금지. 사용 도구와 파라미터를 기록.
4. sRGB, 투명도 보존, 동일한 픽셀의 PNG와 lossless WebP 크기 비교. 무손실 판정은 디코딩한 RGBA 픽셀 일치(업스케일 후 마스터 대비) 및 WebP lossless 청크 확인. 단순 확장자만으로 판정 금지.
5. 파생본 이름: <asset-id>-<landscape|portrait|square>-<width>x<height>-<tier>-<contenthash12>.webp (또는 .png). 마스터는 Library/원본 보관소에, 런타임 파생본은 game/art 또는 웹 선택 다운로드 디렉터리에. 중복 마스터/폐기 후보가 런타임 패키지에 포함되지 않도록 명시적 제외.
6. 에셋 매니페스트에 source_id/source_sha256, derived_sha256, dimensions, bytes, format, lossless, color_space, orientation, tier, tool/settings, intended_screen, import_policy, fallback, qa_evidence를 기록. 기존 원본과 이전 배포본은 삭제하지 않는다.
   - 생성형 AI·자동 축소 에셋(DEV-027): generator(도구), model_version, prompt/negative_prompt, seed/settings, generation_id, license_terms(도구 이용약관·상업 이용 가능 여부), postprocess(축소 배율, 팔레트 수, 정리·수작업 수정), method_label(ai_generated / auto_downsampled / code_native / hand_edited)을 추가 기록. 생성 원본(축소 전 이미지, 3D 모델 .glb 등)은 VISUAL-ARCHIVE-01로 보존.
   - 생성형 AI 3D 모델: 지금 게임은 2D(Godot)이므로 렌더해서 스프라이트/배경으로 쓰는 것은 위 규칙으로 가능. 게임 안에서 3D로 직접 쓰는 것(3D 런타임 도입)은 별도 DEV 승인.

## 3. 렌더링 및 다운로드 구현 요구
- Godot 회화적 2D 핵심 아트: lossless import (compress/mode=0), VRAM/Basis 손실 압축 금지. linear 필터; 다운스케일 시 mipmap 비용/선명도 비교. 픽셀 아트 예외는 nearest 및 정수 배율. 명시적인 import 설정 또는 실제 import 결과를 CI에서 검증. WebP 디코딩 및 Godot 재압축을 포함해 최종 화질 검증.
- hiDPI 활성화, canvas_items 유지. CSS viewport × devicePixelRatio 및 실제 canvas backing-store / WebGL max texture size / 화면 비율을 확인. cover 크롭에서 필요한 물리 픽셀 수 기준으로 가장 작은 적합 tier 선택. 저사양/데이터 절약은 낮은 tier, 필요한 경우 4K를 선택; 모든 기기에 4K 강제 금지.
- Desktop landscape와 mobile portrait를 동시에 preload 하지 않는다. 첫 프레임은 현재 방향의 최소 에셋 또는 작은 fallback; 메뉴는 HQ 완료와 독립적으로 사용 가능. 화면 방향 변경 시 새 방향을 지연 로드하고 오래된 요청 결과 무시, 교체 후 불필요 texture reference 해제.
- 웹에서 Godot load()/ResourceLoader 비동기화만으로 네트워크 절약을 주장하지 않는다. export_filter=all_resources는 PCK 전체를 전송하기 때문. HQ 배경은 PCK 밖의 content-hashed same-origin WebP/PNG로 별도 배포하고 기기별 하나만 요청하는 방식을 우선. 작은 fallback만 PCK에 포함; 내장 native용 HQ 자산은 별도 export preset/pack. JS bridge 또는 HTTPRequest와 Image.load_webp_from_buffer → ImageTexture.create_from_image 등 엔진 호환 검증된 경로 사용. 배포 스크립트에서 외부 HQ 복사·URL·해시·manifest·누락 검증. 외부 요청 실패/오프라인/디코딩 실패 시 fallback과 정상 메뉴 유지. 파일 해시 기반 캐시; 기존 build-info와 배포 SHA 추적 유지.
- 런타임 메모리: RGBA8 4K 한 장 약 31.6 MiB (mipmap 포함 약 42.2 MiB), 1440×2560 약 14.1 MiB. 다운로드 크기와 디코딩/GPU 메모리는 별개. 여러 HQ 텍스처 동시 상주 방지.
- 에셋 선택과 저장 상태 판별을 분리. 기존 세이브/타이틀 우선 진입/Continue/설정/감소 모션/음소거를 유지.

## 4. CI / QA 완료 기준 (필수)
| 항목 | 검증 방식 |
|---|---|
| 원본·파생본 무결성 | 파일 존재/sha256/실제 해상도/포맷/decoded pixel 검증, 색감/안전영역 비교 |
| 디스플레이 | 1920×1080 DPR1, 1280×720 DPR2, 1920×1080 DPR2(4K backing store), 모바일 390×844 DPR3 및 480×854 DPR1, 가로/세로 회전; 실제 canvas width/height 기록 |
| 시각 | 실제 Godot 및 Chromium 캡처, 동일 크기 before/after, 100% 크롭(로고/별/함선/풀), stretch/crop/black frame/halo/가독성 검사 |
| 네트워크 | cold/warm cache, 요청 목록·전송 바이트·PCK 크기·선택 tier·fallback/HQ 요청 시각, 첫 타이틀 프레임/메뉴 응답/HQ 표시 시간; 반대 방향 HQ 전송 없음 확인 |
| 성능 | 동일 환경 baseline/변경 비교, 3회 이상 cold/warm 중앙값과 조건 기록; 초기 메뉴 응답은 기존 대비 +10% 또는 +250ms 중 큰 값 이내 목표. 초과 시 HQ 지연/예산 재조정, 계측 없는 로딩 개선 단정 금지 |
| 회귀 | 실제 타이틀 첫 실행/새로고침/Continue/기존 세이브 보호/설정, 터치·마우스·키보드, HQ 실패 fallback, 화면 회전, 기존 gameplay smoke |
| 배포 | exact PR head CI 성공·실제 캡처 검토 → merge → main 배포 성공 → 공개 build-info SHA/외부 에셋 URL·해시 확인 → 일반 공개 URL 실동작 확인 → 사용자 플레이 링크 |

DPR 에뮬레이션은 실제 Retina 기기 검증과 구분; 실기기 미검증이면 명시. 숫자는 운영 목표이며 측정 실패를 성공으로 표시하지 않는다. 단계 완료는 사용자 수용 후만.

## 5. 참고 근거
- Godot 2D 이미지 import/압축: https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_images.html
- Godot multiple resolutions / hiDPI: https://docs.godotengine.org/en/stable/tutorials/rendering/multiple_resolutions.html
- Godot Web export: https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html
- web.dev image performance / responsive delivery: https://web.dev/learn/performance/image-performance
- Google WebP lossless study: https://developers.google.com/speed/webp/docs/webp_lossless_alpha_study
위 근거는 엔진·웹 성능 일반 지침. 특정 상용 게임이 동일 내부 구조를 사용한다고 검증한 것은 아님.


## PIXEL-ART-01 — 코드 기반 픽셀 제작 (2026-12-02)
[Pixel-by-Code 제작 지침](../design-system/PIXEL_BY_CODE.md) 및 저장소 내 재현 예제. “픽셀로/도트로 디자인” 요청은 코드로 네이티브 격자에 직접 찍거나, 생성형 AI(이미지·3D 모델)·자동 축소로 만들 수 있다(DEV-027, 2026-12-09); 어느 방법이든 같은 게이트와 사용자 승인을 거친다. 원본/해상도별 분기/투명 PNG/소스/검증을 보존. 기존 회화적 아트, DS 및 GDD/DEV 게이트 유지; 예제는 연구용이며 런타임 채택 승인 아님. DS-01~09 디자인 방향 승인 완료; 실제 구현 미결.


## VISUAL-ARCHIVE-01 — 모든 제시 시각 자료 보존 (2026-12-02)
[의무 보존 지침](../design-system/VISUAL_ARCHIVE_POLICY.md) · [시각 자료 인덱스](../design-system/VISUAL_ARCHIVE_INDEX.md). 자체 그림·코드/SVG·비교 시안(미선택 포함)·인라인 도식·외부 레퍼런스를 실제 파일/출처와 연결하고 미확보를 명시. 공개 권리 미확인 자료는 공개 GitHub 재호스팅 금지. 매 기획에서 커밋 및 저장 위치 검증. 기존 승인/DEV 게이트 유지.


## Design System v1.0 — 승인 방향 확정 (2026-12-02)
[통합 실행 지침](../design-system/DESIGN_SYSTEM_V1_EXECUTION.md) · [개발 인계](DESIGN_SYSTEM_V1_HANDOFF.md) · [정합성 감사](../design-system/DS_V1_CONSISTENCY_AUDIT_20261202.md) · [시각 자료 인덱스](../design-system/VISUAL_ARCHIVE_INDEX.md). DS01/02 방향 및 DS03~09 C 승인(9/9); 현재 명시적 DEV 게이트 우선. 최종 폰트/토큰/아트/실제 코드·엔진·다음 단계·배포 승인 아님. 과거 날짜의 상태 기록은 역사. 제작 시 ART-POLICY-01, PIXEL-ART-01, VISUAL-ARCHIVE-01 준수. 실제 확인/검증/사용자 수용 구분.


## CHAR-PIPELINE-01 — 캐릭터 기본 제작 순서 (2026-12-02 승인)
[필수 캐릭터 제작 Flow](../design-system/CHARACTER_PRODUCTION_FLOW.md): 원화/정체성 → SD/게임용 단순화 시안 및 방향 승인 → 코드 기반 네이티브 정지 포즈(주인공 64/96px 비교 후보) 및 외형 확인 → 모델시트/파츠 → 필요한 애니메이션 → 기술/시각 QA 및 VISUAL-ARCHIVE-01 보존. 이미 승인된 동일 SD 재사용 가능. SD는 역할별 조절, 실제 픽셀은 직접 좌표/색 코드 또는 생성형 AI·자동 축소(DEV-027), 어느 쪽이든 같은 게이트와 사용자 승인. CHAR-01 32/48px v1 기술 PASS이나 생김새 차이 사용자 지적, 시각 승인 보류/연구 보존. 다음 SD→64/96 정지 포즈 비교부터. 새 시안/런타임/DEV 승인 아님.
