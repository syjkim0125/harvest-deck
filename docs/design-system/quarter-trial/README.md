# 쿼터뷰 Veyra 지상 시험 (2026-12-10)

상태: 사용자 요청("행성 Veyra 지상 화면을 아예 저걸로 통째로 바꾸는거야", 쿼터뷰·확장·캐릭터 교체·대기 모션)에 따른
**시험 적용**. 브랜치 `claude/companion-wren-gate-a`에만 있음. main 병합·배포·DEV/STEP 승인·최종 아트 승인 아님.
참고 그림이 AI로 만든 픽셀풍 장면이라 CHAR-PIXEL-02 M01/M12 기준 네이티브 픽셀 원본이 아님(예외 결정 필요).

## 입력
`input/veyra-scene-ref-20261210.gif` — 사용자 제공, 640×360, 30프레임 100ms (sha256 718e76f0…).
캐릭터 대기 동작(고개 돌림), 수정 반짝임이 움직임. 우하단 반짝이 워터마크는 쓰지 않음.

## 만든 방법 (재현 가능)
1. `cut_parts.py GIF OUT`: 30프레임 중앙값으로 정지 배경. rembg로 우주선 모듈·수정 2종·바위·첨탑, GrabCut으로 기계 2종을
   오려냄. 깔끔히 안 잘리는 풀·버섯·자갈은 바닥 무늬(decal)로. 캐릭터는 30프레임 각각 오려 대기 동작 그대로 보존.
2. `build_map.py PARTS game/`: 넓힌 세계(x −800..800, 기존 −390..390)에 맞춘 800×1400 바닥 맵을 패치 이어붙이기로 생성,
   소품 배치표 `game/src/veyra_q_layout.gd` 생성. 기존 게임 지점(우주선, Luma 숲, 프리즘, Thornback 둥지, 바위 4개,
   능선과 통로 1곳, 북쪽 Lantern Hollow의 관측소·루멘)을 같은 좌표에 유지하고 동서로 수정밭·기계·바위를 추가.
3. 게임: `surface.gd` `QUARTER_TRIAL`(넓은 이동 범위와 능선), `surface_view.gd`(맵 바닥, 소품 y정렬·가림 반투명,
   수정·랜턴 발광, 카메라 맵 안 고정, 화면 1.5배). 주인공은 참고 그림 캐릭터 30프레임 대기 동작, 이동 시 살짝 흔들림,
   왼쪽은 좌우 반전. `QUARTER_TRIAL := false`면 기존 지상 화면.

## 확인
- Godot 4.6.3 GL Compatibility 실제 렌더 캡처(Xvfb) `results/`: 시작·Luma·프리즘·둥지·통로·Hollow·동·서 8곳, 대기·걷기 GIF.
- 테스트 통과: test_surface, combat, feel, landing_input, regions, practice, combat_journey, world, cabin, tactics.
- 미확인: 실제 휴대폰·웹 빌드, 성능(바닥 800×1400 텍스처 1장), 사람 눈 재미·가독성.

## 한계
- 걷기 동작 없음(대기 프레임으로 미끄러지듯 이동). 걷기·공격 시트 필요.
- Luma(SVG)·Thornback(기존 리그)은 옛 그림체 그대로라 섞여 보임.
- 바닥 이어붙이기 자국, 능선 바위 줄이 반복적. 우주선 모듈 아랫면이 직선으로 잘림.
- 모듈·소품에 충돌 없음(뒤로 지나가면 반투명).

## 2차 (2026-12-10): 소품 충돌 + 휴대폰용 웹 빌드
- 충돌: `build_map.py`가 소품 바닥 원(BLOCKERS)을 `veyra_q_layout.gd`에 함께 생성, `surface.gd`의 `obstacles()`가 기존 바위에
  더해 이동·회피 경로 판정에 사용. 능선·가장자리 줄(벽이 막음), 상호작용 지점(우주선 입구, 프리즘, 관측소, 루멘, Luma)
  근처 소품은 제외. 우주선 모듈은 시작점 서쪽(x −280)으로 옮겨 북쪽·동쪽 길을 비움(기존 이동 테스트 경로 유지).
- 테스트 16종 통과(surface, combat_journey, combat, regions, practice, landing_input, feel, earned_evasion, rhythm,
  tactical_link, pattern_variation, deck_edit, tactical_rhythm, world, cabin, tactics).
- 웹: 게임 폴더 사본에서 `web/trial_boot.tscn`을 시작 장면으로(타이틀·오프닝·비행 건너뛰고 Veyra 지상 바로 진입) Web
  내보내기(스레드 없음). `make_web_artifact.py`로 엔진 wasm(37.7MB)을 12MB 조각으로 나누고 페이지의 fetch 래퍼가 다시
  합쳐 비공개 claude.ai 아티팩트로 게시. 저장소의 game/ 시작 장면과 배포(Pages)는 바꾸지 않음.
- 확인: 로컬 Chromium 모바일 에뮬레이션에서 엔진 기동·이동 화면 확인. 아티팩트 뷰어 안 확인은 그 검사 환경에 WebGL이 없어
  엔진 화면까지는 못 봄(페이지 스크립트는 실행됨). 실제 휴대폰 미확인.

## 3차 (2026-12-10): 고화질 원본으로 선명하게 다시 만들기
- 입력: 사용자 제공 고화질 장면 `input/veyra-scene-ref-hq-20261210.webp` (2000×1116, sha256 eb646648…).
- `native_scene.py`: 그림 속 픽셀 격자가 4.165px 간격으로 일정함을 찾아(x·y 동일) 원래 해상도 478×266으로 복원,
  96색 팔레트로 정리 → `input/veyra-scene-native-478x266.png`. 이후 모든 그림은 이 실제 픽셀 기준.
- `cut_parts_hq.py`: 소품은 네이티브 장면에서 오림(수정은 색 마스크, 기계·우주선은 GrabCut, 바위·첨탑은 rembg).
  주인공: GIF 프레임을 네이티브로 줄이면 흐려져서 폐기(시도 기록), 고화질 정지 캐릭터로 대기 동작을 새로 구성
  (숨쉬기 = 머리·상체 1px, 고개 돌리기 = 머리 줄 좌우 반전, 30프레임 100ms로 GIF 박자 따름).
- `build_map.py ... hq`: 맵 600×1050 네이티브 px(세계 1단위 = 0.375px), 바닥 조각 28px(작은 조각은 잡음처럼 보였음),
  섞인 색은 장면 팔레트로 다시 맞춤. 게임은 정수 2배 + nearest 필터(바닥·소품·주인공)로 표시.
- 테스트 통과(surface, combat_journey, regions, practice, landing_input, combat). 결과 `results/hq/`, 웹 링크 갱신.

## 4차 (2026-12-10): 걷기 동작
- `make_walk.py`: 고화질 주인공 정지 그림에서 6프레임 걷기(다리를 가운데 열에서 나눠 번갈아 1~2px 굽힘, 착지 프레임에 몸
  1px 내려감, 반대쪽 손 1px 흔들림). 새로 그린 픽셀 없음. 110ms/프레임, 이동 중에만, 멈추면 대기 동작.
- 정면 한 방향 그림을 왼쪽은 좌우 반전, 위·아래로 갈 때도 같은 그림(뒷모습 없음).
- 테스트 7종 통과, 결과 `results/hq/veyra-hq-walk-zoom3.gif`, 웹 링크 갱신.

## 5차 (2026-12-11): 모자 쓴 녹색 머리 캐릭터 대기 4프레임 검토
- 입력: 사용자 제공 `input/hat-girl-idle-4f-20261211.png` (2720×1530, sha256 38dcda63…), 외부 AI 생성, 회색 배경·워터마크.
- `../2d-anim-trial/clean_ai_sheet.py --rows 1 --cols 4`: 격자 21.3px로 일정(네이티브 128×72 장면), 캐릭터 약 29×51px.
  워터마크 제거, 배경 제거, 24색, 칸 36×57 발·머리 정렬 → `results/hat-girl/`.
- 프레임 머리 높이: 5, 3, 1, 5px → 원래 순서(1-2-3-4)는 4번째에서 4px 툭 떨어짐. 1-2-3-2 왕복이 부드러움(비교 GIF).
- 게임 미적용(사용자 결정 대기). AI 래스터라 CHAR-PIXEL-02 예외 필요.
- 사용자 지적 "얼굴이 뭉개짐" → 원인: 이 그림은 큰 칸(21.3px)과 그 절반 칸(10.6px)이 섞여 있음(눈·입·속눈썹은 절반 칸).
  큰 칸에 맞추면 눈이 한 덩어리가 됨. v1(큰 칸, 24색)은 `v1-grid21-*`로 보존, v2는 절반 칸 10.6px·48색으로 다시 정리
  (캐릭터 약 59×106px, 칸 67×113) → `v2-halfgrid-*`. 원본과 나란히 비교한 그림 포함. `native_scene.py`에 `--pitch` 추가.

## 6차 (2026-12-11): 주인공을 모자 캐릭터(v2)로 교체 + 걷기
- 대기: 사용자 시트 프레임 1-2-3-2 왕복, 220ms. 화면 1px = 캐릭터 1px(절반 칸 스프라이트라 배경보다 픽셀이 작음,
  `HERO_ZOOM`). 키 약 100 화면 px(이전 캐릭터 약 74).
- 걷기: `make_walk.py --scale 2 --hip 0.78`(코트 아래부터 다리, 오프셋 2배) 6프레임 110ms. 왼쪽은 좌우 반전.
- 이전 캐릭터 파일은 `git` 기록(add28eb)에 보존. 테스트 7종 통과, 웹 링크 갱신(v4). 결과 `results/hat-girl/v2-in-game-*`.
