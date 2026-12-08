# c2 렌(Wren, 가칭) — Gate A V9 진행 지시 / Gate B 시험 B-V2 (자체 불합격, 사용자 판단 대기)

## Gate B 시험 (2026-12-08)
사용자: "뭔가 제대로 안찍힐 것 같은데... 그냥 차라리 내가 준 레퍼런스 이미지처럼 다른 곳에서 그려오면 그거 그대러 픽셀로 찍어주는게 나아? 픽셀 스킬 써도 이렇게 찍히는 거야? 한 번 실제로 만들어서 보여줘봐. V9 게이트 B로". 이 발언을 V9로 Gate B에 가라는 명시 지시로 보고, [Gate A 기록](review-gate-a-v9.json)에 ACCEPTED로 남겼다. 사용자가 품질 자체에는 의문을 표했다는 메모도 함께 적었다.
- [B-V1](boards/board-b-v1.png): 얼굴 살색 면이 너무 커서 달걀처럼 보이고, 고글은 거대한 주황 바이저, 끈은 머리를 꿰뚫은 막대처럼 보임.
- [B-V2](boards/board-b-v2.png) ([맵](wren-b-v2.txt), [팔레트](palette-b2.json), [native](native/wren-b-v2.png), [기록](review-gate-b-v2.json)): 앞머리를 내리고, 렌즈를 작은 구멍으로 줄이고, 털 깃·소매 끝·밑창을 추가함. 실루엣은 V9와 같음. **자체 판정 FAIL**: 회색조에서 머리·얼굴·스카프가 한 덩어리로 합쳐지고, 얼굴은 빈 달걀, 몸은 평평한 상자라 원화의 매력이 없음. validate-review의 review 단계도 value_separation·identity 미통과로 막힘. 불합격 초안으로 보존.
- [자동 변환 비교](boards/compare-auto-vs-hand.png) ([스크립트](experiments/auto_pixelize_preview.py), [미리보기](experiments/auto-preview-chibi-48.png)): 원화 SD 꼬마를 자동으로 축소하고 16색으로 줄인 것. **PIXEL-ART-01·M01·M12상 원본이 아닌 비교용 미리보기.** 노이즈가 많고 지저분하지만 손으로 찍은 B-V2보다 렌처럼 보인다.
- 한계 보고(프로토콜 §3.4): 이 세션의 제작 방식은 편집기 없이 텍스트 격자에 픽셀을 놓고, 렌더한 뒤에야 결과를 보는 방식이다. 이 방식으로는 선장 V05–V07, 렌 A 9회, B 2회 동안 매력적인 작은 얼굴과 덩어리를 만들지 못했다. 같은 방법을 반복하지 않고, 제작 방식 변경은 사용자 결정으로 넘긴다.

## 이전 기록

## 최신: 사용자 스타일 레퍼런스 → 쿼터뷰로 재설계 (2026-12-08)
V5를 보낸 뒤 사용자 발언: "내가 레퍼런스로 줄 이미지들을 줄게. 앞의 2개 이미지같은 스타일이 좋고, 3번 째 gif인지 저게 행성탐사할 때의 내가 생각한 쿼터뷰(?)랑 원하는 픽셀 느낌이야". V5에 대한 명시적 승인·불합격 문구는 없었다. 그래서 V5는 **PENDING으로 보존**하고, 비례와 카메라가 레퍼런스와 맞지 않아 대체 후보 V9를 만들었다.

| 사용자 레퍼런스 | 크기 / SHA-256 | 직접 재서 본 것 (눈 측정, 추정 포함) | 보존 |
|---|---|---|---|
| IMG_6726.jpeg (안개 낀 들판, 초록 머리·빨간 스카프 인물 등 3명) | 2069×1167, `0bff0ffd6e35a684…28119d1e` | 옆모습. 화면 약 6 px가 아트 1 px. 인물 키 약 40 px, 약 4등신. 얼굴 디테일이 거의 없고 차분한 색과 대기감 | 출처 미확인(제3자 게임 화면으로 추정), RIGHTS_RESTRICTED: 공개 레포 미보관 |
| IMG_6725.jpeg (붉은 조명 실내, 군중) | 1966×1179, `db413d932d2cd591…0c38a756` | 같은 작품으로 보이는 옆모습 장면. 비슷한 키·등신, 군중 속에서도 자세로 인물 구분 | 같음 |
| IMG_6684.gif (외계 숲 쿼터뷰 탐사, 30프레임) | 640×360, `718e76f09ca3ac94…df4733f04a` | 위에서 내려다본 쿼터뷰. 인물 키 약 50 px, 약 2.8등신(머리 36%·가랑이 70%). 격자가 불규칙해 원 격자는 미확인. **행성 탐사 카메라 기준** | 같음 (비율 숫자만 [style-ratios-ref3.json](style-ratios-ref3.json)) |

**V9 (쿼터뷰, 아래 오른쪽을 보는 3/4, 36×52 캔버스, 키 48 px)**: [native](native/wren-a-v9.png) · [board](boards/board-v9.png) · [V6→V9 전후](boards/history-v6-v9.png) · [맵](wren-a-v9.txt) · [JSON](pixel-map-v9.json) · [검토 기록](review-gate-a-v9.json). 검증: 맵과 PNG 일치, 재렌더 바이트 동일, 한 덩어리 834 px, 끝점 0. validate-review는 preflight/review에서 STRUCTURE_PASS, advance는 사용자 승인이 없어 실패(정상).

| 버전 | 한 문장 결함 → 수정 |
|---|---|
| v6 | 비례선은 레퍼런스와 맞지만 머리가 가는 가시 폭발, 어깨가 평평한 T자, 다리가 장대 같음 |
| v7 | 머리를 큰 덩어리 몇 개로, 바지를 부풀림. 무릎이 꺾여 보이는 결함이 생김 |
| v8 | 배낭과 어깨 사이 노치, 무릎 꺾임 제거 |
| **v9** | 가까운 소매를 부풀리고 자락을 약간 퍼지게 해 쿼터뷰 회전감 추가 → **PASS 후보** |

알려진 약점: 몸통이 아직 정면에 가깝고 회전감이 약하다. 고글은 둥근 돔으로만, 스카프는 실루엣에서 거의 안 보여서 Gate B 색에서 확인해야 한다. 다리 기둥이 단순하다.
보드의 레퍼런스 칸에는 레포에 렌 원화만 넣었다. 사용자 GIF를 같이 넣은 비교본은 사용자에게만 보냈고 레포에는 없다.

---
## 이전 후보 기록 (V5, 옆 3/4·원화 SD 꼬마 비례)

2026-12-08 · DEV-024 동료 픽셀 제작 세션 · 기준 revision `283d2cb23007aeda4641d8fed3fb382a14e90f22` · 작업 브랜치 `claude/companion-wren-gate-a`.
범위: **렌 한 명 · 3/4 오른쪽 한 방향 · 서 있는 한 포즈 · 검정 실루엣(Gate A)만.** 이름·직업·능력치·카드는 기획 세션 소관이라 이 기록에서 정하지 않는다. 게임 코드·STEP 게이트·첫 동료 카드 화면은 건드리지 않았다. 런타임 반영은 별도 DEV 승인.

V5 상태: GATE_A_CANDIDATE / TECHNICAL_PASS / SELF_REVIEW_PASS / HUMAN_PENDING(명시 판정 없음, 사용자 레퍼런스로 방향 전환되어 V9로 대체 후보 제시). B–J NOT_RUN. 사용자 승인 전에는 Gate B 이후, 다른 동료, 파츠, 애니메이션으로 진행하지 않는다.

![WREN-A-V5 비교 보드](boards/board-v5.png)
![V1→V5 전후 비교](boards/history-v1-v5.png)

## Preflight (CHAR-PIXEL-02 QA 양식)
- **실제 읽은 파일**: [review-gate-a.json](review-gate-a.json)의 `read_files` 목록 전부(AGENTS, 개발·기획 재개, 실행 계약, DS·DS v1 실행, ART_DIRECTION, CHAR-DESIGN-GATE-01, CHAR-PIXEL-02, 제작 Flow, QA 양식, CHAR-VISUAL-QA-01, 출처·아카이브, DS-05, DS-07, PIXEL-ART-01, 얼굴·고글 지침, ART-POLICY-01, 보존 지침·인덱스, CHAR-01, V07 실패 기록, 검증 스크립트, 콘셉트 README, 원화 c2, ref4). 재개·실행 계약·DESIGN_SYSTEM_V1_EXECUTION·ART_DIRECTION·CHAR-01은 캐릭터 관련 절만 읽고 나머지는 훑어봄.
- **못 연 자료**: CHAR-PIXEL-02 원문 MD/PDF와 참고 이미지 4장은 ChatGPT Library에만 있어서 이 컨테이너에서는 열 수 없다. 레포의 요약·매핑 문서(PIXEL_RESEARCH_SOURCES/ARCHIVE)만 읽었다. V07 비교 보드도 Library에만 있어서 열지 않았다.
- **원화**: [c2-scout-wren.png](../../visuals/crew-pet-ship-concepts/refs/c2-scout-wren.png) SHA-256 `ced992d1…2ba581e`(README 기록과 일치). 실제로 열어 확인한 부분은 큰 일러스트, 3면도, 표정 5개, 소품, **하단 SD 꼬마 5개**. 게임 화면 속 임시 렌은 [ref4.png](../../visuals/bg-direction/refs/ref4.png) `d8472519…`에서 확인했다(카드 패널 전신, 약 4.5등신).
- **승인된 SD 없음**: 제작 Flow상 원래는 SD 승인 → 네이티브 순서다. 렌은 승인된 SD가 없어서 원화 시트 안의 SD 꼬마(첫 번째, 서서 오른쪽 3/4)를 SD 대용 기준으로 썼다. 이 원화는 참고 원화이고 승인 디자인은 아니다. 근거는 DEV-024 사용자 지시("픽셀 디자인은 … 바로 진행").
- **유지한 특징**: 뒤·왼쪽으로 뻗친 흰 머리 덩어리, 정수리 바보털, 이마 위 둥근 고글 렌즈 두 개, 큰 배낭, 두꺼운 부츠, 짧은 다리, 약 2.2등신.
- **단순화·생략**: 머리 기울기, 배낭 주머니, 스카프 매듭, 벨트·스트랩, 손가락. 색·얼굴·명암은 이후 Gate에서 다룬다.
- **적용 규범**: M01 M02 M03 M05 M06 M12 M13 M15, S03 S04 S08 S10, O05.
- **캔버스(비교 가설, 고정 아님)**: 40×54, 차지 영역 33×50(x2–35, y2–51), 지면 51행, 피벗 후보 (23,51). 실제 게임 표시 높이는 정하지 않았다.
- **편집 도구**: Aseprite·LibreSprite·Pixelorama가 이 컨테이너에 없다. 그래서 **ASCII 격자(한 글자 = 한 픽셀)** 를 손으로 고치고, 고칠 때마다 8× 격자 보드로 렌더해서 봤다. 편집기를 썼다고 기록하지 않는다.

## 이번에 다르게 한 것 (프로토콜 §3.4)
선장 V05–V07은 도형 함수나 행 스팬으로 찍은 뒤 원화와 비례를 대조하지 않았다. 결과는 둥근 덩어리 머리와 찌그러진 몸통이었다. 이번에 바꾼 방법:
1. 원화를 확대 격자로 놓고 기준점 10개(정수리·고글 아래·눈·턱·어깨·스카프 아래·벨트/손·가랑이·부츠 위·지면)를 **눈으로 읽어** 비율로 바꿨다. 매 반복마다 후보 위에 점선으로 겹쳐서 같은 표시 높이(400 px)로 비교했다.
2. SD 비례는 새로 만들지 않았다. 원화 작가의 SD 꼬마를 비례 출처로 썼다.
3. 한 실루엣을 5번 고쳤다. 매번 결함을 한 문장으로 적었고, 전후 보드를 보존했다.
4. 머리가 한 덩어리로 뭉치지 않게 **뾰족한 머리 갈래와 둥근 고글 렌즈의 대비**를 일부러 만들었다.
5. 음공간(팔 틈, 배낭과 다리 사이, 두 다리 사이, 머리 갈래 사이 노치)을 의도해서 배치했다.
원화를 자동 축소·트레이싱·외곽 추출하지 않았고 AI 래스터도 쓰지 않았다. 보드의 원화 축소본은 보기용일 뿐이다.

## 반복 기록 (자체 검토)
| 버전 | 한 문장 결함 → 수정 |
|---|---|
| [v1](wren-a-v1.txt) | 고글 돔 두 개가 쥐 귀처럼 보임, 머리털이 가로 막대, 몸통·배낭이 한 상자, 팔 틈이 구멍처럼 보임 |
| [v2](wren-a-v2.txt) | 대각선 머리 갈래 3개, 둥근 부츠 앞코, 배낭–다리 틈. 아직 몸통이 상자이고 고글이 머리와 한 돔으로 합쳐짐 |
| [v3](wren-a-v3.txt) | 배낭 윤곽을 둥글게, 손 돌출, 허리 노치, 먼 렌즈 테두리를 오른쪽으로 돌출 |
| [v4](wren-a-v4.txt) | 바보털을 뾰족하게, 두 렌즈 사이 V 노치, 먼 렌즈 아래 오목 노치 |
| **[v5](wren-a-v5.txt)** | 바보털 끝을 붙여 떠 있는 점 제거, 손 끝을 둥글게 → **PASS 후보** |

알려진 약점(숨기지 않음): 검정 단색에서는 **고글이 둥근 돔 두 개와 오른쪽 돌출로만, 스카프는 턱 밑 약간의 퍼짐으로만** 읽힌다. 원화 SD 꼬마를 검게 칠해도 사정은 같을 것으로 보지만, 이것은 추정이고 측정하지 않았다. 고글·스카프 식별은 Gate B 색면에서 확인해야 한다.

## Gate 표
| Gate | 증거 | 기술 | 사용자 | 다음 |
|---|---|---|---|---|
| A silhouette | [native](native/wren-a-v5.png), [board](boards/board-v5.png), [history](boards/history-v1-v5.png), [record](review-gate-a.json) | PASS | PENDING | 사용자 판단 대기 |
| B–I | — | NOT_RUN | — | A 승인 전 금지 |
| J runtime | — | NOT_RUN | — | 별도 DEV 승인 |

## 검증
- `python render.py wren-a-v5.txt out.png` → 40×54 RGBA. alpha는 {0,255}뿐이고 불투명 1110 px, 4-연결 한 덩어리. 디코딩한 PNG가 ASCII 맵과 칸마다 일치하고, 재렌더한 결과가 바이트 동일하다(Pillow 13.0.0, Python 3).
- 끝점(이웃 1개) 픽셀은 머리 갈래 끝 4개(2,13)(6,5)(6,20)(11,2)뿐이고 모두 의도한 것이다. 이 수치는 경고 지표이고 미적 판정이 아니다.
- `node docs/design-system/character-review/validate-review.mjs …/review-gate-a.json preflight|archive|review` → `STRUCTURE_PASS`. `advance` → `explicit user approval required to advance`(정상: 사용자 승인 전). 이 검사는 형식만 보고, 이미지·승인이 진짜인지는 확인하지 않는다.
- 게임 카메라·실기기·독립 리뷰·블라인드 판독: NOT_RUN.

## 파일 (모두 자체 제작, 공개 가능, VISUAL-ARCHIVE-01)
| 파일 | SHA-256 |
|---|---|
| [wren-a-v5.txt](wren-a-v5.txt) 진실원본 픽셀 맵 | `9e702fac…69edb06` |
| [pixel-map-v5.json](pixel-map-v5.json) 같은 맵 JSON | `41895d27…76e295e3` |
| [native/wren-a-v5.png](native/wren-a-v5.png) | `a280b01d…fc72632` |
| [boards/board-v5.png](boards/board-v5.png) | `70de2cd7…63d56f54` |
| [boards/history-v1-v5.png](boards/history-v1-v5.png) | `e03958b1…3bfe51fb0f` |
v1–v4의 맵·native·보드·기준점(lm-v*.json)도 같은 폴더에 보존(불합격 자체 시안). 코드: [render.py](render.py)(맵→PNG만), [board.py](board.py)(비교 보드), [history.py](history.py)(전후 비교). 보드 재생성 명령: `python board.py ../../visuals/crew-pet-ship-concepts/refs/c2-scout-wren.png wren-a-v5.txt lm-v5.json out.png`.

## 사용자에게 묻는 것
1. V5 실루엣이 렌으로 읽히는가 → Gate A 승인 / 수정 / 불합격.
2. 비례 기준: 원화 SD 꼬마(약 2.2등신, 이번 후보) vs 게임 화면 ref4의 카드 속 렌(약 4.5등신). 동료 6명이 같은 비례 체계를 써야 하므로 렌에서 정하는 것을 권장.
3. 해상도: 50 px 키는 가설. 필요하면 다른 키(예: 36–40 px)로 독립 조형해서 비교 가능.

## 기획 세션 전달 사항 (DEV-025, 2026-12-08, 기획 브랜치 README에서 원문 확인)
픽셀 색 "섞기": 동료 6명(렌 포함)은 따뜻한 쪽(동료 시트·양피지 세트) 팔레트. Gate B 이후 적용할 입력이며 Gate A 실루엣에는 영향 없음. c1 가칭 리코(Riko). 펫·함선은 이 세션 범위 밖(미착수 유지).
