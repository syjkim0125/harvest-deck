# CHAR01-V06 — Work 지침 기반 픽셀 클러스터 재설계 (시각 불합격 — 연구 보존)

## 2026-12-03 현행 캐릭터 픽셀 기준
[CHAR-PIXEL-02](../../NATIVE_PIXEL_CHARACTER_STANDARD.md) · [출처](../../PIXEL_RESEARCH_SOURCES.md) · [QA](../../CHARACTER_PIXEL_QA_TEMPLATE.md) 필수 열람. pixel-map-first, code-reproduced; Gate A–E 정지 승인→F 표정→G 키포즈→H 애니메이션→I 파츠→J 런타임. 아래 과거 code-first/파츠 우선 기록은 역사. V04 SD 승인 유지, V06 시각 불합격 보존. 다음 남주 한 명/한 방향/한 포즈 Gate A. 기존 DS/DEV 게이트 유지.


## 2026-12-03 캐릭터 디자인 필수 확인
[CHAR-DESIGN-GATE-01](../../CHARACTER_DESIGN_GUIDELINES.md)을 먼저 열고 연구 편입 상태·최신 피드백·세션 확인표를 기록한다. V04 SD 승인 유지, V06 사용자 “모든게 뭉개저서 기괴해”로 HUMAN_REJECTED (시각); 기술 PASS 별도. 이전 검토 대기는 당시 기록. V03/V05/V06 최종 에셋 사용/미승인 파츠·모션 확장 금지, 기존 시안 보존. 얼굴·고글 지침은 기존 등록, 심층 리서치 규범 편입 완료(RESEARCH_INTEGRATED); 원본/참고 이미지 Library 재다운로드 및 SHA-256 검증 완료(SOURCE_ARCHIVE_VERIFIED). 기존 승인 및 DEV 게이트 유지.

2026-12-02. 사용자: “워크에서 지침 확인해서 업로드했거든? 확인하고 다시 작업해바”. CHAR01-V04 승인 SD 유지. V05 외형 불만족으로 정지 포즈 재제작. [CHAR-01](../CHAR-01.md), [캐릭터 제작 Flow](../../CHARACTER_PRODUCTION_FLOW.md), [이전 V05](../char01-sd-native/README.md).
## Work 원본 및 근거 범위
- VOID-CARAVAN-pixel-character-guide.html, Library libfile_b31a451fd3f08191a657cb14639f0752, file_00000000b7fc821283282fbf37e22835, 1111644 bytes, SHA256 727b5afefcf7c5075d0b01a25d1e9ddf8e05507e9989b32f50b42052885e1b7b. 실제 HTML 원본 읽기, 내장 이미지 확인. 론 셰프 단체 식사/야영지 및 셔터냥 공식 이미지 각 700x400; 기존 CHAR01-V05 비교 보드 1220x1110, 일반 17편+쇼츠 16편 대표 스틸 및 메모. 은화 쇼츠 Ptcq9IxqBUQ의 내장 공개 스틸은 120x90, 영상 연속 프레임이나 원본 스프라이트 격자/색 수/시간 미확인. 별도 초기 MOREUM 레퍼런스 HTML libfile_7c2ed2a415d88191a78e8b3000cb437b. 출처 및 제3자 이미지 원본은 기존 비공개 Library에 유지; 공개 GitHub 재호스팅하지 않음. 새로운 영상 다운로드, 유료 크레딧 사용 없음.
- 실제 확인된 원칙: 머리/몸/발 큰 실루엣, 고글 프레임/렌즈와 머리카락 큰 덩어리, 스카프·의상 넓은 명암, 불필요한 작은 점 제거, 얼굴/발 가독성, 동일 높이에서 실루엣 구분, 배경 대비. 표정과 방향/피벗/접촉 이벤트/펫 반응은 추후 모션 실험. 외부 작품 캐릭터를 복제하지 않음. Work 문서가 제안한 규칙과 실제 영상 검증을 구분.
## 구현
원화/SD 이미지로부터 자동 축소·트레이싱하지 않고 수동 좌표/팔레트/폴리곤/선/점 정의, 64-unit 구성 격자에서 64/96 각 네이티브 정수 래스터화. 96에서 제한적 눈/재질 강조. V05 대비 얼굴·헤어/고글 큰 클러스터, 단순화된 장비, 64는 투명 포함 29색 / 96은 30색(기존 V05 44/51색). 네 정지 포즈 (male/female 64/96), 원본 1× 및 동일 192px nearest 확대 비교, 어두운/밝은 배경. 기존 승인 SD 및 v05 보존. 실제 게임 배경 합성/회색조·모션·피벗·레이어 호환·실기기 검증 아직 NOT_RUN. 시각적 만족/해상도 확정 대기; 64/96 모두 후보. 다음 사용자 수용 후 방향/파츠/동작, Work 첫 루프 발 고정→도구 꺼내기→접촉→펫 반응→복귀를 실제 승인된 단계에서 검증.
## 보존 및 재현
[제작 코드](draw.py), [검증](verify.py), [비교 코드](compare.py), [manifest](manifest.json), [ZIP](CHAR01-V06-source.zip) (24444 bytes, SHA256 439defa3515ebbea63fcb98b46bc4439b8dbe295890ea9fbb76725cf16f6c582), 4 PNG와 4 JSON, 의존성 포함. ZIP 풀고 python -m pip install -r requirements.txt; python verify.py; python draw.py --out reproduced. 검증 네 이미지 모두 RGBA renderer=PNG=JSON 복원, alpha 0/255, 규격 PASS. 비교 보드는 승인 SD 파일과 V05 네 PNG 및 시스템 DejaVu 글꼴 필요: python compare.py --reference /path/to/SD.png --old /path/to/v05. 원본 참고 이미지는 비교 코드에서만 읽음. 비교 보드 Library /VOID CARAVAN/Design System/Starter Characters/CHAR01-V06-comparison.png, libfile_5b73b89c6ef88191b5452e2429303754, 1240x1000, 263086 bytes, SHA256 c9b61e6309e8386f134a010951138a0995cd54fcd371c365511a46a33a4c3002. 소스 ZIP Library libfile_8c00fd79e90c819199ca9236acac98d6. 원본 업로드 성공/로컬 해시 확인; Library 재다운로드 재해시 미실시. GitHub 9개 blob 원본 일치. STEP03 개발 승인 아님, 게임 코드·배포 변경 없음.
