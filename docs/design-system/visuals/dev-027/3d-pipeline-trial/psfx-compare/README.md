# PixelSprite FX 비교 (2026-12-09)

사용자: "https://pixelspritefx.com/ 이걸 활용해보려고 했는데..." → "이 세션에서 직접 돌려줘..". 실험 기록, 채택 결정 아님.

## 무엇을 했나
- 같은 3D 모델(v2 캐릭터, 펫, 함선)을 Blender에서 애니메이션 GLB로 내보냄: [glb/](glb/) (`VC_EXPORT=경로`로 `code/build_char_v2.py`, `build_pet.py`, `build_ship.py` 실행; 재질은 팔레트 기본색 Principled). **대각선 얼굴 35도 보정은 우리 렌더 단계에서만 들어가서 GLB에는 없음.**
- https://pixelspritefx.com/3d-to-sprite-generator 를 헤드리스 Chromium(Playwright, SwiftShader WebGL)으로 열어 [run.js](run.js)로 조작: GLB 열기 → 시점 FRONT + 기울기 20도 → 캔버스(캐릭터 48×50, 펫 40×30, 함선 230×110) → FIT → 8방향 → 프레임 8(펫 달리기 6) → 셰이딩/외곽선/색 → SHEET, ROW/DIR, ×1 내보내기. 세션 환경에 pixelspritefx.com 접속 허용을 추가(사용자 승인 프롬프트).
- 광고·분석 스크립트(googlesyndication, googletagmanager 등)는 차단한 상태로 실행. 페이지 three.js(r186)는 사이트 자체 호스팅.

## 사이트에서 확인한 사실 (2026-12-09 페이지·코드 기준)
- 입력 GLB/GLTF/FBX/OBJ, 클립 목록 자동, 시점 FRONT/SIDE/BACK/TOP/3/4(30도)/ISO/2:1 ISO + 기울기·회전 숫자, 크기 8–1024px, 1/4/8방향, 셰이딩 LIT/TOON(2–6단)/FLAT, 외곽선 0/1/2px(색 지정), 색 FULL/STEPS/PALETTE(PICO-8, SWEETIE16, DB16, DB32, ENDESGA32, GAME BOY, GRAYSCALE) + Bayer 디더, 조명 각도·높이, 바닥 그림자, 시트/시트+JSON(Phaser·TexturePacker)/GIF/ZIP/PNG.
- 렌더 방식(app.js): three.js OrthographicCamera, 안티앨리어싱 끔, **스프라이트 해상도 그대로 1샘플 렌더** 후 픽셀 처리(색 조정 → 샤픈 → 색 줄이기/디더 → 외곽선). 우리 방식(4배 렌더 후 4×4 다수결)과 다름.
- FIT은 모델마다 그 모델의 모든 프레임·방향을 캔버스에 맞춤: 한 모델 안에서는 고정, **모델 간 1px 크기(PPM)는 자동으로 같지 않음**. 여기서는 캔버스 크기를 손으로 맞춰 비슷하게 함.
- 3D 패널 팔레트는 위 7종 프리셋만(Pixel Studio에는 .hex/.gpl CUSTOM 팔레트가 있지만 3D 패널 선택지에는 없음, 코드 기준).
- 무료, 계정·워터마크·제한 없음, 파일은 브라우저 밖으로 안 나감(FAQ·개인정보 처리방침 2026-10-23). 광고(AdSense)·분석(GA) 있음. **출력물 상업 이용·소유권에 대한 약관 문서는 사이트에서 찾지 못함**(개인정보 처리방침만, /documentation 404). 사이트 코드는 "All rights reserved", 오픈소스 아님. API/CLI 없음: 자동화는 브라우저 조작뿐(이 run.js처럼).

## 결과
| 비교판 | 내용 |
|---|---|
| [cmp_char_walk_f0.png](cmp_char_walk_f0.png) | 걷기 첫 프레임 8방향: 우리 v2 / PSFX LIT / PSFX TOON 3단+1px / PSFX TOON+ENDESGA32 |
| [cmp_char_jog_f3.png](cmp_char_jog_f3.png) | 달리기 4번째 프레임 8방향: 우리 v2 / PSFX TOON+1px |
| [cmp_pet_f2.png](cmp_pet_f2.png) | 펫 걷기 3번째 프레임 8방향 |
| [cmp_ship.png](cmp_ship.png) | 함선 S/SE/E/NE: 위 우리, 아래 PSFX TOON+1px |
| [ui.png](ui.png) | 기본값(LIT, FIT 48×60) 실행 화면 |

측정(시트 전체): 반투명 픽셀 0(둘 다). 색 수: PSFX LIT 1,465 / TOON 37 / ENDESGA 20, 우리 45. 캐릭터 키: PSFX(48×50 FIT) 42–47px, 우리 45–51px.

## 자체 관찰 (SELF)
- PSFX TOON+1px는 우리 결과와 비슷한 수준으로 깔끔하고, 바깥 외곽선이 일정하며 가는 부분(더듬이)이 잘 남음. 설정만으로 웹에서 바로 나옴.
- LIT은 색이 1,465개로 얼룩짐: 픽셀 아트용으로는 TOON + 외곽선 + 색 줄이기가 필요.
- ENDESGA32 같은 프리셋 팔레트는 재킷이 남색, 배낭이 초록으로 바뀌는 등 원래 색이 바뀜. 프로젝트 팔레트를 3D 패널에서 바로 못 씀.
- 우리 방식에만 있는 것: 부위(재질)별 3단 명암 램프, 부위 경계 안쪽 선, 모델 간 고정 1px 크기, 방향별 얼굴 보정, 렌더 패스 재현성(같은 코드 → 같은 픽셀).
- PSFX에만 있는 것: 설치 없는 웹 UI, ISO/2:1 ISO 카메라, 디더, 바닥 그림자, GIF/JSON 아틀라스, 결과 바로 편집(Pixel Studio).
- 공통 한계: 둘 다 3D 모델 품질(비율·얼굴·의상)을 그대로 따른다. 렌더러를 바꿔도 디자인 문제는 안 고쳐짐.
