# DEV-025 2단계 · 점원 머리 넘기기 키포즈 정지 3장 (v6 사용자 승인)

2026-12-08 · revision 6d8a364 · 대상: 동료 화면(참고 그림 3) 왼쪽 점원 · 게임 미적용

## 범위와 예외
- 이 점원은 사용자가 준 생성 AI 참고 그림 3에 들어 있는 인물입니다. DEV-023에서 사용자가 PIXEL-ART-01 예외로 임시 화면 사용을 허용했고("1번 예외 허용", 3·4번 확장), DEV-025 계획 페이지("2단계는 정지 그림 3장 먼저")에 사용자가 "추천대로 가자"라고 답했습니다.
- 그래서 CHAR-PIXEL-02의 네이티브 캐릭터가 아니며 Gate A–F 승인이 없습니다. 이번 작업은 Gate G(키포즈)에 해당하는 정지 그림만 만들었습니다. [review.json](review.json)을 구조 검사기에 넣으면 preflight·archive·review 모두 "missing prior user approval: A–F"로 실패합니다. 이 실패는 위 예외 때문이며, 검사를 통과했다고 기록하지 않습니다.
- 애니메이션(H), 게임 적용(J)은 하지 않았습니다. 사용자 승인 전까지 진행하지 않습니다.

## 실제로 읽은 문서
AGENTS.md, CHARACTER_VISUAL_REVIEW_PROTOCOL, CHARACTER_DESIGN_GUIDELINES, NATIVE_PIXEL_CHARACTER_STANDARD, PIXEL_RESEARCH_SOURCES(출처표·MOREUM 장면 절), CHARACTER_PIXEL_QA_TEMPLATE, CHARACTER_PRODUCTION_FLOW, PIXEL_BY_CODE, PIXEL_FACE_READABILITY, DS-05, DS-07, ART_ASSET_PIPELINE(1~4절), VISUAL_ARCHIVE_POLICY, VISUAL_ARCHIVE_INDEX, development/SESSION_RESUME(머리말·DEV-025 절). 연구 원문 PDF와 MOREUM 영상은 이번에 다시 열지 않았습니다(미확인).
적용 규칙: M01, M06, M07, M12, M13, M15, S07, S08, S10.

## 원본
- 참고 그림 3: `docs/design-system/visuals/bg-direction/refs/ref3.png` sha256 d8da6d98…a3da
- 게임 마스터: `game/art/ref-screens/companion.webp` sha256 183d805b…874b
- 작업 기준: 마스터를 게임 `fit()`과 같이 세로 427로 Lanczos 축소한 그림([make_source.py](make_source.py)). 점원 부분만 [source_crop.png](source_crop.png)로 보관합니다.

## 세 장
| 장 | 내용 |
|---|---|
| 1 시작 | 원래 그림 그대로(턱을 괸 자세) |
| 2 귀 뒤 | 같은 손이 머리 옆(오른쪽 관자놀이)으로 올라감. 손목 밴드와 팔뚝이 따라 올라가고 팔꿈치는 탁자에서 떠 가슴 앞에 옴. 드러난 턱과 목은 다시 칠함 |
| 3 끝 | 다시 턱을 굄. 뺨 옆으로 삐져나온 잔머리 한 가닥이 사라짐(넘겨짐). 먼 쪽 귀는 3/4 각도라 보이지 않음 |

[실제 크기 근사 3배](v6/board_x3.png) · [확대](v6/board_zoom.png) · [1배](v6/board_1x.png) · 장별 잘라낸 그림 v6/still1~3_crop.png

## 제작 방법과 시안 이력 (모두 보존)
| 시안 | 방법 | 결과 |
|---|---|---|
| v1 | 팔뚝·손·몸을 새로 찍음 ([paint_v1.py](paint_v1.py)) | 자체 판정 실패: 몸이 단색 판, 팔이 길고 납작한 막대, 손가락이 창살처럼 보임 |
| 격자 시험 | 그림 자체 격자(가로 5.545, 세로 5.695 px)로 다시 표본 ([grid_probe.py](grid_probe.py)) | 폐기: 얼굴이 10칸 남짓으로 뭉개짐. 그림이 균일한 격자가 아님 |
| v2 | 방법 변경: 그녀 자신의 손·밴드·팔뚝 픽셀을 위로 29, 행별로 +10→+6 옮김(회전·재표본 없음), 드러난 몸은 옷 질감을 옮김 | 자세는 읽힘. 손 위에 찍은 머리카락이 작은 얼굴처럼 보임, 쿠션의 주황 점이 섞임 |
| v3 | 머리카락 제거, 채움 출처 조정 | 주황 점 1개 남음 |
| v4 | 팔 영역 축소, 목을 두 색 평면으로 | 목이 자줏빛 사각 판처럼 보임 |
| v5 | 목을 어두운 한 색으로 | 여전히 판 |
| v6 | 목을 그녀 자신의 턱 밑 그림자를 좌우로 뒤집어 채움 | 현재 후보 |

[paint_v6.py](paint_v6.py)는 source에서 세 장을 바이트 동일하게 다시 만듭니다(이 세션에서 cmp 확인).

## 자체 검토 (SELF, 독립 검토 없음)
- 3배 확대에서 2번은 "손을 머리 옆으로 올렸다"로 읽힙니다. 손이 주먹 모양이라 "머리를 넘긴다"보다 "머리를 받치거나 긁는다"로 보일 수도 있습니다. 손가락을 편 손으로 바꾸려면 손을 새로 찍어야 하며, v1에서 새로 찍은 부분이 그림 질감과 어긋났습니다.
- 남은 결함: 손 위쪽 왼편 4픽셀 수직 절단선(x150, y171–174), 팔뚝 아래 옷 질감 오른쪽 끝의 곧은 경계(x158–160), 3번 변화가 매우 작음.
- 기술: 재생성 일치 PASS. 다른 화면 크기(세로 427 외)에서의 모습, 실제 게임·폰 확인은 NOT_RUN. 게임에 넣을 때는 마스터 공간에 패치를 두고 함께 축소하는 방식이 필요할 것으로 보입니다(미결).

## 사용자 결정
2026-12-08 사용자: "일단 이 3장을 그대로 승인할게 나중에 필요하면 피드백 줄게". v6 세 장(board_zoom sha256 4002bb29…a165)을 키포즈로 승인(ACCEPTED). 위 남은 결함은 승인 당시 그대로이며, 필요하면 사용자 피드백으로 고친다. 움직임(H)과 게임 적용은 아직 하지 않았고 따로 진행한다. 검사기 advance는 Gate A–F 승인이 없어 여전히 실패한다(참고 그림 예외).
