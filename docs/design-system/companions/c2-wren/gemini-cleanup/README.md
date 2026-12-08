# 렌 Gemini 원본(g2) 정수 격자 정리 — WREN-G2-CLEAN (사용자 검토 대기)

2026-12-08. 원본: [../../gemini-src/c2-wren-g2.png](../../gemini-src/c2-wren-g2.png) (사용자 Gemini 생성, SHA-256 `942d4af7…`).
사용자: "렌 2는 정리됏어?" → 정리 수행. **외부 생성 그림을 정리한 맵을 원본으로 인정할지는 아직 사용자 결정 전**(PIXEL-ART-01·M01·M12 예외 범위 미정). 이 결과물은 후보이며 승인 에셋 아님.

| 단계 | 파일 | 내용 |
|---|---|---|
| 1 | [extract_grid.py](extract_grid.py) → wren-g2-raw.png/json | 칸 크기 32 px, 오프셋 (24,24), 각 칸 가운데 색의 중앙값, 테두리부터 배경 제거. 인물 24×49칸 |
| (폐기) | wren-g2-step1.txt | k-means 22색. 흰 머리와 밝은 피부가 섞이고 배낭 올리브가 사라짐 → 사용 안 함 |
| 2 | [wren-g2-step2.txt](wren-g2-step2.txt), [palette-step2.json](palette-step2.json) | 원본 칸 색을 거리 30 이내끼리 묶어 20색으로. 바깥 그림자 칸 제거(R1–R4), 고글 위 끈을 이어 "M"자 홈 제거(H1). 67칸 수정 |
| 3 | [wren-g2-step3.txt](wren-g2-step3.txt) | 재킷·바지(17–38행)의 외톨이 점 12개를 주변 다수 색으로. 외곽선은 그대로 |

결과: [native/wren-g2-clean.png](../native/wren-g2-clean.png) 24×49, 20색, alpha {0,255}. `python render_b.py gemini-cleanup/wren-g2-step3.txt gemini-cleanup/palette-step2.json out.png` 재렌더 바이트 동일. 비교 보드: [boards/cleanup-wren-g2.png](../boards/cleanup-wren-g2.png).
남은 점: 바지 명암이 아직 잘게 흩어져 있음. 왼쪽 눈 위에 머리카락이 겹쳐 있음(원본 그대로). 쿼터뷰라기보다 정면 3/4에 가까움. 실제 게임 카메라·배경 검증 NOT_RUN.

## 렌 1(g1) 정리 — WREN-G1-CLEAN (2026-12-08)
사용자: "근디 이 이미지가 얼굴이 살아있지 않아?" (g1 재전송, SHA-256 동일 `28d4e29f…`). 같은 방식으로 정리: 칸 32 px·오프셋 (24,24) → 거리 30 색 묶음 29색([palette-g1.json](palette-g1.json), [wren-g1-snap.txt](wren-g1-snap.txt)) → 바깥 그림자 C/D 전체와 19행 아래 B 제거, 외톨이 점 제거 298칸([wren-g1-step2.txt](wren-g1-step2.txt)) → 24–51행 외톨이 점 6개 정리 후 잘라냄([wren-g1-step3.txt](wren-g1-step3.txt)).
결과 [native/wren-g1-clean.png](../native/wren-g1-clean.png) 26×55, 재렌더 바이트 동일. 비교 [boards/wren-g1-vs-g2-clean.png](../boards/wren-g1-vs-g2-clean.png). 칸 크기는 g2와 같고(같은 32 px 격자), 키만 6칸 큼.
남은 점: 머리 오른쪽 회색 끝 몇 칸은 그림자인지 머리카락인지 애매해서 남겨 둠. 다리 사이 회색 몇 칸도 남음. 기준 승인·예외 범위는 사용자 결정 전.
