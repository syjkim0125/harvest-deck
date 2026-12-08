# DEV-019 — 픽셀 UI · 따뜻한 사이버펑크 (2026-12-08)

사용자 승인 "모두 너 추천대로 가자" (2026-12-08). 검토 페이지(비공개): [선택·프로필 레퍼런스](https://claude.ai/artifact/SnjBoHChn2AatvpMXi5MEN) · [픽셀 사이버펑크 UI 검토](https://claude.ai/artifact/ASw49aeKKxu48qS8ZoA5Jr).

## 승인 내용
- 분위기 D2 따뜻한 사이버펑크 (Probably Stolen 참고: 기기·종이·전광판이 곧 창, 녹·호박·청회색).
- 질문 화면 X1 정거장 모니터, 프로필 X2 종이 등록부.
- 글꼴 Galmuri (OFL 1.1, npm `galmuri@2.40.3`), 비트맵 크기 그대로(11→12px, 9→10px, 7→8px, 14→15px).
- 픽셀 깨짐 방지: 정수 배율 + nearest 필터 필수. 현재 `project.godot`는 `canvas_items` + `expand`, 정수 배율 없음, 기본(linear) 필터라 화면 크기에 따라 픽셀 폭이 달라진다 → [비교](pixel-mock/scale-compare.png).

## 자료
| 파일 | 내용 | 상태 |
|---|---|---|
| [css-mock/index.html](css-mock/index.html), [now-q.png](css-mock/now-q.png), [now-sum.png](css-mock/now-sum.png) | 1차 CSS 시안(사용자 "너무 ai티") + 당시 실제 화면 캡처 | REPO_VERIFIED, 자체 제작, 기각된 1차안 보존 |
| [pixel-mock/](pixel-mock/) `px-question/record/panel(-1x).png`, `draw.py` | 240×427 네이티브 픽셀 시안(2x=480×854), 코드로 재현 | REPO_VERIFIED, 자체 제작. `GALMURI_DIR=… OUT_DIR=… python3 draw.py`로 동일 PNG 재생성 확인 |
| [pixel-mock/review-page.html](pixel-mock/review-page.html) | 2차 검토 페이지 원문 | 페이지가 참조하는 `ps*.jpg`(Probably Stolen 스크린샷)는 저장소에 넣지 않음 → 이미지 깨져 보임 |
| [pixel-mock/scale-compare.png](pixel-mock/scale-compare.png) | 1.54배(비정수) vs 3배(정수) 비교 | REPO_VERIFIED |
| [tool-trials/](tool-trials/) | pixelfx 효과 시트 3종(PNG+Aseprite JSON), sprite-stacking 시험 함선(`views.py` 연구용, 승인된 함선 아님) | 연구, 채택 미승인. 상류 커밋은 [upstream-commits.txt](tool-trials/upstream-commits.txt), 모두 MIT |

## 구현 캡처 (2026-12-08, 구현 후보)
[impl/](impl/): 웹 빌드(Chromium, SwiftShader)에서 `game/tests/web_pixel_stage.mjs`가 찍은 질문·등록부 화면(480×854 DPR1 영어, 360×780 DPR2 한국어), 비교 묶음 `combo.png`(오른쪽은 390×844 DPR3 한국어를 절반 크기로 줄인 것), 검사 결과 `results.json`(모든 원본 픽셀이 k×k 칸으로 고른지 전수 검사: 4/4 화면 크기에서 어긋난 칸 0). 실제 폰 확인 전.

## 외부 자료 (저장소 미보관)
- Probably Stolen Steam 스크린샷 ps01·03·12·15·16·17: https://store.steampowered.com/app/4348910/ — RIGHTS_RESTRICTED / SOURCE_ONLY. 비공개 검토 페이지에서만 사용.
- pixelfx 갤러리의 Patch Pixel 글꼴은 MIT 아님 → 글꼴 들어간 시트는 보관하지 않음.

## 미결
- DS-01(노을·황동·세리프)·D90(회화풍)과의 정리: 사용자 "픽셀아트 형태로 할건데". 일러스트(타이틀·오프닝)까지 픽셀로 바꾸는지는 미결.
- 초상 칸은 비워 둠: 캐릭터 픽셀은 CHAR-VISUAL-QA-01 등 캐릭터 게이트를 따로 거친다. 이 시안은 캐릭터 디자인이 아니다.
