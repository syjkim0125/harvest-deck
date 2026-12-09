# 3D / 복셀 시험 준비 (2026-12-08, 사용자 결정 전 시험)

사용자: "일단 다른거 승인하기 전에 3d로 시험 먼저 해볼거야. 일단 블렌더 말고 다른 도구가 있는지 확인해볼게. 다른 사람들이 공유한 워크플로 좀 탐색해보고.. 아니면 복셀로 하는건 어때?"
범위: 렌(사람형), 모모(네 발 펫), 스패로우(함선) 세 대상으로 일반 3D와 복셀을 시험해, 쿼터뷰·탑뷰 픽셀 렌더를 지금 픽셀 그림(pixel-roster)과 비교한다. 아트 방식 변경·게임 반영은 별도 결정.

## input/ — 이미지→3D·복셀 도구에 넣을 원화 크롭 (refs/ 원본에서 잘라 1024 px 안팎으로 키움)
| 파일 | 내용 | 쓰는 곳 |
|---|---|---|
| wren-front / wren-side / wren-back | 렌 3면도 각각(원화 시트 오른쪽 위) | 정면 한 장 또는 다중 시점 입력 |
| wren-turnaround | 3면도 한 장 | 시트 입력을 받는 도구 |
| wren-sd-chibi | 시트 아래 SD 꼬마(원본 120×170을 6배, 흐림 있음) | 게임 비례(약 2.8등신)로 만들 때 참고 |
| momo-main | 모모 원화 | 펫 시험 |
| sparrow-main / sparrow-side / sparrow-front / sparrow-side2 / sparrow-3view | 스패로우 대표 그림과 3면도(위에서 본 그림은 원화에 없음) | 함선 시험, sprite-stacking |

## 조사 메모 (업체 설명 위주, 직접 사용 확인 전)
- 3D→픽셀: 브라우저 3D to pixel art(4/8/16방향, Godot SpriteFrames), Sprite Press, PixlyBakery, Godot Pixel Renderer, Blender True Pixel Art Generator.
- 원화→3D: Hyper3D Rodin, Tripo, Meshy, Hunyuan. 원화→복셀: Sorceress Voxel Studio(뼈대 포함 주장), Hyper3D 복셀.
- 복셀 편집·동작: MagicaVoxel(모델링, 프레임식), VoxEdit(뼈대, glTF 동작 내보내기 확인 필요), Blockbench(glTF 확실, 부위 단위 동작만).
- 이 컨테이너: Blender 앱 없음, `bpy` 5.3.1 휠 내려받기 가능 확인(미설치).

## 시험 결과 (2026-12-08)

### 조합 C — 스패로우: 3면도 → 4면 시트 → sprite-stacking 슬라이스 (`sprite-stack/`)
- 실행: `make_sheet.py`(rembg birefnet-general-lite 마스크 ∪ 종이색 거리 마스크, 구멍 채움 → 6 px 블록 다수결로 원본 픽셀화(흐림 처리 없음) → 1 px 외곽선) → 스킬 `views_to_slices.py --slices 55 --order reading --top-nose down --shade 0.15 --colours 32 --bevel 1`.
- 가정: 원화에 위에서 본 그림이 없어 TOP을 **합성**함(옆모습 길이·앞모습 폭·날개 위치 0.58–0.95를 원화에서 읽어 정함). 뒷모습도 없어 앞모습을 좌우 반전해 씀.
- 결과 `check.png`: **시각 불합격(자체 판정)**. 8방향 모두 선체가 상자처럼 뭉치고 잡티가 많으며, 돛·깃발 모양이 사라짐. 1:1 크기에서 함선으로는 읽히지만 pixel-roster `s02-sparrow`보다 확실히 못함.
- 원인: (1) 진짜 TOP 그림 없음 (2) 원화가 부드러운 채색이라 슬라이스를 돌리면 번짐(스킬 게이트 3 위반) (3) 돛·깃발·밧줄이 많은 복잡한 배라 시각 헐(visual hull)이 빈 공간을 메움.
- 결론: 스프라이트 스태킹은 **딱딱한 4면 픽셀 시트를 따로 그렸을 때**만 쓸 만함(상자형 함선·소품). 사람형 동료·펫에는 맞지 않음.

### 조합 A/B — 원화 → TripoSR 메시 → (FormFrame 자동 뼈대) → 쿼터뷰/탑뷰 렌더 → 픽셀 / 복셀화
- 준비함: TripoSR(오픈소스 이미지→3D) 소스와 CPU용 의존성 설치, torchmcubes 대신 scikit-image marching cubes로 바꾸는 패치, 자체 실행 스크립트 `img2mesh.py`(스크래치 공간).
- **실행 안 함**: 이 세션의 권한 판정이 Hugging Face 모델 가중치를 받아 외부 코드를 실행하는 것을 막음. 사용자 허락 전에는 우회하지 않음.

### FormFrame (github.com/sungkue/FormFrame) 평가
- Rust로 짠 GPL-3.0 명령줄 도구(별 105개, 커밋 24개). 이 컨테이너에서 빌드 성공.
- 할 수 있는 것: 메시 정리·리토폴로지, 사람형/네발 **자동 뼈대**(복셀 기반 스키닝), 맵 굽기, CPU 렌더(NPR 포함), 동작 검사.
- 없는 것: 원화→3D 생성, 픽셀/스프라이트 시트 출력. 따라서 단독으로는 못 쓰고, 이미지→3D 도구 뒤 "뼈대 달기·렌더" 단계로만 쓸 수 있음. GPL이라 게임에 코드를 넣지 말고 외부 도구로만 쓰는 것이 안전함.

## 2차 시험: 무료 오픈소스 조합 (2026-12-09, 사용자 "진행해")
도구 위치: `render/` (직접 작성 스크립트). 외부 코드·모델은 스크래치 공간에서만 실행하고 저장소에 넣지 않음.
산출 이미지: `results/`. 평가 기준: 원화와 나란히, 게임 크기(동료 96 px·펫 64 px·함선 72 px)에서 얼굴·실루엣·흐림/깨짐.

| # | 조합 | 대상 | 판정(자체) | 핵심 이유 |
|---|---|---|---|---|
| E1 | 원화 1장 → TripoSR(MIT, CPU 약 50초/장) → 3D 메시 | 렌·모모·스패로우 | 부분 | 앞모습 실루엣은 남지만 머리는 덩어리(얼굴 없음), 뒷면은 어두운 추측, 모모 옆면은 종잇장처럼 얇음 |
| E2 | E1 메시 → 직접 만든 소프트웨어 렌더러(`mesh2pixel.py`, 쿼터뷰 35° 8방향 + 탑뷰, 셀 음영) → 블록 다수결·공용 팔레트 | 셋 다 | 불합격 | 게임 크기에서 색이 진흙처럼 뭉침. 원화 색을 앞면에 다시 투영(`project_colors.py`)해도 조금 나아질 뿐 |
| E3 | E1 메시 → 복셀(30칸) → 같은 렌더 | 셋 다 | 불합격 | 메시 잡티가 그대로 블록이 됨. 복셀은 손으로 만든 모델이어야 의미 있음 |
| E4 | E1 메시 → FormFrame 자동 뼈대(사람형 19본·네발 19본, 1초 미만) → Blender(bpy) 절차식 걷기 → 픽셀 | 렌·모모 | 부분/불합격 | 렌: 다리가 실제로 번갈아 움직임(뼈대·가중치는 동작) — 하지만 색은 E2처럼 뭉침. 모모: 다리가 거의 안 움직이고 몸통이 찌그러짐. FormFrame 자체 검사도 다리 간섭(허벅지 약 700점)·부피 붕괴(최대 37~43%) 경고 |
| E5 | 대조군: 잘 만든 무료 3D(CC0/CC-BY) → bpy 동작 → 같은 렌더러 | 여우(Khronos Fox, 걷기)·로봇(Quaternius RobotExpressive) | 여우 합격 / 로봇 도구 버그 | 모델이 깨끗하면 같은 렌더러로 8방향 걷기가 선명하게 나옴. 로봇은 뼈에 직접 붙은 부품(발)이 떠 있는 내 추출기 버그 — 미해결 |
| E6 | 원화 1장 → Meta AnimatedDrawings(MIT, 관절 16개 직접 지정, Xvfb) → 동작 GIF → 픽셀 | 렌 | 부분 | 옷 색·스카프·고글이 3D보다 잘 남고 동작도 됨. 단 앞모습 한 방향뿐, 팔이 몸통 그림을 끌고 가 망토처럼 늘어남, 얼굴 소실 |
| E7 | Hunyuan3D-2 무료 데모(GPU) | 렌 | 실행 못함 | 익명 무료 GPU 할당량 소진. HF 토큰(무료 계정) 있으면 가능. TRELLIS 데모는 소유자 쪽 설정 오류로 중단 상태 |
| R | CC0 레퍼런스 수집 | — | 일부 | Quaternius·Kenney·poly.pizza·OpenGameArt는 자동 다운로드 차단(Cloudflare/403). GitHub에 있는 CC0/CC-BY 모델 2개만 받음(아래 출처) |

### 결론
- **"3D에서 픽셀로"는 방법 자체는 맞다** — 여우 대조군처럼 깨끗한 3D 모델이면 8방향·동작이 선명하게 나온다.
- **막히는 곳은 '원화 → 3D' 단계**: 무료 CPU 모델(TripoSR)은 애니 원화의 얼굴·옷 디테일을 못 살린다. 지금 픽셀 그림(pixel-roster)보다 모두 못하다.
- 따라서 다음 시험 후보: (1) 더 좋은 원화→3D(Hunyuan3D-2 데모: HF 토큰 필요, 또는 Meshy/Tripo 무료 크레딧으로 사용자가 직접 만든 .glb) → 같은 렌더러 (2) 2D 쪽은 AnimatedDrawings에 '팔·몸통을 분리한 원화'를 넣으면 망토 문제가 줄어드는지.

### 출처·라이선스 (실험용 대조군, 게임 사용 아님)
- RobotExpressive — Tomás Laulhé(Quaternius), CC0 1.0, three.js 저장소 examples/models/gltf.
- Fox — 모델 PixelMannequin(CC0), 리깅·애니 tomkranis(CC-BY 4.0), glTF 변환 AsoboStudio·scurest(CC-BY 4.0), KhronosGroup/glTF-Sample-Assets.
- 도구: TripoSR(MIT), FormFrame(GPL-3.0, 외부 도구로만), AnimatedDrawings(MIT), Blender bpy 5.3.1(GPL, 외부 도구로만).

## 3차 시험: 무료 리깅 팩(KayKit) + FormFrame, Blender 없이 (2026-12-09, 사용자 "응 진행해")
- 자료: KayKit Character Pack Adventures 1.0 (Kay Lousberg, CC0, 공식 GitHub `KayKit-Game-Assets/KayKit-Character-Pack-Adventures-1.0`). 캐릭터마다 동작 76개 내장(걷기·달리기·공격·피격·회피·점프·앉기 등).
- 흐름(이번엔 Blender 미사용):
  1. `kaykit_restyle.py` — 팔레트 아틀라스(8×4 칸) 색칸만 렌 색으로 교체(명암 그라데이션 유지), 무기·망토 숨김. 순수 파이썬.
  2. `make_goggles.py` — 고글 소품(.glb) 생성. FormFrame `forma` 모델러는 리눅스용 바이너리가 없어 trimesh로 대신.
  3. FormFrame `assemble` — 고글을 `head` 뼈에 고정 부착(애니메이션 따라 움직임 확인).
  4. FormFrame `sheet` — 질감·툰 음영, `front` 회전으로 8방향, 동작 클립 1개당 약 0.1초.
  5. `ffsheet2pixel.py` — 배경 제거 → 2 px 블록 다수결 → 공용 24색 → 1 px 외곽선. 모든 방향·프레임이 같은 기준점.
- 결과: `results/e8-kaykit-knight-walk-8dir.png`(원본 기사), `e8-wren-kaykit-walk-8dir.png`, `e8-wren-kaykit-punch-8dir.png`, `compare-board-2.png`.
- 판정(자체): **기술 합격 — 지금까지 실험 중 유일하게 8방향·동작이 모두 선명하고 얼굴이 읽힘.** 흐림·깨짐 없음.
  **렌 닮음은 부분**: 머리 모양(로그의 긴 생머리 ↔ 렌의 짧은 뻗친 머리), 재킷(남색 단색 ↔ 올리브 위장무늬+털 깃), 바지(크림색이 거의 안 보임), 2.5등신 KayKit 체형이 다름. 고글·노란 스카프·은발·장갑은 반영.
  → 렌답게 하려면 머리·재킷 깃 등 '부품 교체 모델링'이 필요(Blender 또는 Forma). 색 교체만으로는 한계.
- 현재 pixel-roster 그림과 비교: 원화 닮음은 pixel-roster가 낫고, 동작·방향 확장성은 이 방식이 압도적.

### FormFrame 실사용 평가 (Blender 대신)
| 기능 | 결과 |
|---|---|
| `sheet` (스프라이트 시트 렌더) | 아주 좋음. CPU로 클립당 ~0.1초, 질감·툰·배경색 지정, `front`로 방향 회전. 다만 프레임 라벨 글자가 박혀 나와 잘라내야 함, 카메라는 `game`/`front`/`side` 고정 |
| `inspect` | 좋음. 클립 76개·메시·뼈 목록, 메시 건강 경고 |
| `assemble` (뼈에 소품 부착·메시 숨김) | 좋음. 고글이 머리를 따라 움직임. 오프셋은 몇 번 맞춰 봐야 함 |
| `rig` (자동 뼈대) | 동작은 함. 단 AI 메시(TripoSR)에선 다리 간섭·부피 붕괴 경고, 결과도 약함 |
| `retarget` | 영상 추적 데이터용이라 이번 용도(동작 옮기기)엔 안 맞음 |
| `forma` (절차 모델링) | 리눅스에선 별도 설치 필요(저장소엔 윈도 exe만) → 이번엔 못 씀 |
| 정점색 | 선형값으로 해석 → sRGB 색을 미리 변환해야 의도한 색이 나옴 |
- 결론: **"모델이 이미 있을 때 렌더·부착·검사"는 Blender 대신 충분.** 모델을 새로 만들거나 크게 고치는 일(머리 교체 등)은 Forma 설치 또는 Blender가 여전히 필요.

## 5차 검토: 사용자가 준 무료 오픈소스 3개 (2026-12-09)
사용자: "유료인 것들은 쓰지 말자" → Pixel Engine·Meowa·PixelLab 등 유료 서비스 제외.

| 저장소 | 정체 | 이 서버에서 | 판정 |
|---|---|---|---|
| [cobanov/pixelart-gaussiansplat](https://github.com/cobanov/pixelart-gaussiansplat) (MIT, three.js+Spark) | glTF/GLB(뼈대·동작 포함)를 '가우시안 스플랫'으로 바꿔 브라우저에서 **픽셀 아트로 렌더**: 2×2 표본 → 덮인 면적으로 픽셀 결정, 팔레트 '투표'(두 재질 평균색 없음), 외곽선은 자기 색의 어두운 단계 | **실행함(E10)** — 렌 KayKit 모델 변환(14.4만 점), 시점 고정용 `yaw` 패치(`render/splat-viewer-yaw.patch`), 헤드리스 Chromium 캡처(`render/splat_capture.cjs`) | **기술 합격(자체)**: `results/e10-splat-quarter-walk-8dir.png`·`e10-splat-top-walk-8dir.png`. 흐림 없음, 팔레트 일관, 얼굴·고글 읽힘, 탑뷰도 읽힘. 다만 모델이 같아 렌 닮음은 E8과 같은 한계. 웹(three.js)용이라 Godot 게임엔 시트로 구워 넣거나 같은 방식을 셰이더로 옮겨야 함 |
| [lurkar/just-add-z](https://github.com/lurkar/just-add-z) (MIT, Claude Code 플러그인) | 그림 1장/3면도 → 3D(Pixal3D·TRELLIS.2 무료) → 뼈대(SkinTokens, Mixamo 이름) → 문장으로 동작 생성(Kimodo) → 동작 검사 → 이펙트 → GLB/FBX 내보내기 | **실행 불가**: Windows 10/11 전용 + 무료 엔진은 NVIDIA GPU(뼈대 16 GB 이상, 전체 약 86 GB). 이 서버는 리눅스·GPU 없음. GPU 없으면 유료 Tripo뿐 | **잠재력 최고(미검증)**: 원화→3D 단계가 지금 병목인데, 사용자 PC가 Windows + NVIDIA 16 GB 이상이면 무료로 해결 가능. 사용자 PC 사양 확인 필요 |
| [gracelungu/cosprite](https://github.com/gracelungu/cosprite) (MIT, 로컬 웹 편집기) | 픽셀 편집기(레이어·프레임·어니언스킨·타임라인) + Claude Code가 옆에서 그리는 협업 도구, Godot 폴더 구조 지원, 2D 벡터 리그(뼈·IK) | 설치는 가능하나 화면(127.0.0.1)은 사용자 PC에서 열어야 의미 있음 | **보조 도구**: 내장 '참조 그림→스프라이트' 스킬은 축소·색 줄이기·손 정리로, 우리 pixel-roster 과정과 같은 원리(우리 쪽이 더 정교). 사용자가 직접 프레임을 보고 고치는 편집기로는 유용 |

## 6차 시험 (2026-12-09, 사용자 "둘 다 진행해")

### E11 — 코드로 조립한 꼬마 렌 (AI·외부 모델 없음)
- `render/build_chibi.py`: 기본 도형 66개(구·캡슐·원뿔·고리·상자)를 12개 관절 뼈대에 고정해 렌을 조립. 색은 원화에서 읽음. 걷기·펀치·대기 동작도 코드로 계산. 같은 코드를 돌리면 언제나 같은 결과(저장소의 '코드 재현' 규칙에 맞음). 정지 모델 `models/wren-codechibi.glb`.
- 렌더: `mesh2pixel.py` (쿼터뷰 40°, 8방향, 96 px 칸, 2 px 블록 다수결, 1 px 외곽선). 공용 팔레트(20색)를 켜면 큰 은발이 색을 독차지해 남색 재킷이 검게 뭉개져서, 이미 단색인 이 모델은 팔레트 축소 없이 렌더.
- 결과: `results/e11-codechibi-model-hires.png`, `e11-codechibi-walk-8dir.png`, `e11-codechibi-punch-4dir.png`.
- 판정(자체): **기술 합격, 렌 닮음은 KayKit 개조(E8)보다 가까움** — 고글(이마 위)·노란 스카프·털 깃·남색 재킷+올리브 패치·크림 바지·노란 테 부츠가 모두 원화 요소. 한계: 게임 크기에서 뻗친 머리 끝이 둥근 덩어리로 보임, 얼굴 비중이 원화보다 작음, 도형이 단순해 '손그림 맛'은 없음. 조정은 숫자만 바꾸면 되므로 반복 수정이 쉬움.

### E12 — Stable Fast 3D (원화 → 질감 3D, CPU) → 픽셀 스플랫 렌더
- Stability AI Community License(연 매출 100만 달러 미만 무료). 모델은 허깅페이스 '동의 후 받기'라 사용자의 무료 계정 토큰을 환경 비밀로 저장해 사용(값은 세션이 볼 수 없음). Python 3.11 별도 환경 + PyTorch 2.4.1 CPU, `SF3D_USE_CPU=1`.
- 3장(렌·모모·스패로우) 모두 CPU로 각 1분 안팎. 결과 메시(UV 질감 포함)를 pixelart-gaussiansplat 변환기로 픽셀 렌더(질감을 제대로 읽음), 8방향 쿼터뷰.
- 결과: `results/e12-sf3d-splat-8dir.png` (윗줄 렌, 가운데 모모, 아랫줄 스패로우).
- 판정(자체): **TripoSR(E1)보다 낫지만 게임용은 아님.** 렌은 다리 분리·노란 부츠·재킷 덩어리가 살았으나 얼굴·은발·고글이 진흙색으로 뭉개짐. 모모는 앞모습에서 눈·얼굴이 읽힘(가장 나은 결과), 옆·뒤는 추측. 스패로우는 돛·깃발이 조각나 형태 붕괴. 원화 1장 → 3D의 한계(보이지 않는 면은 추측)가 그대로 남음.

### 정리 (6차까지)
| 경로 | 렌 닮음 | 동작·방향 | 무료 | 저장소 규칙 |
|---|---|---|---|---|
| pixel-roster(현재 픽셀 그림) | 가장 높음 | 정지 1장 | ✅ | 규칙 경로 |
| E8 KayKit 개조 + FormFrame | 중간(색만 바꿈) | 76동작·8방향 | ✅ | 외부 CC0 모델 기반 |
| E10 스플랫 렌더 | (모델 따라감) | 8방향·동작 | ✅ | 렌더 방식만 |
| **E11 코드 조립 꼬마 렌** | **중상(원화 요소 대부분)** | 코드 동작·8방향 | ✅ | **코드 재현 — 가장 잘 맞음** |
| E12 Stable Fast 3D | 낮음~중간 | 뼈대 없음 | ✅(토큰) | AI 생성 |

## 7차: 무료 3D 에셋을 이 게임에 쓸 수 있나 (E13, 2026-12-09)
사용자: "3d 에셋도 한 번 이 프로젝트에서 활용할 수 있는 것이 있는지 봐줄래"
- 받은 것(모두 **CC0**, OpenGameArt 페이지 표기 확인, 원본은 저장소에 넣지 않음): Quaternius **Ultimate Space Kit**(GLB 87개 — 우주인·메카·적 3종·행성·탐사차·돔·건물·바위·식물·아이템, 캐릭터는 동작 포함), Quaternius **Ultimate Spaceships**(FBX/OBJ — GLB 아님, 변환 필요, 미시험).
- 그 밖에 확인만: Quaternius Sci-Fi Essentials Kit·Modular Sci-Fi(CC0, OpenGameArt), KayKit **Space Base Bits**(CC0, 공식 GitHub에서 받을 수 있음).
- 렌더: 정지 소품은 픽셀 스플랫(E10 방식), 동작 캐릭터는 FormFrame sheet → `ffsheet2pixel.py`(스플랫 뷰어는 Quaternius 뼈대(크기 조정된 뼈)에서 빈 화면 — 뷰어 문서의 '뼈 크기 조정 미지원' 제한).
- 결과: `results/e13-spacekit-props-8dir.png`(탐사차·지오데식 돔·하우스 포드·큰 바위·외계 식물, 8방향), `results/e13-spacekit-animated-4dir.png`(적 걷기·메카 걷기·우주인 달리기, 4방향).
- 판정(자체): **소품·적·탈것엔 쓸 만함.** 형태가 단순해 픽셀로 줄여도 깨끗하고, 정체성이 정해진 캐릭터가 아니라 원화 닮음 문제가 없음. 문제: ① 색이 원색(분홍 메카·초록 적)이라 **우리 팔레트로 재채색 필수**, ② '하우스 포드'는 부품이 흩어져 렌더됨(변환기의 노드 위치 처리 문제 추정 — 미해결), ③ 우주선 팩은 FBX/OBJ라 변환 후 시험 필요.
- 쓸 곳 제안: 행성 탐사 맵의 바위·식물·구조물·탐사차, 이름 없는 적·드론, 함선 외부 소품. 동료·펫(이름 있는 캐릭터)에는 쓰지 않음.
