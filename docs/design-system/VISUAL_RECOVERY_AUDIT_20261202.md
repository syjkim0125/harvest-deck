# 시각 자료 회수·전수 목록 감사 — 2026-12-02
사용자 지시: 과거 디자인/기획 대화의 그림, 예시, 참고 자료를 되찾고 보존. 기존 승인과 실제 아트 채택/개발 게이트는 변경하지 않음. 조사 범위는 접근 가능한 기획 manifest, main Git tree 전체(391 항목, truncated=false, 기준 68ae14472aa8b86643c6f946ea746831aa2ea8c7), 프로젝트 Library 전체 폴더 및 접근 가능한 과거 대화/첨부 검색. 모든 과거 대화의 실제 렌더 픽셀/첨부를 전수 열람할 수 있는 권한은 확인되지 않았으므로 전체 회수 완료로 선언하지 않는다.
## 집계 (서로 중복 가능, 단순 합산 금지)
- [D01–158 manifest](../planning/reference-images/manifest.json): 자체 설명 SVG 160개 경로(고유 160) 모두 Git tree 존재, 누락 0; 별도로 DS 비교 SVG 3개, 픽셀 PNG 4개, 기존 생명체 미리보기 WebP 1개 및 game/art/title WebP 5개 존재. 기존 SVG의 픽셀 일치/내용 재승인 아님.
- D 대화 이미지 기록 429건: 정확한 검색 문구 401건, 재구성/미검증 28건; 개별 원본 URL 및 localFile 필드 채워진 기록 각각 0. 검색 문구 단위이며 실제 이미지 수 아님. D01–18 초기 원문 전체 미확보. 기존 recoveryIndex의 대체 후보는 과거 원본으로 취급 금지.
- 외부 URL 48개(고유 48): active 15, deferred 5, historical 28; 모두 원본 바이트 미확보라는 기존 기록 보존. DS01 외부 3개는 별도 목록. 기존 참고 제외 상태 유지.
- 프로젝트 Library 기존 Design System 보드 5장, Development/STEP 01 - Title 타이틀 6장+로고 1장, Design References D110 사용자 캡처 1장 존재 재확인. Title/Build transfer의 21개 전송용 텍스트 파일은 원본 이미지로 합산하지 않음. Pixel-by-Code 휴대용 텍스트 아카이브 존재. 기존 원본의 전체 재해시 미실시.
## 실제 회수 9개
Library /VOID CARAVAN/Design References/Recovered 2026-12-02/ 에 실제 파일을 저장하고 목록/크기 재조회. 컨테이너에서 읽기·디코딩·해시 계산. 재다운로드한 Library 복사본 해시 검증은 미실시. [별도 manifest](visual-recovery-20261202.json) 및 Library recovered-manifest.json(libfile_d2cfc271dc98819180f7ef8e4bb74cba).
| 파일 | Library ID | 크기 bytes | 해상도 | SHA256 |
|---|---|---:|---|---|
| OP-01-preview-plate.webp | libfile_b319741989c081918295692b96559f18 | 2195898 | 1672×941 | 88a6aace0d96c58f3e0620cde6e86a93e8071becdd070b695f4e5a22b6c8c359 |
| OP-02-preview-plate.webp | libfile_6125172f31a48191900a9136f7a77616 | 2622990 | 1672×941 | 4cc1bb016c2de4746594fc82ca4584a01c8d1e0d55de81697cee59bbbf9db777 |
| OP-03-preview-plate.webp | libfile_1dfcabf474a48191b901e0fdc2f8a7a6 | 2614490 | 1672×941 | 087e39980cd8e094afd5fc5cd338d952b1b4084cb1d5966abffb6e65cadd777b |
| OP-04-preview-plate.webp | libfile_722f55beeb7c8191be8d748fda2afb94 | 2472068 | 1672×941 | 459526df6c9361dc126002daba453c4e23ab0e2052574141878daaf598743735 |
| OP-05-preview-plate.webp | libfile_7bbf2d37b1988191bcdfe398422d3531 | 2125844 | 1672×941 | c8dae0788eb2f598478ed84d9ec6ce238733e0571e21049974594f9ae1933f01 |
| OP-06-preview-plate.webp | libfile_71351f6003e481918683e4b21844a715 | 2113184 | 1672×941 | 9e90739c0b52283cebf03c86ee04edc7f3348c24b9696f091881beb8b74fa156 |
| creature-four-concept-sheet.png | libfile_e03452e5d34081919ef05c6028e72a36 | 1568252 | 1312×1199 | 34670b6eb36eee6048376558e56e210f298276053d0df057f37e96f781b9109f |
| early-alien-exploration-fork.png | libfile_de47e643d1bc8191b247b50cf07ec62c | 3086058 | 1024×1536 | dfddc85d55e416e584e03144d20b3f49833c128e3f3d5153b4b3031ff57ba8ca |
| OP-05-initial-mockup.png | libfile_c05a1d62ba1c81919b922b483cbfdf4a | 2400212 | 1672×941 | 6e02b567bd8e26c53cda90e94a492ce91a444c027cb55842f32e7cead29e7cb2 |
- OP-01–06은 기존 `void-caravan-opening-preview.html` (file_00000000286c8211ad26a7d87d629bd2, libfile_8e40f14ce52081919ffe7b7de9f72dc9) 의 `plates` 배열 data:image/webp;base64 6개에서 순서대로 원 바이트를 추출한 것. **이전 미리보기의 정확한 내장 이미지이며 생성 마스터 PNG 또는 최종 런타임/현재 공개 배포본이라고 주장하지 않는다.** 이미지 재인코딩 없음. HTML 자체는 기존 파일 참조 유지.
- creature-four-concept-sheet.png: file_0000000018d48211b0d8d666b0e82e2a, 원본 표시명 '네 가지 픽셀 몬스터 도감.png', 연구/선호 예시, 최종 스프라이트 아님. 기존 repo 저해상도 미리보기와 구분.
- early-alien-exploration-fork.png: file_000000002b108209b35e1d9c8ff0269f, 원본 표시명 '두 갈래 운명의 외계 탐험지.png', 초기 역사적 콘셉트; 현재 GDD로 채택하지 않음.
- OP-05-initial-mockup.png: file_0000000038b08209a8b2b94771c8dc4a, 원본 표시명 '우주의 끝을 향한 공허의 카라반.png', 초기 자막 내장 목업, 무자막 OP-05와 다른 파일.
## 외부 자료 회수 시도 및 남은 항목
- D47 실제 표시 출처 URL REF-22~26 다섯 건 + DS01-R01~03 세 건에 직접 HTTP 다운로드 요청: 8/8 연결/DNS 오류, 파일 0. REF-24 별도 다운로드 경로도 실패. 나머지 URL을 이번에 개별 재요청한 것은 아님. 공개 재호스팅 권리 미확인. 새 대체 이미지/크레딧 유료 재검색은 하지 않음.
- 원본 URL이 없는 429건은 동일 이미지인지 판단할 근거가 없어 검색 결과로 대체하지 않음. DS03/05/06/07에서 보여준 외부 예시와 IR/개발 세션의 일부 이미지 및 인라인 UI 도식은 미확보 유지. 이전 대화에서 언급된 추가 오프닝 스킵 UI/전환 영상, 초기 타이틀 비교, 개발 스크린샷의 정확한 파일도 이번에 회수하지 못함. 파일 이름/기존 출처는 후속 회수 단서이며 실제 파일 확보가 아님.
- [VISUAL_ARCHIVE_POLICY](VISUAL_ARCHIVE_POLICY.md) 규칙으로 향후 원본·도식·예시를 제시와 동시에 보존. 기존 데이터는 삭제하지 않고 정확한 회수 근거만 추가한다.
