# 외부 AI에 스프라이트 요청할 때 쓰는 사양 (2026-12-10, 연구용)

상태: 요청서 초안. 런타임 채택·DEV 승인 아님. AI가 그린 래스터를 게임 픽셀 원본으로 쓰려면
CHAR-PIXEL-02 M01/M12 예외를 사용자가 따로 결정하고 기록해야 한다.

## 게임에 넣으려면 필요한 것

| 항목 | 요청값 | 이유 |
| --- | --- | --- |
| 방향 | 정면(아래), 뒷면(위), 옆면(오른쪽) 3개. 왼쪽은 게임에서 좌우 반전 | 쿼터뷰·탑뷰 이동에 최소 필요. 대각선 4방향은 2차 |
| 동작 | idle 4, walk 6~8, run 6~8, attack 4~6, hit 2, down 4 프레임 | 이동·전투·펫 교감 최소 세트. 첫 요청은 idle/walk/run만 |
| 칸 크기 | 모든 프레임 같은 크기의 정사각 칸(96×96 권장), 캐릭터 키 약 80px | 프레임 크기가 다르면 게임에서 흔들림 |
| 발 위치 | 모든 프레임에서 발바닥이 칸 안 같은 높이, 몸 중심이 칸 가운데 | 걸을 때 캐릭터가 미끄러지거나 튀지 않게 |
| 배경 | 진짜 투명 PNG. 체크무늬 그림 금지, 그림자 금지 | 체크무늬를 그려 넣는 실패가 가장 흔함 |
| 픽셀 | 안티앨리어싱 없음, 1px 어두운 외곽선, 16~24색 고정 팔레트 | Godot에서 nearest·정수 배율로 선명하게 표시 |
| 시트 배치 | 한 동작·한 방향 = 한 줄, 왼쪽→오른쪽 프레임 순서, 글자·번호 없음 | 자동으로 잘라 SpriteFrames로 넣기 위함 |
| 일관성 | 모든 프레임에서 얼굴·헬멧·머리색·옷 색 동일 | AI 결과에서 가장 자주 무너지는 부분 |

## 받은 뒤 우리가 할 일

AI 이미지는 보통 1024px짜리 "픽셀처럼 보이는" 그림이라 그대로는 못 쓴다. 받은 파일은
1) 실제 픽셀 격자로 다시 맞추기, 2) 팔레트 통일, 3) 칸 크기·발 위치 정렬, 4) 얼굴 바뀐 프레임 골라내기,
5) Godot용 시트로 자르기를 거친다(pixel-roster 파이프라인 재사용). 프레임 사이 얼굴이 크게 다르면 재요청.

## 붙여넣기용 요청문 (영어가 결과가 안정적)

원화 시트를 함께 첨부한다. 1단계로 방향 시트를 먼저 받고 마음에 들면 2단계로 동작을 요청한다.

### 1단계: 3방향 기준 포즈

```
Use the attached character sheet as the exact design reference. Keep the same face, helmet,
hair colours, jacket, and colours.

Make a pixel art sprite of this character in 3 views on one row: FRONT (facing down),
BACK (facing up), SIDE (facing right). Chibi game proportions as in the small figures on the sheet.

Rules:
- Each view in its own 96x96 pixel cell, character about 80 px tall, feet on the same baseline,
  centred horizontally.
- True pixel art on a real pixel grid: no anti-aliasing, no blur, no gradients,
  1 px dark outline, at most 20 colours, same palette in every view.
- Transparent background (real alpha). No checkerboard, no ground shadow, no text, no labels.
- Deliver the image at exact native size (288x96) and also an 8x nearest-neighbour enlarged copy.
```

### 2단계: 동작 시트 (동작마다 따로 요청)

```
Using the approved 3-view sprite above as the exact reference, make a [WALK] animation sprite sheet.

- 3 rows: row 1 FRONT (down), row 2 BACK (up), row 3 SIDE (right).
- [8] frames per row, left to right, forming a seamless loop.
- Every frame is a 96x96 cell with no gaps. The feet touch the same baseline in every frame;
  the body stays centred (animate in place, do not move across the cell).
- Face, helmet, hair and clothes must be identical in every frame; only the pose changes.
- True pixel art: no anti-aliasing, 1 px dark outline, the same palette as the 3-view sprite.
- Transparent background, no checkerboard, no shadow, no text.
- Deliver at native size ([768]x288) and an 8x nearest-neighbour enlarged copy.
```

대괄호 부분만 바꿔서 쓴다.

| 동작 | 프레임 | 시트 크기(3방향) |
| --- | --- | --- |
| IDLE (breathing) | 4 | 384×288 |
| WALK | 8 | 768×288 |
| RUN | 8 | 768×288 |
| ATTACK | 6 | 576×288 |
| HIT | 2 | 192×288 |
| DOWN | 4 | 384×288 |

## 받은 파일 확인 목록

- 배경이 진짜 투명인가(체크무늬를 그려 넣지 않았나)
- 원본 크기가 요청한 크기(예: 768×288)와 정확히 같은가
- 프레임마다 얼굴·헬멧 모양이 같은가
- 발 위치가 프레임마다 같은 높이인가
- 사람 눈으로 봤을 때 원화의 그 캐릭터로 보이는가

파일 이름 예: `pilot-walk-3dir-v1.png`. 원본은 수정하지 말고 `input/`에 그대로 보존한다(VISUAL-ARCHIVE-01).
