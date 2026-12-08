# 동료 6명 라인업 — 같은 칸 크기로 맞추기 (2026-12-08, 사용자 검토 대기)

사용자: "이렇게 한 번에 모아왔어. 픽셀 해상도도 좀 다른 것 같은데... 너가 픽셀 스킬을 이용해서 해상도나 픽셀 크기, 픽셀 스타일을 똑같이 맞춰서 정리해줄래? 필요하면 웹검색 통해서 더 쓸만한 픽셀관련 플러그인 있으면 찾아서 분석하고 적용해도 돼"
원본: [../gemini-src/lineup-g1.png](../gemini-src/lineup-g1.png) 2720×1530, SHA-256 `95a50f180fa26874…` (사용자 Gemini 생성).

## 조사한 도구
웹 검색으로 AI 픽셀 그림 정리 도구를 찾음: proper-pixel-art(KennethJAllen, MIT, PyPI), perfectPixel(harjeb), perfect-pixel(theamusing), Pixel Snapper(Sprite Fusion), fixelart, DeAI PixelKit(Aseprite 확장) 등. 설치·실행은 **proper-pixel-art 2.0.0만** 함(스크래치 venv, 레포에는 넣지 않음). 다른 도구는 미실행.
- 자동 격자 탐지 결과([boards/trial-ppa-autodetect.png](boards/trial-ppa-autodetect.png)): 같은 라인업 안에서도 렌 28×63·리코 26×51, 닥스 47×96·미오 48×101·하루 46×103·세이지 59×103 → **Gemini가 두 가지 픽셀 크기를 섞어 그림**을 확인. `-w` 고정값을 줘도 캐릭터마다 결과 크기가 달라 공통 격자를 강제하는 용도로는 부적합.

## 방법: [normalize_lineup.py](normalize_lineup.py) (자체 작성)
6명 모두 **원본 15 px = 1칸** 하나의 고정 격자로 다시 샘플링 → 같은 픽셀 크기, 키 55–58칸. 칸 색은 가운데 영역의 최빈색. 피부 칸 안에서 눈·입 색이 25% 이상이면 그 색을 남김. 6명 공통 팔레트(거리 30 이내 병합), 외톨이 점 정리, 본체와 떨어진 점 덩어리 제거.
`python normalize_lineup.py ../gemini-src/lineup-g1.png OUT 15 30` → [out-c15d/](out-c15d/) 재실행 바이트 동일 확인.

| 시도 | 결과 | 판정 |
|---|---|---|
| [c15 기본](boards/trial-c15-plain.png) (out-c15, 눈 규칙 이전 코드) | 크기 통일, 색 좋음. 닥스·미오·하루·세이지 눈이 사라짐 | 보존 |
| [c15 어두운 선 우선](boards/trial-c15-darkrule.png) (out-c15c) | 눈은 일부 살지만 머리·옷이 검게 뭉침 | 폐기 |
| **[c15 얼굴 규칙 + 병합 30](boards/lineup-c15d.png) (out-c15d)** | 크기 통일, 미오·하루·닥스 눈 회복, 117색 | **현재 후보** |
| [병합 40](boards/trial-c15-merge40.png) (out-c15e) | 69색, 세이지 얼굴·옷이 뭉개짐 | 보존 |

## 남은 문제 (자체 검토)
- 세이지 얼굴이 아직 흐림. 닥스 눈은 고글 그림자와 붙어 보임.
- 리코·하루·미오 옷의 얼룩 노이즈는 원본 그림 자체 문제라 자동 정리로 안 사라짐 → 손으로 다시 칠하거나 다시 생성 필요.
- 117색은 공통 스타일 팔레트라고 보기에는 많음.
- 라인업 속 렌은 앞서 정리한 렌 1(26×55)과 다른 그림.
- 자동 샘플링 결과이며 승인 에셋 아님. 정리 맵을 원본으로 인정하는 예외 범위는 사용자 결정 전.
