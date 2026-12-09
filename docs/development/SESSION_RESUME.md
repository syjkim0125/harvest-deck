# 현재 개발 위치

## 생성형 AI 제작 허용 — DEV-027 (2026-12-09)
생성형 AI(이미지·3D 모델)와 자동 픽셀화/축소로 만든 그림·스프라이트를 게임 에셋 원본으로 허용, 코드 직접 제작도 유지. 캐릭터·생물은 Gate A–J와 단계별 사용자 승인 그대로. 생성 원본·도구·프롬프트/설정·라이선스·후처리 기록, 방법 정직 표기. 제작 방법 허용일 뿐 에셋 채택·3D 런타임·STEP 진행 승인 아님. [결정](DECISION_HISTORY.md) · [PIXEL-ART-01](../design-system/PIXEL_BY_CODE.md).

## DEV-027 3D→픽셀 파이프라인 실험 (2026-12-09)
사용자 요청 실험: 도깨비트 3D 렌더·후처리 엔진 + Mesh2Motion CC0 모캡으로 라인업 3번 캐릭터 걷기·달리기, 펫 걷기·달리기, 스패로우급(courier) 함선을 한 픽셀 크기(PPM 40)로 8방향 렌더. 기술(고정 그리드·팔레트·재현) PASS, 캐릭터 Gate A 시각 FAIL/NOT_RUN, 사용자 판정 대기. 게이트·채택·STEP 진행 아님. [자료·기록](../design-system/visuals/dev-027/3d-pipeline-trial/README.md).

## 캐릭터 디자인 최신 재개 (2026-12-03)
[CHAR-VISUAL-QA-01](../design-system/CHARACTER_VISUAL_REVIEW_PROTOCOL.md) 필수. V07 Gate A 시각 불합격, V04 승인 유지. 새 Gate A는 원화 기준점/비례·외곽선/실제 크기 검증부터. STEP03 잠금 유지, 게임 개발 상태 변경 없음.


## 2026-12-03 현행 캐릭터 픽셀 기준
[CHAR-PIXEL-02](../design-system/NATIVE_PIXEL_CHARACTER_STANDARD.md) · [출처](../design-system/PIXEL_RESEARCH_SOURCES.md) · [QA](../design-system/CHARACTER_PIXEL_QA_TEMPLATE.md) 필수 열람. pixel-map-first, code-reproduced; Gate A–E 정지 승인→F 표정→G 키포즈→H 애니메이션→I 파츠→J 런타임. 아래 과거 code-first/파츠 우선 기록은 역사. V04 SD 승인 유지, V06 시각 불합격 보존. 다음 남주 한 명/한 방향/한 포즈 Gate A. 기존 DS/DEV 게이트 유지.


## 2026-12-03 캐릭터 디자인 필수 확인
[CHAR-DESIGN-GATE-01](../design-system/CHARACTER_DESIGN_GUIDELINES.md)을 먼저 열고 연구 편입 상태·최신 피드백·세션 확인표를 기록한다. V04 SD 승인 유지, V06 사용자 “모든게 뭉개저서 기괴해”로 HUMAN_REJECTED (시각); 기술 PASS 별도. 이전 검토 대기는 당시 기록. V03/V05/V06 최종 에셋 사용/미승인 파츠·모션 확장 금지, 기존 시안 보존. 얼굴·고글 지침은 기존 등록, 심층 리서치 규범 편입 완료(RESEARCH_INTEGRATED); 원본/참고 이미지 Library 재다운로드 및 SHA-256 검증 완료(SOURCE_ARCHIVE_VERIFIED). 기존 승인 및 DEV 게이트 유지.


## GDD v1.0 개발 인계 (2026-12-01)
- IR-05 C 승인으로 핵심 기획 D01–D158 + IR-01–05 + CR-01 기준선 확정. [필수 인계 문서](GDD_V1_HANDOFF.md) · [통합 GDD](../LIVING_GALAXY_VISION.md) · [통합 검토](../planning/INTEGRATION_REVIEW.md).
- 기존 순차 개발 승인/잠금 및 DEV-010 제한적 feature 구현 예외 유지. 이 인계는 단계 진입/PR 병합/배포/실제 플레이 통과를 승인하지 않는다. 아래 상태 기록과 실제 PR/CI/공개 SHA를 매번 재확인.

## 실행 상태 기록
- 현재: STEP 01 타이틀 화면 및 첫 실행.
- DEV-001 승인: B+C 방향, B-3 메인 타이틀. 기타 5개 로딩 후보.
- DEV-002 승인: C 화면 비율별 적응형.
- DEV-003 승인: C 회화적 SF 로고 시안.
- DEV-004 승인: C 상황 적응형 메뉴.
- DEV-005 승인: C 살아 숨 쉬는 일러스트.
- DEV-006 승인: C 신비로운 우주 + 따뜻한 여행 테마.
- DEV-007 승인: C 상황 적응형 안전 진입.
- DEV-001~007 핵심 설계 승인 완료. STEP 01 구현 범위 승인; 후속 DEV-010의 STEP 02 제한적 feature 구현 예외는 아래 참조.
- 상태: READY_FOR_IMPLEMENTATION — TITLE-HQ-01 (STEP 01 화질 개선).
- 구현/PR/CI/배포: PR #40 main merge f646a087ff40c0b9a3b2120fcaa294ad56607090 / deploy 46570043927 success. 사용자 타이틀 실행 확인 후 화질 저하 피드백. 3번 이미지 유지, B-3 보존. ART-POLICY-01 및 TITLE-HQ-01 문서 승인; HQ 구현/CI/배포 NOT_RUN.
- 다음 행동: [공통 아트 표준](ART_ASSET_PIPELINE.md) 및 [TITLE-HQ-01](steps/01-title-hq.md)을 읽고 원본 확보 → 4K급/모바일 무손실 파생 → 선택 다운로드 및 hiDPI → 동일 조건 QA → 정확한 공개 SHA/실제 타이틀 확인. 관련 PR 확인 후 중복 금지. 사용자 플레이 승인 전 STEP 02 공개 진입 잠금(후속 DEV-010 별도 feature 구현 예외).
- 단계 완료는 실제 플레이 링크·검증 근거와 사용자 수용 기록 필수. 다음 단계 자동 진입 금지.
- GDD/기획 승인 위치는 매번 ../planning/SESSION_RESUME.md와 DECISION_HISTORY.md 확인. DEV 번호는 GDD D번호를 대체하지 않는다.

## 2026-12-07 후속 수정 (STEP 01·02·03 화면)
- 모바일 터치: `project.godot`가 터치→마우스 변환을 꺼 두어 프로필 화면 버튼이 폰에서 눌리지 않던 문제 수정(`start_profile_view.gd`가 탭·끌기 직접 처리). 웹 테스트도 키보드 대신 실제 탭으로 통과.
- 오프닝: 그림 전체 화면 + 줄마다 부드러운 반투명 자막 배경([02 기록](steps/02-opening-implementation.md)).
- 타이틀 04: 사용자 시안대로 새 세로·가로 그림과 글자 메뉴([01-title-04](steps/01-title-04.md)). 보이는 Gemini 표시는 사용자 요청으로 제거, 출처 기록.

## 첫 동료 직업 · 홀로그램 · 점원 — DEV-026 (2026-12-08)
사용자 "추천대로 가자": 동료마다 직업 2개, 홀로그램 판에서 좌우로 직업 고르고 "합류 ▶", 링 받침 빛, 점원 숨쉬기·처음 화면 점원부터. 브랜치 구현 후보. 머리 넘기기 정지 그림 3장 승인됨(움직임·게임 적용은 다음), 사용자가 머지 후 직접 플레이해 보고 피드백 예정, 동료 전용 직업 후보 8개 선택 대기. 상세 [STEP 03 §10.8](steps/03-character-creation.md).

## 화면 다듬기 — DEV-025 (2026-12-08)
사용자 "추천대로 가자 간판도 네 화면 모두로": 질문 확정바 제거·한 번 누르면 답(0.35초 밝힘), 맨 위 간판 → 등록 단계 "질문 · 기록 · 동료 · 출항"(질문·등록부 간판, 동료·만남 위 판), 등록부 VOID CARAVAN 지움, "다시 답하기"는 답 유지하고 질문 5로. 브랜치 구현 후보. 상세 [STEP 03 §10.7](steps/03-character-creation.md). 다음: 사용자의 동료 고르기·만남 화면(참고 3·4) 피드백.

## STEP 05 첫 항해 · 조난 수송선 — DEV-024 (2026-12-08)
사용자 "다른 세션 작업 외에 기획서대로 계속 진행" → 추천안 "조난 수송선", "실시간+선택 패널". 출항 직후 북서쪽 파편 지대의 수송선 모스 구조 신호; 직업 숙련·함선 능력치·장비에 따라 열리는 6가지 방법 + 히든 단서(교감) + 신고 + 무시(420초 후 예인선). 브랜치 `claude/serene-shannon-arsz64` 구현 후보, main 병합·배포 전. STEP 03·04 파일은 다른 세션 담당이라 건드리지 않음. 상세 [STEP 05](steps/05-first-voyage.md). 이어서 D159(세계 규칙) 승인으로 열(얼음 소행성)·전기(전하 성운 번개) 규칙 추가 구현 후보([STEP 05 §6](steps/05-first-voyage.md)). 다음: PR·CI, 사용자 플레이 확인, 항해 일지(D112)·나머지 세계 속성 장소.

## 참고 그림 화면 · 첫 동료 — DEV-023 (2026-12-08)
사용자 "1번 예외 허용, 3번 D39 바꿔서 게임에 넣어줘": 참고 그림 1–4가 질문(2)·등록부(1)·첫 동료 고르기(3)·흰머리 동료 만남(4) 화면 자체(임시 아트, PIXEL-ART-01·캐릭터 게이트 예외). 첫 동료는 시작 때 고르고 이후는 만남(D39 변경). 브랜치 구현 후보, push·배포 전. 상세 [STEP 03 §10.6](steps/03-character-creation.md). 남은 결정: 질문 재작성·균형 페이지(§10.4), 동료 이름·역할 확정.

## 본문 글자 · 세력 시작값 — DEV-021 (2026-12-08)
사용자 "다 추천대로 가고 해적은 경계로 두자": 질문 화면 대사·답만 부드러운 Noto Sans KR(나머지 Galmuri 픽셀), 소수 배율(DPR 2.625 등) 번짐 수정, 벽 얼룩 점 축소, 세력 −100…+100(대부분 +10, 내부 출신 2개 +30, 해적 −20 경계). 상세 [STEP 03 §10.5](steps/03-character-creation.md), 자료 [dev-021](../design-system/visuals/dev-021/README.md). 내용(질문·답 문구)은 나중에 다듬는다. 다음: 질문 재작성·균형 결정 페이지(§10.4).

## 픽셀 UI · 숨은 능력치 문답 — DEV-019/020 (2026-12-08)
2026-12-08 PR #48로 main 병합·배포(806521a).
2026-12-08 사용자 "시작해": 스킬 3개 설치(`.claude/skills/`), 정수 배율 무대 + Galmuri + 질문(X1)·등록부(X2) 픽셀 화면 구현 후보(브랜치, push·배포 전). 바꾸기 없음·길게 눌러 서명. 상세 [STEP 03 §10.3](steps/03-character-creation.md). 다음: 질문 재작성·균형 결정 페이지(§10.4).
사용자 "모두 너 추천대로 가자": 픽셀 UI D2 따뜻한 사이버펑크, 질문 X1 정거장 모니터, 프로필 X2 종이 등록부, Galmuri, 정수 배율+nearest(DEV-019); 숨은 능력치 문답 K2·V1(DEV-020). 문서·시안 기록만 했고 구현 전. 다음 구현 순서 제안: ① Godot 정수 배율·nearest ② Galmuri 적용 ③ 픽셀 프레임 ④ X1·X2 화면 ⑤ 문답 규칙(질문 재작성·균형). 상세 [STEP 03 §10](steps/03-character-creation.md), 자료 [dev-019](../design-system/visuals/dev-019/README.md)·[dev-020](../design-system/visuals/dev-020/README.md). 외부 스킬(pixelfx·pixelcore·sprite-stacking)은 시험만, 프로젝트 설치는 별도 승인. YouTube L_prtCyl3rQ 분석은 사용자 자막 붙여넣기 대기.

## 선장 프로필 v2 — DEV-017 (2026-12-08)
공명자 4번째 히든 직업(Q3B+Q4C), 숙련 7개 0–100(기본 10 + 주 30 + 보조 15 + 출신 5), D110 참조 레이아웃(차콜·초상 칸·막대·역할 카드 3장) 구현 후보. 참조 캡처의 제3자 그림은 쓰지 않고 그림 칸만 둠. 상세 [STEP 03 §9](steps/03-character-creation.md). 미결: 숙련 실제 효과(D111부터), 공명자 플레이 중 해금, 초상·카드 그림. 이후 설명 줄 제거·원본 글자색(흰/회), 숨겨진 길 카드 숨김(보여 주는 방식은 사용자와 추후 결정), 세력 관계 단계 사다리(DEV-018). 사용자 방침: 화면·표시 방식은 레퍼런스 비교 페이지를 먼저 보여 주고 고르게 한다.

## STEP 03·04 구현 후보 — DEV-016 (2026-12-07)
사용자 "Step 03,04 구현 시작해". 작업 브랜치 `claude/void-caravan-char-ship-docs-62dh8q`에 오프닝 → 질문 5개 → 선장 프로필 → 함선·장비 → 첫 비행 구현 후보. 로컬 Godot 4.6.3 테스트 21/21 스크립트, 웹 3/3. main 병합·공개 배포·사용자 플레이 수용 전. 명세 [STEP 03](steps/03-character-creation.md) · [STEP 04](steps/04-ship-selection.md), 결정 DEV-012~016. 최종 아트는 Gemini 그림 칸 방식(STEP 03 §6). 남은 정리: 원격 브랜치 31개 삭제는 사용자 보류(이 클라우드 세션은 삭제 권한 없음), 열린 PR 0개.

## STEP 02 사전 디자인 기록 (2026-12-01)
- DEV-008 C: 시네마틱 일러스트 + 자연스러운 플레이 연결형 승인.
- DEV-009 C: 아직 쓰이지 않은 항해록 (An Unwritten Voyage) 이야기 방향 승인. [6컷 대본/아트 계획/수용 기준](steps/02-opening-world-intro.md); 기존 생성 시안 1장과 신규 5장 제작 계획. 최종 대본·아트·오디오·모션·세부 UX 미결.
- 디자인 기록은 STEP 01 완료나 STEP 02 구현 승인/잠금 해제가 아니다. TITLE-HQ-01 검증·사용자 수용을 우선하고, 다음 단계 활성화 시 위 명세부터 이어서 검토한다. STEP 03 잠금 유지.

## STEP 02 구현 착수 승인 — DEV-010 (2026-12-01)
사용자가 지금 구현을 명시 요청. 별도 feature 브랜치 [PR #42](https://github.com/syjkim0125/harvest-deck/pull/42)에서 구현 후보 커밋 3d616b115bef0e53fd974f769eb673cad144046e, Godot 테스트 및 브라우저 검증 시작. main 공개 배포 잠금 유지: TITLE-HQ-01 PR #41 통합/검증, 6개 무자막 무손실 WebP 바이너리 전송(브랜치 game/art/opening/README.md 해시), 실제 ko/en 글꼴/TTS/전체 재생/스킵/저장 보호 검증 필요. 실제 STEP 03은 잠금; 완료 및 스킵은 기존 flight 브리지. 중복 구현 금지.


## Design System v1.0 — 승인 방향 확정 (2026-12-02)
[통합 실행 지침](../design-system/DESIGN_SYSTEM_V1_EXECUTION.md) · [개발 인계](DESIGN_SYSTEM_V1_HANDOFF.md) · [정합성 감사](../design-system/DS_V1_CONSISTENCY_AUDIT_20261202.md) · [시각 자료 인덱스](../design-system/VISUAL_ARCHIVE_INDEX.md). DS01/02 방향 및 DS03~09 C 승인(9/9); 현재 명시적 DEV 게이트 우선. 최종 폰트/토큰/아트/실제 코드·엔진·다음 단계·배포 승인 아님. 과거 날짜의 상태 기록은 역사. 제작 시 ART-POLICY-01, PIXEL-ART-01, VISUAL-ARCHIVE-01 준수. 실제 확인/검증/사용자 수용 구분.
