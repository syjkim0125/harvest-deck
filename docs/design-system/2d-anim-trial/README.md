# 2D 동작 시험 — 렌 (2026-12-09)

사용자: "3D 변환안은 폐기하고 2D로 … 한 번 테스트 해보자. sprite-gen이나 이런 도구 괜찮은 오픈소스 있으면 쓰고"
범위: 실험 기록. 게임 반영·Gate 진행·승인 아님(사용자 결정).

## 도구 검토 (무료만)
| 도구 | 판정 |
|---|---|
| [aldegad/sprite-gen](https://github.com/aldegad/sprite-gen) (Apache-2.0) | 그림 생성을 ChatGPT(Codex)·Grok·OpenAI API로 함 → 유료 계정 필요 → **제외** |
| Pixelorama + Skeletor 확장, PySpine, SpookyGhost | 사람이 화면에서 조각·뼈를 직접 다는 편집기. 같은 원리(조각 이동)를 코드로 구현해 대신함 |

## 방법
1. **포즈 묶음** (`build_poses.py`): 렌 원화 시트 아래의 SD 꼬마 4포즈(서기·태블릿·스캐너·달리기)를 pixel-roster와 **같은 파이프라인·같은 설정·같은 픽셀 크기**로 변환(서기 마스크 높이 135 → 96 px 비율을 모든 포즈에 적용). 효과 그림(와이파이 표시·먼지·속도선)은 제외 영역으로 뺌.
2. **조각 이동 애니메이션** (`anim_parts.py`): 이미 만든 픽셀 그림을 엉덩이 줄(높이 74%)에서 위·아래로 나누고, 아래는 두 다리로 분리. 프레임마다 조각을 **정수 픽셀만큼** 옮겨 붙임 — 새로 그리거나 흐리게 하는 과정 없음.
   - 걷기 4프레임: 딛기 / 지나가기(몸 1 px 위, 한 다리 2 px 들고 1 px 안쪽) / 딛기 / 반대 다리.
   - 대기 4프레임: 몸 1 px 숨쉬기.
   - 달리기: 달리기 포즈가 2 px 튀는 2프레임.
   - 포즈 전환: 서기 → 태블릿 → 스캐너(행동 장면용).

## 결과 (`results/`)
`wren-walk.gif`·`wren-idle.gif`·`wren-run.gif`·`wren-poses.gif`, 프레임 시트 `wren-walk.png`·`wren-idle.png`(+`-x4`), 포즈 원본 `wren-stand/tablet/scan/run.png`.

## 판정 (자체)
- **렌 닮음: 3D 실험 전부보다 높음** — 원래 픽셀 그대로라 얼굴·고글·스카프·가방이 모든 프레임에서 같음. 흐림·깨짐 없음.
- **한계**: 걷기가 '제자리 발 들기' 수준(팔·가방 흔들림 없음). 방향은 원화 SD가 3/4 오른쪽 하나뿐 → 왼쪽은 좌우 반전, **정면·뒷모습 SD 원화가 없음**(탑뷰·쿼터뷰 4방향엔 정면·뒤 SD 그림이 필요).
- 다음 후보: 팔·가방 조각 추가(1 px 흔들림), 걷기 6프레임, 정면·뒤 SD 원화 확보(사용자 그림/원화 추가) 후 같은 방식.

## 2차: 무료 에셋 '리스킨' 시험 (사용자 "무료로 먼저 시험해봐")
- 바탕: OpenGameArt ["Hand-Drawn Chibi Walking Bases"](https://opengameart.org/content/hand-drawn-chibi-walking-bases) — **CC0**(페이지 표기 확인), 앞·옆·뒤 각 4프레임 걷기 맨몸 꼬마. 원본 파일은 저장소에 넣지 않음(스크래치에서만 사용).
- `reskin_base.py`: 바탕의 목 위(머리)를 지우고 → 목 아래를 높이 띠로 렌 옷 색(렌 픽셀 그림에서 직접 뽑은 색: 스카프·재킷·끈·바지·부츠 테·부츠)으로 칠함(바탕의 명암·선 유지) → 렌 픽셀 크기로 축소(4배 면적 평균 후 4×4 다수결, 렌 팔레트로 고정) → **렌 픽셀 그림의 머리(0~44행)와 가방**을 붙임. 바탕이 얇은 옆모습이라 몸을 가로 1.5배로.
- 버그 기록: 처음엔 "밝기 70 미만=선" 규칙이 렌의 어두운 재킷색(밝기 약 53)까지 선으로 바꿔 재킷이 검은 덩어리가 됨 → 선 기준을 35로 낮춰 해결.
- 결과: `results/wren-reskin-side-walk.gif`(+`.png`, `-x4.png`), 비교 `results/compare-partmove-vs-reskin.gif`(왼쪽: 조각 이동, 오른쪽: 리스킨).
- 판정(자체): **머리가 정체성을 거의 다 실어 날라서 렌으로 읽힘. 다리는 진짜 걷는 동작(조각 이동보다 자연스러움).** 한계: 몸이 단순(재킷 끈·주머니·털 깃 같은 원화 디테일 없음), 바지가 맨다리처럼 보임(렌 바지색이 살색과 비슷), 4번째 프레임 다리 모양이 다른 프레임과 어긋남. 앞·뒤 방향은 렌 정면·뒷머리 픽셀이 없어 미시험.
- 다음 후보: 몸 위에 렌 옷 디테일(끈·주머니·깃)을 프레임마다 같은 자리에 찍는 '옷 스티커' 추가, 바지 무늬/명암으로 맨다리 느낌 제거, 앞·뒤용 렌 머리 확보.

## 3차: 새 캐릭터(파일럿, 2026-12-10 시트) 걷기·달리기
사용자: "Sprite-gen이랑 2dimagetomotion … 두 개 오픈소스로 이 캐릭터 픽셀로 걷기 모션이랑 달리기 모션 뽑아봐"
- 원화 보관: `input/pilot-sheet-20261210.png` (sha256 앞 16자 `1360f5f436dc2f88`).
- **두 도구 실행 불가(이 세션)**:
  - [aldegad/sprite-gen](https://github.com/aldegad/sprite-gen) (Apache-2.0): 그림·동작을 ChatGPT(Codex 로그인)·Grok·OpenAI API(호출당 과금)·자체 유료 클라우드 크레딧 중 하나로 생성. 이 클라우드 세션은 사용자 ChatGPT 계정에 로그인할 수 없음.
  - [WU-HAOTIAN34/2dimg2motion](https://github.com/WU-HAOTIAN34/2dimg2motion) (MIT): 핵심 규칙이 "키포즈·중간 프레임은 반드시 Codex 내장 `image_gen`으로 다시 그림, 스크립트 변형·조각 이동 금지". Claude Code에는 그 그림 생성 도구가 없음.
  - 둘 다 사용자 맥에서 Codex(ChatGPT 유료 요금제 로그인)가 있으면 돌릴 수 있음 — 그 결과는 AI 생성 그림이므로 저장소 규칙상 예외 결정이 필요.
- **대신 무료 방식으로 만든 것**:
  - 포즈: 시트 아래 SD 꼬마 3개(서기·걷기 옆모습·환호)를 렌과 같은 파이프라인·같은 크기 기준으로 (`build_pilot_poses.py`) → `results/pilot-stand/walk/cheer.png`, `pilot-poses-x4.png`.
  - 걷기: CC0 걷기 바탕(옆) + 파일럿 걷기 포즈의 머리(0~56행) + 파일럿 색(재킷 #f3864c, 반바지·부츠 렌 팔레트 어두운색) (`reskin_base.py`, 몸 가로 2.3배) → `results/pilot-walk-reskin.gif`.
  - 달리기: 걷기 프레임에서 정수 픽셀 이동만으로 — 허리 위 앞으로 3 px 기울임, 지나가기 프레임 2 px 튀기, 프레임 95 ms (`make_run.py`) → `results/pilot-run.gif`.
- 판정(자체): 머리·헬멧이 원화 그대로라 같은 캐릭터로 읽힘, 흐림 없음. 한계: 꼬마 머리에 비해 몸이 작고 단순(재킷 디테일 없음), 달리기는 걷기를 빠르게·기울인 '유사 달리기'(진짜 달리기 다리 동작 아님), 옆 방향 하나뿐.

## 4차: 외부 AI가 그린 파일럿 시트 정리 (2026-12-10)

사용자가 `AI_SPRITE_REQUEST.md` 요청문으로 외부 이미지 AI에서 받은 두 장(원본 보존):
`input/pilot-ai-3view-20261210.png` (sha256 b124d77f…), `input/pilot-ai-walk-3dir-20261210.png` (sha256 09f1f0ca…).

받은 상태(요청 사양과 비교):
- 배경이 투명이 아니라 회색 질감 + 스프라이트 주변 어두운 번짐, 우하단에 생성 AI 반짝이 워터마크.
- 실제 픽셀이 아님: 3061×1312 그림 속 블록이 약 8.9px(걷기)·23.9px(3방향). 옆모습 줄만 블록이 9.3px로 달라서
  같은 캐릭터가 옆모습에서 2px쯤 작게 나옴.
- 캐릭터 키 약 47~52px(요청은 80px). 프레임 간 얼굴·헬멧은 대체로 일관됨.

정리(`clean_ai_sheet.py`, 재현 가능): 워터마크 inpaint → rembg 마스크 → 프레임별 격자 맞춤(간격·위치) → 칸 중심 색 샘플
→ 회색 배경·번짐 제거(머리 위·발밑 띠에서만) → 24색 공통 팔레트 → 칸 34×50 고정, 발 기준선·머리 중심 정렬.

결과 `results/ai-clean/`: `pilot-ai-walk-3dir-native.png`(272×150, 3줄×8프레임, 줄 순서 정면/뒷면/옆면 오른쪽),
`pilot-ai-3view-native.png`, `*-x6.png` 확대본, `pilot-ai-walk-row*.gif`, `pilot-ai-walk-4dir-x5.gif`(왼쪽=옆면 반전), `*-meta.json`.

한계: AI 원본의 흐릿한 경계 때문에 얼굴·손 주변 색 점이 남음. 픽셀 사람이 손으로 다듬기 전에는 시각 승인 후보일 뿐.
CHAR-PIXEL-02 M01/M12상 AI 래스터는 네이티브 원본이 아니므로, 게임 사용은 사용자 예외 결정 + DEV 승인이 별도로 필요.

## 5차: 실제 게임에 시험 적용 (2026-12-10, 사용자 요청 "게임에 한 번 적용해줘볼래?")

- 브랜치 `claude/companion-wren-gate-a`에서만. main 병합·배포·DEV/STEP 승인 아님. 최종 아트 승인 아님.
- `game/art/trial/pilot-walk-3dir.png` (= results/ai-clean/pilot-ai-walk-3dir-native.png, sha256 0382b73c…).
- `game/src/surface_view.gd`: `PILOT_TRIAL:=true`일 때 행성 지상(Veyra)에서 SVG 캡틴 대신 파일럿 시트를 그림.
  2배 정수 배율, CanvasTexture로 nearest 필터(다른 SVG는 그대로), facing으로 정면/뒷면/옆면 선택, 왼쪽은 좌우 반전,
  이동 중 11fps 8프레임 순환, 정지 시 1프레임. `false`로 바꾸면 원래 캡틴.
- 전투(위험 구역 진입·공격·회피)는 기존 캡틴 리그 그대로 → 전투 시 옛 캡틴으로 바뀌어 보임(공격·피격 시트 필요).
- 확인: Godot 4.6.3 GL Compatibility 실제 렌더 캡처(Xvfb) `results/game-trial/`, test_surface/combat/feel/landing_input/
  regions/practice 통과. 실제 기기·웹 빌드 미확인.

## 6차: 쿼터뷰 Veyra 지상 전체 교체 시험 → `../quarter-trial/README.md`
