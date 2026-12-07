# STEP 01 — 타이틀 04: 사용자 제공 시안 적용 (2026-12-07)
- 요청: 사용자가 모바일·PC 타이틀 시안 2장을 주고 "이대로 똑같이 만들어줘"라고 했다. 메뉴 글자가 박힌 시안 대신 글자를 지운 배경 2장(세로·가로)을 다시 받았다. 제미나이가 오른쪽 아래 표시를 지워주지 못한다고 해서 사용자가 Claude에게 표시 제거를 요청했다.
- 상태: IMPLEMENTATION_CANDIDATE. main 병합·공개 배포 후 사용자 실제 플레이 수용 전. 이전 wallpaper 03(`art-source/title03-source.webp`)과 B-3 그림은 레포에 그대로 보존한다(export에서만 제외).

## 출처 기록 (ART-POLICY-01)
| 판 | 사용자 제공 원본 PNG sha256 | 크기 | 레포 원본(무손실, 표시 남음) | 게임용(표시 제거) |
|---|---|---|---|---|
| 세로 | 559c8aedb32aa7a82c7fd5b89888e11067951a8e3e36989f36fb61cafea8a96d | 1536×2752 | `game/art-source/title04-portrait-source.webp` be3f9d06… | `title04-portrait-clean.webp` 11f5e300… |
| 가로 | 82fd1348d3b6766d03bbcc668f48b948ea34847518adbf75816f4dd7041526cd | 2752×1536 | `game/art-source/title04-landscape-source.webp` 1c4b6ea0… | `title04-landscape-clean.webp` 31668a17… |

- 생성 도구: Google Gemini(사용자 생성). 생성 날짜·프롬프트·생성 ID는 받지 못함(미기록). 메뉴 글자 제거도 사용자가 Gemini로 수행.
- 보이는 표시 제거: `game/tools/clean_title04_mark.py`. 흰 별 표시(약 50% 투명)의 알파를 세로판에서 측정해 합성을 역산하고, 1–2px 테두리만 inpaint. 두 번 실행해 같은 결과(결정적)를 확인. 이미지에 들어 있는 비가시 표식(SynthID)은 건드리지 않았고 남아 있다. 이 그림은 AI 생성 그림이다.
- 파생본: `tools/build_title_hq.py`가 clean 원본에서 방향별로 비율 맞춤 crop 후 Lanczos(축소 시 약한 unsharp) → 무손실 WebP 세로 1080×1920·1440×2560, 가로 1920×1080·2560×1440·3840×2160. 해시는 빌드 시 `title-hq/manifest.json`에 기록. PCK 기본판: `art/title/title04-portrait.webp` 768×1376, `title04-landscape.webp` 1440×804.

## 화면
- 가로·세로를 화면 비율(1.12 기준)로 골라 cover로 채운다. 세로판은 길쭉한 폰에서 좌우가 잘리므로 왼쪽(여행자·함선)을 더 남긴다(x 기준 0.2). 화면이 판보다 넓으면 위쪽 로고를 지키도록 아래를 더 자른다.
- 메인 메뉴: 시안처럼 상자 없는 글자 줄, 가운데 아래(세로: 마지막 줄 91.3%, 줄 간격 8.3% / 가로: 91%, 10%). 선택 줄에 금색 ✦(반짝임, 동작 줄이기 설정 시 고정). 저장이 있으면 Continue 줄 추가. 메인 화면 하단 "FIRST LIGHT / TITLE PREVIEW" 문구 제거. 설정·확인·복구 화면은 기존 그대로.
- 메뉴 글자는 아직 영어 고정(기존과 같음).
- QA: 웹 QA 모드에서 `data-title-taps`로 메뉴 위치를 보고하고, 웹 테스트는 이 위치를 탭한다.
