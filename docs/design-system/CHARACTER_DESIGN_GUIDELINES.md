# CHAR-DESIGN-GATE-01 — 캐릭터 디자인 필수 진입점

## 현행 필수 실행 검증 — CHAR-VISUAL-QA-01
[실제 조형 검증 규칙](CHARACTER_VISUAL_REVIEW_PROTOCOL.md) 및 [증거 기록 JSON](character-review/review-template.json) 필수 확인. 기준점/비례/외곽선/실제 크기 비교와 수정 전후 증거, 시각 실패 차단, 명시적 승인 전 다음 Gate 금지. V07도 시각 불합격(HUMAN_REJECTED), V04 승인 유지. 다음 새 Gate A는 [CHAR-01](starter/CHAR-01.md)에서 최신 상태 확인. 기존 연구 및 DEV 게이트 유지.

2026-12-03 · RESEARCH_INTEGRATED · SOURCE_ARCHIVE_VERIFIED
사용자 제공 MD 및 15쪽 PDF 본문 교차 확인, [CHAR-PIXEL-02 규범](NATIVE_PIXEL_CHARACTER_STANDARD.md) · [출처/페이지 매핑](PIXEL_RESEARCH_SOURCES.md) · [작업별 QA](CHARACTER_PIXEL_QA_TEMPLATE.md) 편입. [원본 및 참고 이미지 아카이브](PIXEL_RESEARCH_ARCHIVE.md) 재다운로드 바이트/SHA-256 일치; 외부 삽화는 내부 참고용 Library 보존, 공개 재호스팅 없음. 외부 링크 전문 재검증 및 MOREUM 연속 프레임 미확인. GDD/CR01/DS/DEV 게이트 유지.
## 새 세션 MUST
1. [AGENTS.md](../../AGENTS.md), [개발 재개](../development/SESSION_RESUME.md), [디자인 시스템](DESIGN_SYSTEM.md), [통합 실행](DESIGN_SYSTEM_V1_EXECUTION.md).
2. 이 문서, [CHAR-PIXEL-02](NATIVE_PIXEL_CHARACTER_STANDARD.md), [출처](PIXEL_RESEARCH_SOURCES.md), [QA](CHARACTER_PIXEL_QA_TEMPLATE.md).
3. [제작 Flow](CHARACTER_PRODUCTION_FLOW.md), [DS05](DS-05.md), [DS07](DS-07.md), [PIXEL-ART-01](PIXEL_BY_CODE.md), [얼굴과 착용 장비 사례](PIXEL_FACE_READABILITY.md) (눈 주위 장비가 있는 대상), [에셋 표준](../development/ART_ASSET_PIPELINE.md).
4. [시각 보존](VISUAL_ARCHIVE_POLICY.md), [시각 인덱스](VISUAL_ARCHIVE_INDEX.md), 정확한 승인 원본 및 최신 피드백. 캡틴 [CHAR-01](starter/CHAR-01.md), [승인 SD](starter/CHAR-01-SD-v1.md), [V05](starter/char01-sd-native/README.md), [V06](starter/char01-v06/README.md).
5. 실제 읽은 revision/파일/규범 ID/근거/미확인 항목/현재 Gate 기록. 미열람을 완료라고 표시 금지.
## 현행
pixel-map-first, code-reproduced. 승인 native pixel map 진실원본, 코드/JSON 결정론적 재현. Gate A–E 정지 승인 후 F 표정→G 키포즈→H 애니메이션→I 파츠→J 런타임. 실패 중단. 15 MUST/10 SHOULD/5 MAY, 21문항 QA. A/B/C 구분, 해상도/색 수/등신/프레임 수 미확정. 비픽셀 원화/역할별 SD/DS05/07 기존 승인 유지.
V04 SD 승인 유지, V03/V05 최종 시각 승인 없음, V06 HUMAN_REJECTED (시각), 기술 PASS 별도. V06 덮어쓰기 금지, 진단 가설. 다음 남주 한 명/한 방향/한 포즈 Gate A부터. STEP03 잠금 유지. 실제 게임/기기/CI/배포 NOT_RUN.
## 재개 문구
VOID CARAVAN 캐릭터 디자인을 이어서 진행해. syjkim0125/harvest-deck main의 AGENTS.md와 docs/design-system/CHARACTER_DESIGN_GUIDELINES.md 및 연결된 CHAR-PIXEL-02/출처/QA를 실제 읽고 승인 원본·최신 피드백·DEV 게이트 확인. pixel-map-first, code-reproduced 및 Gate A–J 적용, revision/규범 ID/검증 결과 기록. 모든 시안/원본/코드 보존.
