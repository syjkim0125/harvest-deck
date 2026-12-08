# DEV-021 — 본문 글자 C안 · 소수 배율 번짐 · 세력 시작값 (2026-12-08)

사용자 "다 추천대로 가고 해적은 경계로 두자" (2026-12-08). 검토 페이지(비공개): [픽셀 글자 밀도 비교](https://claude.ai/artifact/1zP4Uk7grC2FWRQLfYNcpq) · [세력 시작 관계 제안](https://claude.ai/artifact/JwQRZeq5tJifREVe4ZESrP).

## 계기
사용자: "픽셀이 너무 자글자글하게 깨지는 것 같은데.. '프로바블리 스톨른'도 저런 형태야?", "우호관계나 이런게 너무 극단적으로 시작되는 것 같아 … 대부분은 중립 선에서 나중에 유저가 선택하는 방향".

## 1. 본문 글자 (C안)
- Probably Stolen Steam 스크린샷(1920×1080) 확대 측정: 장면·아이콘은 픽셀(아트 한 칸 ≈ 화면 3–4px), 대사·설명 본문은 부드러운 일반 글꼴, 짧은 제목·표지판만 픽셀풍 글꼴. 스크린샷은 RIGHTS_RESTRICTED라 저장소에 넣지 않음.
- 우리 원인: 한글 본문까지 Galmuri 11px 비트맵을 k=4로 키워 획이 계단으로 보임.
- 시안 [text-density/](text-density/) (`mock.py`로 동일 PNG 재생성 확인): A 지금(k=4 Galmuri) · B 촘촘한 픽셀(k=3) · **C 픽셀 테두리 + 부드러운 본문(승인)**.
- PIXEL-ART-01(DS-06) "화면별 스타일 혼용은 실제 비교 후 승인" → 이 비교와 사용자 승인으로 질문 화면의 대사·답 본문만 혼용 허용. 제목·키·전광판·등록부는 Galmuri 그대로.
- 구현: `PixelStage.overlay`가 화면 해상도로 Noto Sans KR Medium(오프닝 글꼴 재사용) 본문을 그린다. 크기는 원본 픽셀 10(긴 답은 9) × k.

## 2. 소수 배율 번짐 (기술 버그)
- Godot 웹 내보내기는 캔버스를 `floor(innerWidth×DPR)`px로 만들고 CSS 너비를 `floor(그 값/DPR)`px로 내린다 → 412×915 DPR 2.625에서 1081px 그림을 1078.9 기기 픽셀에 눌러 그림. 게다가 Chromium은 소수 배율(2.625·2.75·3.5)에서 크기가 맞아도 부드럽게 다시 그린다.
- 수정: `game/export_presets.cfg` `html/head_include`가 CSS 크기를 정확히 `캔버스 픽셀/DPR`로 맞추고 `image-rendering: pixelated`.
- 근거: [수정 전 DPR 2.625](text-density/dpr2.625-before.png)(가장자리 회색 띠, 질문 화면 25,710/162,000 칸 불균일) vs [DPR 3](text-density/dpr3-reference.png). 수정 후 실제 화면처럼 기기 픽셀이 정수인 크기(408×912@2.625, 392×872@2.75)에서 어긋난 칸 0. 에뮬레이터가 1081.5px처럼 소수 픽셀 화면을 만들면 페이지 전체가 다시 그려져 남는 오차가 있으나 실제 화면에서는 생기지 않음([dpr-emulation-check.cjs](text-density/dpr-emulation-check.cjs)).
- 벽 얼룩 점(1px)을 약 1/4로 줄임(폰에서 잡음으로 보임).

## 3. 세력 시작값
- 참고 8개 게임(Elite Dangerous, Starsector, X4, RimWorld, Kenshi, Bannerlord, Star Traders: Frontiers, Fallout: New Vegas): 기본은 중립, 처음부터 적대는 해적류뿐. 출처는 [faction-start-page.html](faction-start-page.html).
- 척도 −100…+100, 표시는 DEV-018 다섯 칸 그대로: 적대 ≤ −60 · 경계 −59…−20 · 중립 −19…+19 · 호의 +20…+59 · 우호 ≥ +60. 사다리 위 세로 눈금이 정확한 값을 보여 줌.
- 출신: 정비창 Vela +10 · 개척민 Outriders +10 · 피난민 Ashline +10 / Helion −10 · 고아원 Choir +10 · 내부 출신 두 개: 퇴역 정부군 Helion +30 / Ashline −10, 해적선 잡일꾼 Corsairs +30 / Helion −15.
- 해적(Corsairs)은 다른 모든 출신에게 −20(경계)에서 시작.
- 방향 선택(예: Starsector식 세력 계약)은 이후 단계.

## 구현 캡처
[impl/](impl/): 390×844 DPR3 질문·등록부, 408×912 DPR2.625 질문, `results.json`(6개 화면 크기 모두 픽셀 칸 어긋남 0, 본문 영역은 따로 셈).
