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
