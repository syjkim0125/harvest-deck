# 픽셀 아트 도구 스킬 (DEV-019, 2026-12-08 사용자 "스킬은 저거 3개 다 쓰면 되고", "시작해")

| 스킬 | 상류 | 고정 커밋 | 라이선스 | 이 저장소에서 쓰는 곳 |
|---|---|---|---|---|
| pixelfx | https://github.com/patch-gg/pixelfx | 5294518ce7c72e48b6100a744596e0acf57f2826 | MIT (Patch, Hugo Duprez). 상류 gallery/fonts의 Patch Pixel 글꼴은 MIT 아님 → 쓰지 않음 | 전투 타격·UI 효과 시트 |
| pixelcore | https://github.com/xikhar/pixelcore | d6ed15e496217985402e6ef0f6c37bb6d35d7b42 | MIT (Shikhar) | 조명 있는 배경·모니터 장면 |
| sprite-stacking | https://github.com/danielwh2/sprite-stacking | 9cdad390731c235c1fab6f743f5e1c0d6647e23d | MIT (Daniel White) | 우주 비행 회전 함선 |

- 각 폴더는 상류 `skills/<이름>/`을 그대로 복사하고 LICENSE를 붙였다. pixelcore는 `assets/gallery/`(예시·참고 그림 11MB)를 뺐다: 제3자 그림이 섞일 수 있고 공개 저장소에 그림을 두지 않는 규칙(ART-POLICY-01).
- pixelfx 라이브러리 본체는 `game/tools/fetch-pixel-tools.sh`가 위 고정 커밋으로 `game/tools/vendor/`(git 제외)에 받는다.
- 이 도구로 만든 그림·효과도 게임에 넣기 전 시안 승인을 받는다. 캐릭터 픽셀은 CHAR-VISUAL-QA-01 등 캐릭터 게이트를 따로 거친다. 시험 출력은 [visuals/dev-019/tool-trials](../../docs/design-system/visuals/dev-019/README.md).
