# 디자인 시스템 시각 자료 인덱스

## DEV-019 픽셀 UI · DEV-020 숨은 능력치 문답 · DEV-021 본문 글자·세력 시작 (2026-12-08)
| 결정 | 자료 | 저장 위치 | 상태 | 의미 |
|---|---|---|---|---|
| DEV-019 | [1차 CSS 시안 + 당시 화면 캡처](visuals/dev-019/css-mock/) | GitHub | REPO_VERIFIED (이 커밋) | 사용자 "너무 ai티" 기각, 보존 |
| DEV-019 | [네이티브 픽셀 시안 3장 + draw.py](visuals/dev-019/pixel-mock/) | GitHub | REPO_VERIFIED, 코드 재생성 동일 확인 | X1·X2·패널 방향 승인, 런타임 아님 |
| DEV-019 | [정수/비정수 배율 비교](visuals/dev-019/pixel-mock/scale-compare.png) | GitHub | REPO_VERIFIED | 깨짐 원인 근거 |
| DEV-019 | [pixelfx·sprite-stacking 시험 출력](visuals/dev-019/tool-trials/) | GitHub | REPO_VERIFIED, MIT 도구 출력 | 연구, 채택 미승인 |
| DEV-019 | Probably Stolen Steam 스크린샷 6장 | https://store.steampowered.com/app/4348910/ | SOURCE_ONLY / RIGHTS_RESTRICTED | 비공개 검토 페이지만, 저장소 미보관 |
| DEV-019 | [구현 캡처 + 픽셀 칸 검사 결과](visuals/dev-019/impl/) | GitHub | REPO_VERIFIED (이 커밋) | 구현 후보, 사용자 시각 확인 전 |
| DEV-020 | [설계 페이지 원문 + quizsim.py](visuals/dev-020/) | GitHub | REPO_VERIFIED | 규칙 방향 승인 근거 |
| DEV-021 | [글자 밀도 시안 A·B·C + mock.py, 배율 번짐 전후](visuals/dev-021/text-density/) | GitHub | REPO_VERIFIED, mock.py 재생성 동일 확인 | C 승인, A·B 보존 |
| DEV-021 | [세력 시작 관계 페이지 원문](visuals/dev-021/faction-start-page.html) | GitHub | REPO_VERIFIED | 승인 근거 |
| DEV-021 | [구현 캡처 + 픽셀 칸 검사 결과](visuals/dev-021/impl/) | GitHub | REPO_VERIFIED (이 커밋) | 구현 후보, 사용자 폰 확인 전 |
| DEV-021 | Probably Stolen 대사창·표지판 확대 | https://store.steampowered.com/app/4348910/ | SOURCE_ONLY / RIGHTS_RESTRICTED | 비공개 비교 페이지만, 저장소 미보관 |
| 배경 방향 (미결) | [P·L 배경 시안 + mock.py + 움직임 webp + 페이지 원문](visuals/bg-direction/) | GitHub | REPO_VERIFIED, mock.py 재생성 동일 확인 | 비교 중, 사용자 선택 대기 |
| 배경 방향 (미결) | [사용자 제공 생성 AI 참고 그림 4장](visuals/bg-direction/refs/) | GitHub (사용자 지시 "참고그림 다 저장소에 올려", 해시 README) | REPO_VERIFIED | 참고용만, 게임 에셋 아님 |
| 배경 방향 (미결) | [L 시안 2: 3·4번 자동 픽셀화 미리보기 + pixelize_l.py](visuals/bg-direction/README.md) | GitHub | REPO_VERIFIED | 미리보기만 (자동 축소, PIXEL-ART-01상 원본 아님) |
| 배경 방향 (미결) | [L 시안 3: 3·4번 그림만으로 질문·등록부 + l3_only_refs.py](visuals/bg-direction/README.md) | GitHub | REPO_VERIFIED | 장면은 자동 축소 미리보기, 아래 UI는 코드 픽셀 |
| 배경 방향 (미결) | [시안 4: 참고 1–4를 화면 자체로 (선장 등록 1·2, 첫 동료 3·4) + refs_as_screens.py](visuals/bg-direction/README.md) | GitHub | REPO_VERIFIED | 자동 축소 미리보기. 2026-12-08 DEV-023으로 게임 반영 |
| DEV-023 게임 화면 (임시 아트) | [참고 1–4 화면용 그림 + 마스크](../../game/art/ref-screens/) · [준비 도구](../../game/tools/prepare_ref_screens.py) · [칸 비율](../../game/src/ui/ref_screen_spec.gd) | GitHub (사용자 제공 그림, PIXEL-ART-01·CHAR 게이트 예외) | REPO_VERIFIED, 도구 재실행으로 재생성 | 게임 사용 중(임시), 인물은 캐릭터 승인 아님 |
| DEV-026 점원 머리 넘기기 (임시 아트) | [키포즈 정지 3장 v6 + 실패 시안 v1–v5 + paint_v1–v6.py + review.json](visuals/dev-026/hair-tuck/README.md) | GitHub | REPO_VERIFIED, paint_v6.py 재생성 동일 확인 | v6 사용자 승인 2026-12-08 "그대로 승인", v1–v5 보존 (Gate A–F 없음, 참고 그림 예외) |

## 우주 배달원 원화 · 2026-12-03

자체 생성 일러스트. 전신과 얼굴을 담은 **원본 전체 승인**, 게임 전체의 스타일·분위기 레퍼런스 및 향후 게임 사용용. [원본 PNG](visuals/courier/courier-concept.png) · [보존 원본](https://chatgpt.com/library?file_id=libfile_1f8ea8cae9e0819190469a70dd9f3bfc&account_id=personal) · [활용 기준](../ART_DIRECTION.md#courier-style). 1536×1024, 1,705,990 bytes, SHA-256 `0d7e45e8db05b6fbbcad45eb8b83b72b9cac82246ffced9132be9b6859b1c26c`. [80×128 파생 도트](https://chatgpt.com/library?file_id=libfile_f45e4bb39b4081918f58f91bcfa64c78&account_id=personal)는 얼굴 표현 미수용.


## 최신 CHAR01-V07 상태 (2026-12-03)
[V07](starter/char01-v07/README.md) HUMAN_REJECTED / TECHNICAL_PASS / PRESERVED_FAILURE; 기존 PENDING은 당시 기록. 원본 그대로 보존. [실행 검증 규칙](CHARACTER_VISUAL_REVIEW_PROTOCOL.md) 추가. 신규 시각 자료 없음.

2026-12-02 초기 목록. [보존 규칙](VISUAL_ARCHIVE_POLICY.md). 아래 자체 자료는 기존 DS 문서 및 현재 프로젝트 Library 목록, 이전 GitHub 저장 검증에 근거한 시작점이며 전체 과거 대화 이미지 전수 복구는 아니다. Library 기본 경로: /VOID CARAVAN/Design System. 해시/원본 세부 정보는 연결된 DS 문서. 파일 목록의 존재 확인은 재해시 검사와 다르다.

| 결정 | 자료 | 저장 위치 | 상태 | 의미 |
|---|---|---|---|---|
| DS-01 초기 | [A/B/C SVG](ds01-comparison.svg) | GitHub | REPO_VERIFIED (이전 기록) | 역사/재검토 |
| DS-01 | 원본 기반 비교 보드 | Library DS-01-source-study.png, libfile_5575de2f06208191ba4fc0415a8ccad7 | LIBRARY_PRESENT | 승인 방향, [출처/해시](DS-01-source-extraction.md) |
| DS-02 | 디자인 시스템 보드 | Library DS-02-approved-direction.png, libfile_dbe6185f7da48191b3ac4303083015c2 | LIBRARY_PRESENT | 방향 승인, [출처/해시](DS-02.md) |
| DS-03 | [컴포넌트 비교 SVG](ds03-component-study.svg) | GitHub | REPO_VERIFIED (이전 기록) | C 방향 승인, 나머지 비교 |
| DS-04 | 카드 비교 보드 | Library DS-04-card-comparison.png, libfile_d72b42ff29208191b3a11166a86ea703 | LIBRARY_PRESENT | C 방향 승인, [출처/해시](DS-04.md) |
| DS-05 | 캐릭터/생명체 보드 | Library DS-05-source-study.png, libfile_7f7743dcc94c8191a6b3dcf0ccfad965 | LIBRARY_PRESENT | C 방향 승인, [출처/해시](DS-05.md) |
| DS-06 | 함선/환경/아이템 보드 | Library DS-06-world-study.png, libfile_d7889fd5e7a4819198ba84703e4912aa | LIBRARY_PRESENT | C 방향 승인, [출처/해시](DS-06.md) |
| DS-07 | [타이밍 비교 SVG](ds07-motion-study.svg) | GitHub | REPO_VERIFIED (이전 기록) | C 방향 승인 |
| PIXEL-ART-01 | [펫 PNG 3개, 비교 PNG, 코드·JSON](pixel-by-code/) | GitHub | REPO_VERIFIED (438b948f7e6bd26680e79b06f3882729ffd92fca) | 연구, 실제 채택 미승인 |
| PIXEL-ART-01 | 사용자 16×16 외부 캡처 | Library pixel-by-code-portable-archive.txt, libfile_32e8cbf8a3fc8191bd7c59e8333e5037 (이전 보존 아카이브) | LIBRARY_PRESENT / RIGHTS_RESTRICTED | 공개 재호스팅 제외; 아카이브 전체 재해시 미실시 |

## 기존 누락 점검
- [DS-01 초기 참고 자료](DS-01.md)의 3개 외부 이미지: 직접 URL 기록, 원본 바이트 미확보(SOURCE_ONLY). 
- DS-03 길 안내, DS-05 캐릭터/스프라이트, DS-06 함선/환경, DS-07 애니메이션 등 과거 대화에서 검색으로 표시한 외부 예시: 정확한 원본별 재확인·다운로드 필요(UNRESOLVED); 이 목록은 이미지 수/정확한 URL을 추정하지 않음.
- 과거 대화에 직접 표시한 추가 인라인 도식, UI 상태/실루엣 등 일부는 위 보드/SVG와 별개이며 모든 화면이 동일하게 보존되었는지 미확인(UNRESOLVED). 원본과 동일한 코드/이미지를 확보할 때 연결. 대체 그림을 원본이라고 기록하지 않음.
- B-3 및 DEV-003 승인 원본은 [DS-01 원본 기록](DS-01-source-extraction.md)에 Library 식별자와 해시 보존; 이번 목록 확인은 Design System 폴더만 해당.
향후 각 디자인 기획별 실제 제시 이미지 단위로 행을 추가하고 해당 문서와 상호 링크한다.


## 2026-12-02 시각 자료 추가 회수 감사
[회수·전수 목록 감사](VISUAL_RECOVERY_AUDIT_20261202.md): GDD SVG 160/160 경로 확인, 기존 DS 보드 5·타이틀/로고 7 확인, 이전 오프닝 미리보기 HTML 내장 WebP 6개 및 자체 콘셉트/초기 목업 3개 실제 Library 추가 보존. 외부 URL 직접 시도 8건 실패, D 검색 문구 429건은 원본 미확보 기록 유지. 전체 과거 이미지 전수 회수 완료 아님. 기존 예시/역사/승인 상태, 게임 코드/배포 및 DS07 미결 유지.

## DS-08 신규 자료 (2026-12-02)
| ID | 파일 | 종류 / 출처 | 상태 / 용도 |
|---|---|---|---|
| DS08-V01 | [A/B/C 반응형 비교](visuals/ds08/DS-08-responsive-comparison.svg) | 자체 벡터 원본 1176×810, 코드 직접 작성 | C 방향 승인; 동일 가상 행동의 화면 배치 비교, 런타임 미검증 |
| DS08-V02 | [접근성·한영 비교](visuals/ds08/DS-08-accessibility-localization.svg) | 자체 벡터 원본 1032×580, 코드 직접 작성 | C 방향 승인; 설정/번역 예시, 런타임 미검증 |
이번 제시 시각 자료는 위 두 SVG 파일만. 외부 이미지 제시 없음, WCAG/Godot 텍스트 출처는 DS-08에 기록. REPO_VERIFIED: main 커밋 d8ee5d1a657d56ee742fbfef6e5d8ed565b88afa에서 두 원본 SVG 재조회 완료. DS08-V01 Git blob SHA 4bb0eb6ccdbadc34f2aa9d1339ace6488c3fe8eb, DS08-V02 Git blob SHA d3a8ba0a69f7013a29a410889bc7e9757ce23c98. SVG 자체가 원본 소스이며 렌더/실기기 테스트 미실시.

## DS-09 신규 자료 (2026-12-02)
| ID | 파일 | 종류 / 출처 | 상태 / 용도 |
|---|---|---|---|
| DS09-V01 | [A/B/C 구조 비교](visuals/ds09/DS-09-architecture-comparison.svg) | 자체 벡터 원본 1156×610, 직접 코드 작성 | C 방향 승인; A/B/C 설계 구조 비교(미선택 시안 보존), 실행 화면 아님 |
| DS09-V02 | [Component Gallery](visuals/ds09/DS-09-component-gallery.svg) | 자체 벡터 원본 1108×720, 직접 코드 작성 | C 방향 승인; 테스트 화면 구상, 실행 화면 아님 |
이번 시각 자료는 위 두 SVG 원본만. 외부 이미지 없음, 기술 문서 URL은 DS-09 기록. REPO_VERIFIED: 커밋 fd799a4748693973f433c5eb4d0cde657f2a7911의 main에서 두 원본 SVG 재조회 완료. DS09-V01 Git blob SHA 16d8ae3614710ba887ca1fde9dc429147450c66c, DS09-V02 Git blob SHA e00e2ed5fe01be137d314a004db21d862f0e4910. 자체 SVG 원본 소스 보존; 렌더 및 실제 기기 테스트 미실시.

## v1.0 통합 원본·자료 탐색 경로
- [DS-01 원본 기준](DS-01-source-extraction.md): B-3 및 DEV-003 원본의 Library 경로/ID/해시, 승인 원본과 비교 보드 구분. 나머지 타이틀 5개는 기존 Library STEP 01 - Title 보존 기록.
- [GDD D01–158 시각 인덱스](../planning/DECISION_VISUAL_INDEX.md) · [예시 아카이브](../planning/EXAMPLE_ARCHIVE.md) · [갤러리](../planning/REFERENCE_GALLERY.md) · [전체 이미지 매니페스트](../planning/reference-images/manifest.json) · [복구 후보](../planning/RECOVERY_CANDIDATE_GALLERY.md).
- [개발 시각 기록](../development/VISUAL_REFERENCES.md) · [이전 실제 회수 9개 매니페스트](visual-recovery-20261202.json) · [회수 감사](VISUAL_RECOVERY_AUDIT_20261202.md). D110 사용자 캡처 및 Pixel-by-Code 외부 캡처는 비공개 보존 기록, 공개 권리 미확인 재호스팅 금지.
- [Pixel-by-Code 제작 지침](PIXEL_BY_CODE.md) · [재현 예제](pixel-by-code/) · [아트 파이프라인](../development/ART_ASSET_PIPELINE.md). DS02 기존 토큰 표/DS09 폴더 구조는 텍스트/JSON 및 상세 문서로 재현 가능; 별도 런타임 캡처라고 주장하지 않음.
- [정합성 감사](DS_V1_CONSISTENCY_AUDIT_20261202.md) 및 [통합 실행 지침](DESIGN_SYSTEM_V1_EXECUTION.md). 기존 외부/과거 인라인 미확보 항목은 미확보 유지; 이번 신규 외부 이미지·자체 시안 제시 없음. 기존 자료 위치를 통합 연결하는 작업이지 과거 전체 원본 복구 완료가 아님.


## CHAR-01 시작 캐릭터 (2026-12-02)
| ID | 원본 | 출처 및 보존 | 상태 |
|---|---|---|---|
| CHAR01-V01 | CHAR-01-captain-base-concept.png | 자체 생성 원본 1536×1024 RGB PNG, 2740840 bytes, SHA256 dc2e079a780d489857b5763027e3b6d521fbec0ca65df5ae2f70fec63b34aac2, Library /VOID CARAVAN/Design System/Starter Characters/CHAR-01-captain-base-concept.png, libfile_6b8460fc166481919d47d6bbe3f6a04b | LIBRARY_PRESENT (업로드 성공; 원 생성 파일 디코딩/해시 확인), B 모듈형 방향 승인, 원화 시안 미결, 런타임 미검증 |
[상세 기획 및 원본/생성 ID](starter/CHAR-01.md). B-3 기존 원본 재사용, 외부 이미지 없음, 대용량 원본 Library 보존. GitHub 바이너리 미커밋.


## CHAR01-V02/V03 (2026-12-02)
| ID | 자료 | 보존 및 상태 |
|---|---|---|
| CHAR01-V02 | 픽셀풍 남녀 스타일 참고 생성 PNG 1448×1086 | Library Starter Characters/CHAR-01-pixel-style-reference.png, libfile_7d8c11d7f878819190f1fc2104c0a9ee; 1991109 bytes, SHA256 32e60f80aaa43d22d254f6b8c43b882bc589edeea23746e27b9a2760a771c597; 사용자 스타일 긍정, 런타임 아트 아님 |
| CHAR01-V03 | 코드 기반 남주 [비교 PNG](starter/char01-native-male/captain_male_comparison.png), [걷기 GIF](starter/char01-native-male/captain_male_walk_preview.gif), [전체 ZIP/제작 코드/manifest](starter/char01-native-male/README.md) | 실제 repo 파일 및 Library Starter Characters/CHAR-01-male-native-pixel.zip (libfile_86406f67eb988191ae460ef60656b33c), 비교 PNG/GIF 각각 Library 보존; 32/48px 연구 시안, 렌더·레이어·JSON 검증 PASS, 실제 게임 NOT_RUN |


## CHAR-PIPELINE-01 — 캐릭터 기본 제작 순서 (2026-12-02 승인)
[필수 캐릭터 제작 Flow](CHARACTER_PRODUCTION_FLOW.md): 원화/정체성 → SD/게임용 단순화 시안 및 방향 승인 → 코드 기반 네이티브 정지 포즈(주인공 64/96px 비교 후보) 및 외형 확인 → 모델시트/파츠 → 필요한 애니메이션 → 기술/시각 QA 및 VISUAL-ARCHIVE-01 보존. 이미 승인된 동일 SD 재사용 가능. SD는 역할별 조절, 실제 픽셀은 직접 좌표/색 코드 또는 생성형 AI·자동 축소(DEV-027), 어느 쪽이든 같은 게이트와 사용자 승인. CHAR-01 32/48px v1 기술 PASS이나 생김새 차이 사용자 지적, 시각 승인 보류/연구 보존. 다음 SD→64/96 정지 포즈 비교부터. 새 시안/런타임/DEV 승인 아님.


## CHAR01-V04 (2026-12-02)
| ID | 원본 | 출처 및 보존 | 상태 |
|---|---|---|---|
| CHAR01-V04 | CHAR-01-SD-captains-v1.png | 자체 생성 PNG 1536×1024 RGB, 2281995 bytes, SHA256 3f928558012da790beac1fd016ae605397a3c568d2112f737a6499d467788a93, Library /VOID CARAVAN/Design System/Starter Characters/CHAR-01-SD-captains-v1.png, libfile_d9646ff030588191a13ab59e2e7e6305 | LIBRARY_PRESENT (업로드 성공, 생성 원본 해시 확인), SD_DIRECTION_APPROVED; 런타임 아님 |
[상세 기록](starter/CHAR-01-SD-v1.md). 신규 외부 이미지 없음. 기존 CHAR01-V01/V02 재참조, 기존 v1 보존.


## CHAR01-V05 (2026-12-02)
CHAR01-V04 SD 사용자 승인. CHAR01-V05 [네이티브 64/96px 남녀 PNG, 코드 및 소스 ZIP](starter/char01-sd-native/README.md) GitHub 실제 파일 보존, 기술 PASS, 시각 승인 대기. 비교 PNG 1220×1110, SHA256 ebdc44acf2794e3c3e227c8ea188d5de19c2be9fca7ba898423ce95c2f5f6614, Library Starter Characters/CHAR-01-SD-native-comparison.png, libfile_41a6679424408191b9861eeccf201847. 비교 보드 포함 전체 ZIP libfile_f79852afc7ec8191b311f4274a13dda4. [manifest](starter/char01-sd-native/manifest.json). 승인 SD 원본 및 이전 연구 유지.

## CHAR01-V06 (2026-12-02)
[코드/PNG/JSON ZIP 및 Work 근거](starter/char01-v06/README.md). 비교 PNG Library libfile_5b73b89c6ef88191b5452e2429303754, SHA256 c9b61e6309e8386f134a010951138a0995cd54fcd371c365511a46a33a4c3002, 1240x1000; ZIP libfile_8c00fd79e90c819199ca9236acac98d6. Work HTML 원본(외부 이미지 포함, 공개 재호스팅 없음) libfile_b31a451fd3f08191a657cb14639f0752. 신규 정지 포즈 기술 PASS, HUMAN_REJECTED / TECHNICAL_PASS / PRESERVED_FAILURE. 기존 SD/V05 유지.

## CHAR-PIXEL-02 연구 자료 (2026-12-03)
[출처 및 페이지 매핑](PIXEL_RESEARCH_SOURCES.md) · [원본·참고 이미지 보존 및 해시](PIXEL_RESEARCH_ARCHIVE.md). SOURCE_ARCHIVE_VERIFIED: MD/PDF 15쪽, PDF 내장 PNG 4장, ZIP/manifest 재다운로드 바이트 및 SHA-256 일치. MD의 기타 미확보 이미지/원 웹사이트 바이트 및 공개 재배포 권리는 미확인.

현행 상태: CHAR01-V04 SD_DIRECTION_APPROVED. CHAR01-V06 HUMAN_REJECTED / TECHNICAL_PASS / PRESERVED_FAILURE. 과거 artifact/manifest 상태는 당시 기록이며 변경하지 않음.

## CHAR01-V07 (2026-12-03)
[Gate A 제작 기록 및 원본](starter/char01-v07/README.md), [native PNG](starter/char01-v07/silhouette.png). Library 비교 보드 libfile_fb0a933b90e48191aa0d489759c509cc, 소스 ZIP libfile_c96e74965a848191b8ffc50da26b4f0d, native PNG libfile_b82f92bb61b8819180f8e2482ee6cfec. 로컬 해시·RGBA 재현 검증 완료, Library 재다운로드 미실시. GATE_A_CANDIDATE / TECHNICAL_PASS / HUMAN_PENDING. B–J NOT_RUN.

## D159 후보 세계 규칙 (2026-12-08)
- `docs/planning/visuals/d159-world-rules/index.html` — 자체 제작 결정 페이지(코드 SVG 지도·표), SHA-256 204a73c6dd3e…, REPO_VERIFIED 대상. 공개 artifact 링크 https://claude.ai/artifact/CCAeKut6Kp3eym41cKnDGW (비공개). 외부 이미지 없음. 상태 APPROVED(C 선택, A·B 미선택 보존), [README](../planning/visuals/d159-world-rules/README.md). 게임 내 첫 구현 렌더는 CI 아티팩트 d159-world-rules-captures(`game/build/world-rules`, 저장소 미포함).

## VEYRA-FIELD-01 (2026-12-12)
[Veyra 지형과 필드 파일럿](visuals/veyra-field/README.md) · [보행 비교](visuals/veyra-field/contact.png) · [탐험 동선](visuals/veyra-field/route.jpg) · [검토](visuals/veyra-field/review.json). 기존 8방향 시트 수정 및 적용 후보. Gate A / SELF / TECHNICAL_PASS / HUMAN_PENDING.

## VEYRA-FIELD-02 (2026-12-12)
[사용자 제공 파일럿 게임 적용](visuals/veyra-pilot-02/README.md) · [대기 비교](visuals/veyra-pilot-02/comparison.png) · [필드](visuals/veyra-pilot-02/infield.jpg). 앞뒤 사선 대기·걷기·달리기. Gate A / SELF / TECHNICAL_PASS / HUMAN_PENDING.
