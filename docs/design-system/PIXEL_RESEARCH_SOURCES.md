# CHAR-PIXEL-02 — 원문·출처·페이지 매핑
2026-12-03. [규범](NATIVE_PIXEL_CHARACTER_STANDARD.md) / [QA](CHARACTER_PIXEL_QA_TEMPLATE.md).
제목: VOID CARAVAN 네이티브 픽셀 캐릭터 제작 심층 리서치.
- MD deep-research-report (5).md, 첨부 file_0000000019dc8209a4db202cc45e0a2b, 본문 열람. 내부 cite/image 토큰은 공개 URL 아님.
- PDF VOID CARAVAN 네이티브 픽셀 캐릭터 제작 심층 리서치.pdf, 첨부 file_00000000eec48209a936b8d42cecb127, 15쪽 본문 및 제공된 1쪽 이미지 확인. pp.14–15 실제 출처 URL 확인. MD/PDF 핵심 결론·규범·Gate·QA·V06 가설 일치. 일부 MD 이미지 토큰은 PDF에서 생략/정적 표시.
- [기존 Library 보고서 링크](https://chatgpt.com/library?file_id=libfile_edfbaa6aa38481918db758d17d705144&account_id=personal)는 이전 기록, 첨부와 바이트 동일성 미검증. 첨부 원문은 대화에서 열람했으나 원시 바이트/해시/별도 Library 업로드 도구 없음. SOURCE_ARCHIVE_PENDING. 규범 RESEARCH_INTEGRATED와 원본 보존 상태 구분. 이 문서는 원문 바이트 사본이 아닌 자체 요약/매핑.
- PDF p.1 네 삽화: 클러스터/픽셀 조형, 걷기 프레임, subpixel 관련 튜토리얼 및 캐릭터 비교. 큰 형태/경계/움직임 교육 참조. 작은 글자 전부/직접 이미지 URL/권리 미확인. 외부 삽화 공개 재호스팅 금지. pp.2–3 cluster ASCII, pp.4–5 face topology, p.6 walk 도식은 설명용이지 절대 템플릿 아님.
- MOREUM Ptcq9IxqBUQ 및 @projectmoreum/shorts 실제 스트림/연속 프레임 미확인. PDF 인용 5 Internal Error. 이전 Work 스틸 관찰과 원본 격자/팔레트/시간 검증 구분.
- 아래 URL은 PDF에서 추출(UTM 제거); 이번 작업에서 링크 응답/논문 전문/라이선스 재검증 안 함. Stanford/Animation Mentor는 보고서 언급 있으나 PDF 목록 정확한 별도 URL 없음.

| ID | 근거 | PDF 인용 | URL |
|---|---|---|---|
| R01 | A Gerstner et al. Pixelated Image Abstraction NPAR 2012 | 1,6,15,28,32,35 | https://cragl.cs.gmu.edu/pixelate/ ; https://diglib.eg.org/items/b03015e5-e544-4c41-8225-262c073fbfbc ; https://gfx.cs.princeton.edu/pubs/Gerstner_2012_PIA/ |
| R02 | B cure The Pixel Art Tutorial 2010 | 2,7,8,9,10,36 | https://pixeljoint.com/forum/printer_friendly_posts.asp?TID=11299 ; https://pixeljoint.com/forum/forum_posts.asp?TID=11299 |
| R03 | B Saint11 Pedro Medeiros Pixel Art Tutorials | 3,16,19,22 | https://saint11.org/blog/pixel-art-tutorials/ |
| R04 | B Lospec hue shifting | 11,34 | https://lospec.com/pixel-art-tutorials/tags/hueshifting ; https://lospec.com/pixel-art-tutorials/pixel-art-quicktip-hue-shifting-by-endesga |
| R05 | A Internal Face Features Induce Spatial Frequency Preference for Human Face Processing | 12,14,31,38 | https://doi.org/10.1371/journal.pcbi.1000329 ; https://pmc.ncbi.nlm.nih.gov/articles/PMC2653192/ |
| R06 | A Brain regions involved in processing facial identity and expression are differentially selective for surface and edge information | 13,17 | https://pmc.ncbi.nlm.nih.gov/articles/PMC4077631/ |
| R07 | B ACMI Disney animation education | 18,37 | https://www.acmi.net.au/education/school-program-and-resources/disney-the-magic-of-animation-education-resource/ |
| R08 | B Monmouth Movement: Walk Cycle | 20,21 | https://animation.monmouth.edu/instruct/animation/walk-cycle/ |
| R09 | B Toon Boom 12 Principles | 23,33 | https://helpcentre.toonboom.com/hc/en-ca/articles/57087608774931-About-the-12-Principles-of-Animation |
| R10 | A Godot 4.5 multiple resolutions | 24,27,30 | https://docs.godotengine.org/en/4.5/tutorials/rendering/multiple_resolutions.html |
| R11 | A Godot CanvasItem | 25 | https://docs.godotengine.org/en/stable/classes/class_canvasitem.html |
| R12 | B Saint11 Consistency | 26 | https://saint11.org/blog/consistency/ |
| R13 | 공식 Aseprite 기능 | 29 | https://www.aseprite.org/ |
| R14 | TU Berlin CG publications 일반 목록 | 4 | https://users.cg.tu-berlin.de/publications |
| R15 | MOREUM 접근 실패 | 5 | Internal Error; https://www.youtube.com/shorts/Ptcq9IxqBUQ ; https://www.youtube.com/@projectmoreum/shorts |
| R16 | Work 스틸 연구 | 내부 filecite | [기존 지침](PIXEL_FACE_READABILITY.md) |
| R17 | C 보고서 프로젝트 제안 | 자체 | 사용자 제공 MD/PDF pp.1–14 |

| PDF 페이지 | 적용 |
|---|---|
| 1–2 | 저해상도 feature abstraction, A/B/C, 코드 재현: M01/M03/M05/M13 |
| 2–4 | cluster/jaggy/banding/pillow/AA/dither/value/hue/outline: M03/S01/S02/S04/S05/O01–03 |
| 4–6 | 얼굴/SD/헤어/장비/표정/blink: M04/S03/S06/Gates C,D,F |
| 6–7 | 12 principles/walk/pivot/idle/run/attack/pet: M07–09/S07/S09/S10/G,H |
| 8–9 | 해상도/Godot/카메라/기기/pixel-map-first: M05/M10/M11/M13/O04/O05 |
| 9–11 | V06 가설/Gates A–J/10 평가항목 |
| 11–12 | 15 MUST/10 SHOULD/5 MAY 전수 매핑 |
| 13–14 | 21문항 QA/권리/최종 원칙 |
| 14–15 | 출처 URL |
얼굴 지각 논문은 픽셀 좌표법 직접 연구 아님. 32/48/64/96/128, 3–4등신, 2–3 mass, 6표정 등은 프로젝트 적용/후보. V06 정밀 계측 전 가설. 보고서 32/48 V1은 레포 CHAR01-V03 대응.
