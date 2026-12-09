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

## 4차 시험: Godot 안에서 바로 픽셀 렌더 (E9) (2026-12-09, 사용자 "Godot 실행 허용할게, 다시 진행해")
목표: 미리 구운 스프라이트 시트 대신 Godot 4.6(GL Compatibility)이 직접 (a) 코드로 만든 부품을 3D 캐릭터에 붙이고 (b) 쿼터뷰·탑뷰 8방향 동작을 선명한 픽셀로 렌더할 수 있는지 시험. **시험 증거일 뿐 승인된 그림이 아님. Gate 진행 없음.**
첫 시도에서는 세션 권한 판정이 Godot 실행을 막아 준비만 했고, 사용자 허용 후 실행함.

### 만든 것 (`godot-trial/`, 게임 `game/`과 분리된 시험 프로젝트)
| 파일 | 내용 |
|---|---|
| `project.godot` | GL Compatibility, 3D MSAA 끔, 2D 기본 필터 nearest. 모델 `models/wren.glb`는 `../models/wren-kaykit-rogue-goggles.glb` 심볼릭 링크 |
| `scripts/wren_parts.gd` | 렌 부품을 기본 도형으로 생성 → BoneAttachment3D로 부착. 머리 뭉치(원뿔 13개, `head`), 베이지 털 깃(납작한 토러스, `chest`), 올리브 위장 조각(납작한 구, `chest`·양 `upperarm`). 위치는 모델의 휴지 자세 뼈·메시 AABB로 계산(손으로 만든 메시 없음) |
| `shaders/toon3.gdshader` | unshaded 3단 툰. 빛 방향을 카메라 공간에 고정 → 방향·프레임마다 같은 명암 |
| `shaders/outline_post.gdshader` | 원래 해상도에서 1 px 실루엣 외곽선(4방향 알파 검사) |
| `scripts/capture.gd` | SubViewport 80×96(캐릭터 키 약 70 px) → 외곽선 SubViewport → 창에 nearest 3배 미리보기. 직교 카메라 쿼터뷰 35°·탑뷰 70°, 모델 45°씩 8방향, `Walking_A`·`Unarmed_Melee_Attack_Punch_A` 각 8프레임 PNG 저장. 고글 위치 보정 포함 |
| `../render/e9_sheets.py` | 프레임 → 시트(행=방향 S,SE,E,NE,N,NW,W,SW / 열=프레임)·비교 보드, nearest 정수 확대만 |

실행 명령:
```
godot --headless --import --path godot-trial
xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --path godot-trial -- --out=<dir>
python3 -I render/e9_sheets.py sheet <dir> quarter Walking_A 3 results/e9-godot-quarter-walk-8dir.png
```
GPU 없이 Mesa llvmpipe(OpenGL 4.5)로 256장 렌더에 약 5초.

### 결과 이미지 (`results/`)
- `e9-godot-quarter-walk-8dir.png`, `e9-godot-quarter-punch-8dir.png`: 쿼터뷰 8방향×8프레임(3배)
- `e9-godot-top-walk-8dir.png`, `e9-godot-top-punch-8dir.png`: 탑뷰 70°
- `e9-compare-board.png`: 원화 | pixel-roster c2 | e8 FormFrame | E9 부품 없음 | E9 쿼터 S·SE | E9 탑 S·SE (같은 4배)
- `e9-parts-iterations.png`: 수정 전후 v1→최종(아래 기록)
- `e9-godot-window-preview-x3.png`: Godot 창 안의 nearest 3배 미리보기 캡처
- `e9-frames/`: 남쪽(S) 방향 원본 1배 프레임

### 수정 기록 (같은 높이로 전후 비교: `e9-parts-iterations.png`)
1. v1: 머리 가시가 너무 크고 위로 솟아 고슴도치처럼 보임. **고글이 발밑에 렌더됨**: FormFrame이 고글을 스킨 메시로 붙였는데 Godot 가져오기에서 뼈 바인딩이 어긋남 → 스킨 없는 복사본을 `head` BoneAttachment3D 아래에 다시 붙여 해결
2. v2: 가시를 작게, 뒤·옆으로 눕힘 → 이번엔 거의 안 보이고 머리가 흰 헬멧처럼 읽힘. 털 깃이 몸 안에 묻힘
3. v3/v4: 깃을 키우니 노란 스카프를 가리고, 줄이니 다시 묻힘 → 중간값
4. 고글을 이마 위로 올리니 뒷모습(N)에서 머리와 떨어져 떠 보임 → 올림을 0, 기울기 12°로 낮춤
5. 펀치 일부 프레임(NE·NW)이 캔버스 위쪽에서 잘림(15장) → 캔버스 72×88→80×96, 같은 픽셀 밀도 유지 → 잘림 0

### 판정 (자체, SELF 검토, 사용자 승인 아님)
- **기술: 합격.** 흐림·안티에일리어싱 없음(nearest만), 1 px 외곽선 일정, 8방향·두 동작 모두 같은 기준점, 프레임 사이 깨지거나 깜빡이는 부품 없음. 쿼터뷰 S·SE·SW에서 눈과 고글이 읽힘. 코드 부품이 뼈를 따라 움직임. Godot이 런타임에 이 일을 할 수 있다는 것은 확인함(구운 시트 없이 3D 모델 하나로 방향·동작 수만큼 픽셀 프레임 생성).
- **렌 닮음: 부분~불합격.** e8보다 고글·털 깃·은발 뭉치가 조금 더 렌 쪽이지만:
  - 머리: KayKit 로그의 둥근 머리(후드형 머리카락)가 그대로라 원뿔 몇 개로는 '짧게 뻗친 머리'가 안 됨. 머리 위 회색 점처럼 보이는 원뿔 끝이 잡티처럼 읽힘
  - 몸: 재킷 위장무늬·크림색 바지·노랑 장식 부츠는 거의 안 보임(올리브 구 몇 개는 얼룩 정도)
  - 체형: 2.5등신 큰 머리라 **탑뷰는 흰 공**처럼 보이고 몸과 얼굴이 거의 안 보임 → 탑뷰 판독성은 나쁨
  - 색: 텍스처 그라데이션 때문에 프레임당 약 360색. 공용 팔레트 고정(양자화)은 아직 안 함
  - 원화 닮음은 여전히 pixel-roster c2가 가장 나음
- 도형만 붙이는 방식으로 고칠 수 있는 범위를 넘어섬(같은 증상 반복 금지 규칙에 따라 여기서 멈춤). 렌답게 하려면 머리·재킷·바지 메시 자체를 교체해야 함(Blender 또는 렌 체형에 맞게 처음부터 만든 3D 모델).

### 한계·미확인
- 사람 눈 확인은 3배 확대 시트와 1배 원본 일부만 함. 실제 게임 화면 크기·배경·모바일에서는 확인 안 함(Gate J에 해당, NOT_RUN)
- 다른 모델(펫·함선), 실시간 성능(모바일 GPU), 웹 내보내기는 시험 안 함
- 툰 음영 빛 방향은 화면 기준 고정. 게임 조명과 맞출지는 결정 필요

### 게임에 쓰려면 (별도 DEV 승인 필요)
1. 런타임 방식(3D 모델 + SubViewport 픽셀 렌더)과 미리 굽기 방식(같은 스크립트로 PNG 시트 출력) 중 선택. 미리 굽기는 지금 시트 흐름과 그대로 호환
2. 렌 전용 3D 모델(머리·옷 교체) 또는 원화 맞춤 모델
3. 공용 팔레트 양자화 셰이더, 카메라 픽셀 스냅(이동 중 떨림 방지), 캐릭터별 캔버스 크기 규칙
4. 모바일·웹(GL Compatibility)에서 성능 측정

### 사용자 피드백 (2026-12-09)
- "전혀 원화캐릭터처럼 보이질 않네...?" → E9 결과는 **시각 불합격(사용자)**. 기술(Godot 픽셀 렌더) 확인과 별개로, KayKit 로그 몸체에 도형을 붙이는 방식은 렌 닮음에서 실패로 기록. 같은 방식(도형 덧붙이기) 반복 금지.
