# CHAR-PIXEL-02 — 작업별 QA 기록 양식

## 증거 기반 실행 검토 필수
[CHAR-VISUAL-QA-01](CHARACTER_VISUAL_REVIEW_PROTOCOL.md) 및 [JSON 기록](character-review/review-template.json)과 함께 사용. 각 Gate의 실제 관찰·증거 경로/해시·자체/독립 검토·수정 전후·명시적 사용자 승인 기록. 형식 검사 PASS와 시각 승인 별도.

[규범](NATIVE_PIXEL_CHARACTER_STANDARD.md) · [출처](PIXEL_RESEARCH_SOURCES.md). 대상 문서에 복사, 실제 값만 기입. 미실행 NOT_RUN/해당 없음 이유, 사용자 승인과 기술 검증 별도.
## Preflight
- 작업 ID / Git revision / 실제 읽은 파일:
- 대상·역할·용도·정확한 승인 원화/SD·최신 피드백:
- 유지/단순화/생략 특징 / 가설 A/B/C / 적용 규범 ID:
- native canvas/실제 캐릭터 높이/표시 높이/피벗/배경/palette/frame count:
- DEV 범위/현재 Gate/제외 범위:
- 승인 pixel map 진실원본/편집·재현 방법/이전 실패 보존:
## Gate
| Gate | 증거 경로 | 기술 PASS/FAIL/NOT_RUN | 사용자 ACCEPTED/REJECTED/PENDING | 다음 진행/이유 |
|---|---|---|---|---|
| A silhouette | | | | |
| B flat | | | | |
| C face | | | | |
| D hair | | | | |
| E shading/static | | | | |
| F expressions | | | | |
| G keys | | | | |
| H animation | | | | |
| I parts | | | | |
| J runtime | | | | |
실패 중단. A–E 승인 전 F–I 금지. J 별도 DEV 승인.
## 비교 10항목 (p.11)
| 항목 | 평가 | 결과/증거 |
|---|---|---|
| Identity | 블라인드 1–5 | |
| Face appeal | 1–5 | |
| Silhouette | pass/fail + 1–5 | |
| Expression | 무자막 정답률 | |
| Hair | 정답률 | |
| Gear | 1–5 | |
| Noise | issue count + 사람 판정 | |
| Background | 1–5 | |
| Motion | pass/fail + frame review | |
| On-model | 1–5 | |
평가자/표시 조건/후보별 기록. 색 수/orphan count 경고 지표.
## 최종 21문항 (p.13)
- [ ] 검정 실루엣 캐릭터/방향 판독
- [ ] 확대 없이 자연스러운 얼굴
- [ ] SD와 동일 인물
- [ ] 눈/눈썹/입 픽셀 역할 설명
- [ ] 의미 없는 isolated pixel 없음
- [ ] outline/음영 banding 없음
- [ ] 헤어가 hairstyle로 읽힘
- [ ] 고글이 눈과 경쟁하지 않음
- [ ] 스카프/장비 silhouette 도움
- [ ] grayscale 머리/피부/옷/장비 분리
- [ ] neutral 외 표정 무자막 판독
- [ ] walk contact/down/passing/up (생물 해당 gait)
- [ ] 지지발 미끄럼 없음
- [ ] 팔/손/도구 arc · [동료가 있는 작업 장면 예시](PIXEL_RESEARCH_SOURCES.md#moreum-companion)
- [ ] anticipation/impact 행동 설명
- [ ] secondary motion 시간차 · [소리를 듣고 돌아보는 필드 연기 예시](PIXEL_RESEARCH_SOURCES.md#artis-impact)
- [ ] 방향 바뀌어도 동일 캐릭터
- [ ] 파츠 교체 후 silhouette/topology 유지 · [코스튬 비교 예시](PIXEL_RESEARCH_SOURCES.md#moreum-costume)
- [ ] 밝은/어두운/일몰/복잡한 배경 판독 · [군중 속 행동 예시](PIXEL_RESEARCH_SOURCES.md#moreum-camp)
- [ ] 모바일 실제 크기 매력
- [ ] PC 정수 확대 픽셀 균일
## 증거/보존
native 1×/equal-height/검정 silhouette/flat/grayscale/고글 off/on/face A/B/정수 확대/표정/키포즈/ground+root overlay/on-model overlay/onion skin/실제 게임 카메라·UI·기기·이동: 경로/결과.
원본/승인·거절 시안/PNG/JSON/코드/레이어/manifest/프리뷰/해시/재현 환경/RGBA/byte hash/권리·출처: 실제 경로.
불일치 시 승인 진실원본 판정 전 덮어쓰기 금지. 얼굴 매력/동일성/실루엣/실제 크기 가독성 실패 시 파츠/모션 금지. 미실행 Godot/CI/배포 NOT_RUN. 다음 Gate/재개 위치/실패 원인/사용자 결정 기록.
