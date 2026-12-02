# 개발 시각 참고 및 시안 기록
상위 아트 DNA: ../ART_DIRECTION.md (회화적 2D + 친근한 생명체). GDD 레퍼런스는 ../planning/REFERENCE_GALLERY.md. 기존 실시간 전투 시안은 역사 자료.

| ID | 단계/결정 | 내용 | 출처/파일 | 상태 |
|---|---|---|---|---|
| DEV-REF-001 | STEP 01 / DEV-001 | A 경이로운 우주, B 따뜻한 여행자, C 두 요소 대비 | steps/01-title.md의 텍스트 방향 제안 | 초기 텍스트 제안; 아래 생성 시안으로 후속 결정 |

실제 시각 자료를 제시할 때 정확한 페이지/이미지 URL 또는 원본 파일 경로, 표시 목적과 실제 검증 범위, 선택 여부, 공개 재사용 권리 상태를 기록한다. 원작 IP를 게임에 복제하지 않는다. 검색 문구만으로 이미지 확보 주장 금지.


## DEV-001 생성 원본 6개 (Library 저장 성공)
2026-11-30 사용자 B+C 방향 및 3번(B-3) 메인 타이틀 이미지 승인. 나머지 B-1/B-2/C-1/C-2/C-3은 로딩 화면 등의 후보로 보존(구체 사용처 미확정). 동료와의 교감을 담은 이미지 선택이며 펫 중심 게임으로 GDD를 변경하지 않는다. 플레이 검토 후 교체 가능. 가로 원본 아트 선택이지 로고/메뉴/세로 배치/애니메이션 최종 승인이 아니다.

| 시안 | 내용 | Library 경로 / ID | 상태 |
|---|---|---|---|
| B-1 | 함선 창가 | `/VOID CARAVAN/Development/STEP 01 - Title/B-1.png` / `libfile_2fb2e65e17648191867105f27b06bd42` | 로딩 등 후보 |
| B-2 | 황혼 휴식 | `/VOID CARAVAN/Development/STEP 01 - Title/B-2.png` / `libfile_596a668f4c048191a510fd0f94b60809` | 로딩 등 후보 |
| B-3 | 동료와 코 터치, 함선·외계 풍경 | `/VOID CARAVAN/Development/STEP 01 - Title/B-3.png` / `libfile_f6e972547bfc8191af08490920bbec2c` | 메인 승인 |
| C-1 | 거대 고리 행성·새벽 | `/VOID CARAVAN/Development/STEP 01 - Title/C-1.png` / `libfile_8c147f9a23508191aacc357562e00d42` | 로딩 등 후보 |
| C-2 | 외계 생태·폭포 | `/VOID CARAVAN/Development/STEP 01 - Title/C-2.png` / `libfile_a4445a2777808191a4a0ea5f3c996b5c` | 로딩 등 후보 |
| C-3 | 고대 유적·우주 | `/VOID CARAVAN/Development/STEP 01 - Title/C-3.png` / `libfile_5a9ff4e0c9e48191bfae5ac2df2b1b14` | 로딩 등 후보 |

생성 원본 PNG는 사용자 Library에 저장했으며 GitHub에는 경로와 ID만 기록(바이너리 미커밋). 실제 게임 에셋 변환, 세로 구도, 로고, 상용 사용 검토는 별도. 기존 3개 타이틀 텍스트 포함 시안은 별도 초기 비교이며 이 6개와 혼동 금지.


## DEV-003 승인 로고 시안
- 원본: `/VOID CARAVAN/Development/STEP 01 - Title/DEV-003-logo-C-concept.png`, `libfile_3e717230cb6c8191ae4b00bc4625d3ae`.
- 2026-11-30 사용자 'C로 먼저 만들어보자' 후 시안 확인 및 '오케이 이걸로 하자.' 회화적 SF 어드벤처 워드마크 승인: 따뜻한 아이보리/골드 세리프, 별이 들어간 O, 청보라 궤도 붓질, 작은 여행자/동료 실루엣. 가독성과 축소 대응 유지. 승인 대상 로고 시안; 보드의 대체 배경은 B-3을 대체하지 않으며 메뉴 문구/기능 및 모션 별도 결정. 실제 투명 로고 에셋 미제작.
- 원본 보드는 Library 저장 성공, GitHub에는 ID/경로 기록. 게임용 로고 PNG/SVG 및 실제 B-3 합성은 미구현.

## DEV-008/009 — 오프닝 C안
| ID | 장면 | 출처 | 상태 |
|---|---|---|---|
| DEV-REF-002 / OP-05 | 카라반 함선, 익명 여행자, 황금 행성 지평선, 청보라 성운, 유적 | 생성 ID `63c446fb-92d5-4992-aae4-9c4173db7d4b`; 대화 첨부 `file_0000000038b08209a8b2b94771c8dc4a`; 원본 1672×941 PNG | 사용자 긍정 피드백을 받은 초기 연출 목업. 내장 영어 자막 및 Scene 1 표시는 최종 아님. Git 바이너리/Library 복제 미검증. |
| OP-01/02/03/04/06 | 은하/세력·삶/미지 세계/인연/첫 페이지 | [6컷 스토리보드](steps/02-opening-world-intro.md#3-6컷-스토리보드--한국어-대본-v01) | 신규 원본 5장 제작 예정; 파일 및 출처 미확보. |

채팅의 A/B/C 외부 참고 이미지는 원본 URL·바이트 미확보이므로 생성/수집 완료로 기록하지 않는다. 제작 후 실제 파일과 해시를 추가한다. ART-POLICY-01 적용.


## 2026-12-02 시각 자료 추가 회수 감사
[회수·전수 목록 감사](../design-system/VISUAL_RECOVERY_AUDIT_20261202.md): GDD SVG 160/160 경로 확인, 기존 DS 보드 5·타이틀/로고 7 확인, 이전 오프닝 미리보기 HTML 내장 WebP 6개 및 자체 콘셉트/초기 목업 3개 실제 Library 추가 보존. 외부 URL 직접 시도 8건 실패, D 검색 문구 429건은 원본 미확보 기록 유지. 전체 과거 이미지 전수 회수 완료 아님. 기존 예시/역사/승인 상태, 게임 코드/배포 및 DS07 미결 유지.
OP-01–06 이전 미리보기 무자막 WebP는 위 감사의 실제 Library 파일 목록으로 갱신. 이 회수 기록은 기존 제작 예정/미확보 기록에 대한 후속 증거이며 최종 마스터 PNG 또는 공개 배포 확인 아님. OP-05 초기 목업도 별도 원본 보존.


## Design System v1.0 — 승인 방향 확정 (2026-12-02)
[통합 실행 지침](../design-system/DESIGN_SYSTEM_V1_EXECUTION.md) · [개발 인계](DESIGN_SYSTEM_V1_HANDOFF.md) · [정합성 감사](../design-system/DS_V1_CONSISTENCY_AUDIT_20261202.md) · [시각 자료 인덱스](../design-system/VISUAL_ARCHIVE_INDEX.md). DS01/02 방향 및 DS03~09 C 승인(9/9); 현재 명시적 DEV 게이트 우선. 최종 폰트/토큰/아트/실제 코드·엔진·다음 단계·배포 승인 아님. 과거 날짜의 상태 기록은 역사. 제작 시 ART-POLICY-01, PIXEL-ART-01, VISUAL-ARCHIVE-01 준수. 실제 확인/검증/사용자 수용 구분.
