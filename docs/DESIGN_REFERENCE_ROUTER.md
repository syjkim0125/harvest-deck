# 디자인 참고 인덱스

전체 분위기·색·재질·생활 연기를 검토할 때 [배달원 원화와 매체별 적용 예](ART_DIRECTION.md#courier-style)를 먼저 본다.


## 2026-12-03 현행 캐릭터 픽셀 기준
[CHAR-PIXEL-02](design-system/NATIVE_PIXEL_CHARACTER_STANDARD.md) · [출처](design-system/PIXEL_RESEARCH_SOURCES.md) · [QA](design-system/CHARACTER_PIXEL_QA_TEMPLATE.md) 필수 열람. pixel-map-first, code-reproduced; Gate A–E 정지 승인→F 표정→G 키포즈→H 애니메이션→I 파츠→J 런타임. 아래 과거 code-first/파츠 우선 기록은 역사. V04 SD 승인 유지, V06 시각 불합격 보존. 다음 남주 한 명/한 방향/한 포즈 Gate A. 기존 DS/DEV 게이트 유지.


## 캐릭터 작업 필수 확인 (2026-12-03)
[CHAR-DESIGN-GATE-01](design-system/CHARACTER_DESIGN_GUIDELINES.md)에서 최신 연구 편입 상태, 승인 원본, 사용자 피드백 및 세션 확인표를 먼저 확인한다. V06 시각 불합격; V04 SD 승인 유지. 연구 규범 편입 완료(RESEARCH_INTEGRATED); 원본/참고 이미지 Library 재다운로드 및 SHA-256 검증 완료(SOURCE_ARCHIVE_VERIFIED). 기존 DS/DEV 게이트 유지.


[ART_DIRECTION](ART_DIRECTION.md) · [REFERENCE_ROUTER](REFERENCE_ROUTER.md) · [VISUAL_REFERENCE_BOARD](VISUAL_REFERENCE_BOARD.md). 통합 개발 실행 내 디자인 병행([실행 계약](DEV_EXECUTION_CONTRACT.md)). 우주 항해: 탑다운 회화적 2D, 함선 방향/동작/거리와 발견 단서. 행성 탐험은 쿼터뷰 직접 이동(D18), 지상 교전은 별도 파티 턴제 덱빌딩(CR-01, D20 변경); 적 의도·카드·대상·파티 진형·턴 정보와 명중 연출 우선; 함선 교전은 D141–158 별도 턴제 카드 전술 방향 승인(D156 함대 지휘/D157 시간/D158 화면·조작·연출 포함), 정확한 수치·UI·함대 편성·시간 비용 상세는 미결; 함내 쿼터뷰+가림 해제/전체 배치도 D47 승인; 정확한 카메라·화면·조작 규격은 미확정. [통합 이미지 갤러리](planning/REFERENCE_GALLERY.md). 원본 게임 화면을 복제하지 말고 장면별 원리를 비교. 승인된 방향의 가역적 인게임 시안·스토리보드·구현 병행, 최종 디자인은 별도 승인.


## 디자인 시스템 기획 (2026-12-01)
[Design System v1.0](design-system/DESIGN_SYSTEM.md) 방향 승인 완료. DS-01 B-3/DEV-003 원본 기반 방향 및 DS-02 색·서체 역할·간격 보드 승인; DS-03 C 공통 컴포넌트/아이콘 승인; DS-04 C 원정 카드 승인; DS-05 C 캐릭터·생명체 승인; DS-06 C 함선·환경·아이템 승인; DS-07 C 모션·VFX·음향 승인; DS-08 C 반응형·접근성·다국어 승인; DS-09 C Godot 테마·컴포넌트·검증 화면 승인. 초기 일반 SF 비교안은 역사 기록. 승인 방향을 현재 DEV 범위에 적용하되 정확한 폰트·토큰 후보·최종 상태·코드·아트 및 새 단계는 별도 검증/승인. 승인된 기존 타이틀·GDD·아트 방향 및 DEV 게이트 유지. 디자인 시스템 미승인 시안은 구현 요구사항이 아니다. 다음 기획/승인 상태는 해당 인덱스 우선.


## 밥따뚜 실전 게임 디자인 참고 (2026-12-01)
[BOB-01–28 및 DS 연결 지도](planning/BOBTHIEF_GAMEDEV_RESEARCH.md). DS03/08 길 안내·상황 정보, DS04 행동 예고/대상/결과 미리보기, DS05/06 환경·군집, DS07 타격감·음향·연출 리듬. B-3/DEV-003 원본 기반 디자인 언어 유지; 외부 픽셀 UI/아트 복제 금지. 미승인 시안·규칙 자동 적용 금지.

[DS-04 카드 디자인 C 승인](design-system/DS-04.md): D121–126/139/143–146/158 및 BOB-06/15/18 가독성 원리. 실제 카드 효과·수치·아트·구현 미승인.

[DS-05 캐릭터·생명체](design-system/DS-05.md): B-3 실제 원본 분석, D103 역할·생태·위험 다양성 유지. BOB-20/18 행동·군집 원리 참고. C안 승인 방향, 새 종·스프라이트·제작 방식·구현 미승인.

[DS-06 함선·환경·아이템](design-system/DS-06.md): B-3 원본 재질/조명, D104/105 및 D46–48, D102/107. BOB-05/07/19/23 연구 연결, 09/12 보류 유지. C 승인 방향, 실제 자산/기능/구현 미승인.


## PIXEL-ART-01 — 코드 기반 픽셀 제작 (2026-12-02)
[Pixel-by-Code 제작 지침](design-system/PIXEL_BY_CODE.md) 및 저장소 내 재현 예제. “픽셀로/도트로 디자인” 요청은 코드로 네이티브 격자에 직접 찍거나, 생성형 AI(이미지·3D 모델)·자동 축소로 만들 수 있다(DEV-027, 2026-12-09); 어느 방법이든 같은 게이트와 사용자 승인을 거친다. 원본/해상도별 분기/투명 PNG/소스/검증을 보존. 기존 회화적 아트, DS 및 GDD/DEV 게이트 유지; 예제는 연구용이며 런타임 채택 승인 아님. DS-01~09 디자인 방향 승인 완료; 실제 구현 미결.

[DS-07 모션·VFX·음향](design-system/DS-07.md): 기존 D94/95/106/158 및 BOB-02/03/04/17/22, 자체 정적 타이밍 도식, C 승인. 실제 음원/모션/수치/구현 미승인.


## VISUAL-ARCHIVE-01 — 모든 제시 시각 자료 보존 (2026-12-02)
[의무 보존 지침](design-system/VISUAL_ARCHIVE_POLICY.md) · [시각 자료 인덱스](design-system/VISUAL_ARCHIVE_INDEX.md). 자체 그림·코드/SVG·비교 시안(미선택 포함)·인라인 도식·외부 레퍼런스를 실제 파일/출처와 연결하고 미확보를 명시. 공개 권리 미확인 자료는 공개 GitHub 재호스팅 금지. 매 기획에서 커밋 및 저장 위치 검증. 기존 승인/DEV 게이트 유지.


## 2026-12-02 시각 자료 추가 회수 감사
[회수·전수 목록 감사](design-system/VISUAL_RECOVERY_AUDIT_20261202.md): GDD SVG 160/160 경로 확인, 기존 DS 보드 5·타이틀/로고 7 확인, 이전 오프닝 미리보기 HTML 내장 WebP 6개 및 자체 콘셉트/초기 목업 3개 실제 Library 추가 보존. 외부 URL 직접 시도 8건 실패, D 검색 문구 429건은 원본 미확보 기록 유지. 전체 과거 이미지 전수 회수 완료 아님. 기존 예시/역사/승인 상태, 게임 코드/배포 및 DS07 미결 유지.

[DS-08](design-system/DS-08.md) C 승인 방향, [시각 자료](design-system/VISUAL_ARCHIVE_INDEX.md). D92–95/D118 및 BOB-21, WCAG/Godot 참고, 실제 구현 미승인.

[DS-09](design-system/DS-09.md) C 방향 승인. Godot 4.6 공통 기반 + 맥락 확장 후보, 격리 QA, 실제 코드/구현 미승인.


## Design System v1.0 — 승인 방향 확정 (2026-12-02)
[통합 실행 지침](design-system/DESIGN_SYSTEM_V1_EXECUTION.md) · [개발 인계](development/DESIGN_SYSTEM_V1_HANDOFF.md) · [정합성 감사](design-system/DS_V1_CONSISTENCY_AUDIT_20261202.md) · [시각 자료 인덱스](design-system/VISUAL_ARCHIVE_INDEX.md). DS01/02 방향 및 DS03~09 C 승인(9/9); 현재 명시적 DEV 게이트 우선. 최종 폰트/토큰/아트/실제 코드·엔진·다음 단계·배포 승인 아님. 과거 날짜의 상태 기록은 역사. 제작 시 ART-POLICY-01, PIXEL-ART-01, VISUAL-ARCHIVE-01 준수. 실제 확인/검증/사용자 수용 구분.


## CHAR-PIPELINE-01 — 캐릭터 기본 제작 순서 (2026-12-02 승인)
[필수 캐릭터 제작 Flow](design-system/CHARACTER_PRODUCTION_FLOW.md): 원화/정체성 → SD/게임용 단순화 시안 및 방향 승인 → 코드 기반 네이티브 정지 포즈(주인공 64/96px 비교 후보) 및 외형 확인 → 모델시트/파츠 → 필요한 애니메이션 → 기술/시각 QA 및 VISUAL-ARCHIVE-01 보존. 이미 승인된 동일 SD 재사용 가능. SD는 역할별 조절, 실제 픽셀은 직접 좌표/색 코드 또는 생성형 AI·자동 축소(DEV-027), 어느 쪽이든 같은 게이트와 사용자 승인. CHAR-01 32/48px v1 기술 PASS이나 생김새 차이 사용자 지적, 시각 승인 보류/연구 보존. 다음 SD→64/96 정지 포즈 비교부터. 새 시안/런타임/DEV 승인 아님.
