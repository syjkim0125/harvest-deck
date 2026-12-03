# CHAR-PIXEL-02 — 원문·출처·페이지 매핑
2026-12-03. [규범](NATIVE_PIXEL_CHARACTER_STANDARD.md) / [QA](CHARACTER_PIXEL_QA_TEMPLATE.md).
제목: VOID CARAVAN 네이티브 픽셀 캐릭터 제작 심층 리서치.
- MD deep-research-report (5).md, 첨부 file_0000000019dc8209a4db202cc45e0a2b, 본문 열람. 내부 cite/image 토큰은 공개 URL 아님.
- PDF VOID CARAVAN 네이티브 픽셀 캐릭터 제작 심층 리서치.pdf, 첨부 file_00000000eec48209a936b8d42cecb127, 15쪽 본문 및 제공된 1쪽 이미지 확인. pp.14–15 실제 출처 URL 확인. MD/PDF 핵심 결론·규범·Gate·QA·V06 가설 일치. 일부 MD 이미지 토큰은 PDF에서 생략/정적 표시.
- 기존 Library 보고서 링크는 역사 기록. 이번 첨부 MD/PDF 원본 및 PDF 내장 이미지 4장, ZIP, 매니페스트를 별도 Library 보존하고 재다운로드/해시 검증 완료: SOURCE_ARCHIVE_VERIFIED. [실제 파일 및 해시](PIXEL_RESEARCH_ARCHIVE.md). 이 문서는 원문 사본이 아닌 자체 요약/매핑.
- PDF p.1 네 삽화: 클러스터/픽셀 조형, 걷기 프레임, subpixel 관련 튜토리얼 및 캐릭터 비교. 큰 형태/경계/움직임 교육 참조. 작은 글자 전부/직접 이미지 URL/권리 미확인. 외부 삽화는 내부 Library에 추출 보존 완료, 공개 재호스팅 없음. pp.2–3 cluster ASCII, pp.4–5 face topology, p.6 walk 도식은 설명용이지 절대 템플릿 아님.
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

## MOREUM 장면으로 시안 비교하기

아래 관찰은 대표 스틸 한 장씩에서 확인했다. 질문은 해당 장면을 제작할 때 쓰는 예시다. 원본 격자, 팔레트 수, 프레임 시간은 이 자료에서 측정하지 않았다.

<a id="moreum-camp"></a>

**여러 인물의 행동 구분 · 《론 셰프》 야영지**  
모닥불 왼쪽의 두 인물은 가깝게 서 있지만, 뒤 인물의 머리는 높고 앞 인물은 몸을 낮춰 불 쪽으로 기울인다. 따뜻한 조명을 함께 받아도 두 자세를 따로 읽을 수 있다. [공식 야영지 스틸](https://www.projectmoreum.com/way_page/img/game02_s06.jpg)

**시안에서 볼 질문**　같은 작업등 아래 승무원 셋을 놓았을 때, 이름표를 가려도 누가 작업 중이고 누가 지켜보는지 자세로 짚을 수 있는가?

<a id="moreum-companion"></a>

**동료와 작업 공간 · 《론 셰프》 릴리와 삐빅**  
릴리의 발은 지면에 닿고 오른쪽 로봇의 밑면은 떠 있다. 두 몸 사이로 배경이 보여 다리와 부유 장치의 외곽을 각각 따라갈 수 있다. [해당 스틸](https://i.ytimg.com/vi/nFEnX8tBg8w/hq2.jpg) · [원본 쇼츠](https://www.youtube.com/shorts/nFEnX8tBg8w)

**시안에서 볼 질문**　탐사자가 도구를 뻗은 순간에도 손과 작업면의 접점, 곁에 있는 펫이나 드론의 위치를 각각 짚을 수 있는가?

<a id="moreum-costume"></a>

**장비 교체 뒤 동일 개체 식별 · 《셔터냥》 코스튬**  
다섯 의상은 어깨 폭과 머리 윤곽을 크게 바꾼다. 가운데 파란 모자와 옆의 빨간 후드를 비교하면, 천이 얼굴을 감싼 모양이 달라도 코·입·양옆 수염의 배열에서 같은 고양이가 보인다. [공식 코스튬 비교 스틸](https://projectmoreum.com/way_page/img/game01_s07.jpg)

**시안에서 볼 질문**　기본형과 장비형을 같은 높이로 놓으면, 두 모습이 같은 승무원·펫·드론임을 어떤 특징으로 알아볼 수 있는가?

[전체 33편 비교와 공식 스틸 보관본](https://chatgpt.com/library?file_id=libfile_b31a451fd3f08191a657cb14639f0752&account_id=personal) · [캐릭터별 스틸과 출처 CSV](https://chatgpt.com/library?file_id=libfile_6d8568c8b9dc8191abf5c6ffc292b974&account_id=personal) (릴리 장면은 `릴리/삐빅과 함께 선 모습.jpg`)

<a id="artis-impact"></a>

## 《아르티스 임팩트》의 필드 연기와 만화 컷

Mas는 RPG Maker MV에서 게임을 제작하고 Aseprite로 대부분의 아트·애니메이션·스프라이트를 그렸다. 프레임별 손그림과 대화 중 나타나는 만화 컷을 함께 쓰는 작품이다. 소개 쇼츠의 원본 도트 격자와 프레임별 지속 시간은 미확인이다. [사용자가 고른 쇼츠](https://www.youtube.com/shorts/Lw8jWyo8Cug) · [제작자 FAQ](https://www.artisimpact.com/fqas.html) · [개발자 인터뷰와 만화 컷 사례](https://www.nettosgameroom.com/2025/06/artis-impact-exclusive-interview-with.html) · [퍼블리셔의 제작 소개](https://newsroom.smilegate.com/eng/1753943400)

**보이드 카라반 적용 예시**　“단말기를 보던 승무원이 소리를 듣는다.” 필드에서는 단말기를 내려다보는 자세, 시선이 먼저 옆으로 향하는 순간, 어깨까지 돌아간 자세를 같은 표시 높이에 놓는다. 고개 각도에 맞춰 볼과 먼 눈의 폭을 다시 잡고, 착용 중인 렌즈도 같은 방향으로 돌린다. 드론이라면 센서가 소리 쪽을 찾고 본체가 뒤따르는 두 자세로 같은 상황을 표현할 수 있다.

- **정지 포즈 승인 후 키포즈·타이밍 검토(M07).** 효과음과 대사를 끄고 실제 크기로 재생한다. 관찰자가 반응의 계기와 방향을 짚는지 본다. 동작이 한 번에 홱 돌아간 것처럼 보이면 중간 자세의 유지 시간을 먼저 비교한다. 스카프 끝처럼 늦게 따라오는 부위는 몸의 회전이 읽힌 뒤 조정한다.
- **필드와 초상의 역할 검토(O04).** “누가 어디를 봤나?”는 전신 포즈로 전달한다. “그 대상을 알아보고 안도했나, 경계했나?”가 이야기 전개에 중요하고 필드 크기에서 두 감정이 비슷해 보이면 초상이나 만화 컷을 후보로 비교한다. 컷 전후의 시선 방향과 캐릭터 표식이 이어지는지도 본다.

위 자세와 타이밍은 우리 게임의 연출 예시다. 장면의 의도에 맞춰 포즈 수와 컷 사용 여부를 고른다.
