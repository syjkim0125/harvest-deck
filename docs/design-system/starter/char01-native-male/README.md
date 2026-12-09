# CHAR-01 native male pixel study v1 — 연구 시안
2026-12-02. 사용자 요청: 승인한 B-3 기반 남녀 원화 및 픽셀풍 참고 시안 보존, 실제 게임용 코드 기반 픽셀 제작 방식 실험. [CHAR-01](../CHAR-01.md) B 모듈형 방향 유지. 이번에는 남주부터 진행. 실제 해상도·골격·최종 아트 및 STEP03 구현 승인 아님.

## 시각 원본 및 참고 자료
- 기존 B-3 기반 남녀 회화 원화: CHAR01-V01 (기존 CHAR-01 기록).
- CHAR01-V02: 사용자 “좋은데? 이것도 저장해놔.” 승인한 픽셀풍 생성 참고 보드. 1448×1086 PNG, 1991109 bytes, SHA256 32e60f80aaa43d22d254f6b8c43b882bc589edeea23746e27b9a2760a771c597, generation ID 98ef3c32-0950-4d59-be42-b73d0c489c1c. Library /VOID CARAVAN/Design System/Starter Characters/CHAR-01-pixel-style-reference.png, libfile_7d8c11d7f878819190f1fc2104c0a9ee. 참고 보드 자체는 생산용 픽셀 시트/파츠 아님. 승인된 스타일 방향과 구체 런타임 아트 수용 구별. 원화 및 픽셀풍 시안은 시각 참고만; 실제 픽셀 코드는 원본 읽기/축소/AI 이미지 생성 없이 손으로 정의한 좌표와 팔레트로 렌더.
- CHAR01-V03: [자체 코드 기반 비교 PNG](captain_male_comparison.png) 및 [걷기 GIF](captain_male_walk_preview.gif), Library Starter Characters/CHAR-01-male-native-comparison.png, libfile_7b58f6b3085c819183066643fa85be04; CHAR-01-male-walk-preview.gif, libfile_746e84dc0f4081918bca2c47b971a223. 실제 바이너리 repo 및 Library 보존.

## 제작 규격 (후보)
32×32, 48×48 네이티브 RGBA 셀. 48-unit 구성 좌표를 각 격자에 직접 래스터화; 48px 원본을 32px로 축소한 것이 아님. 48px 디테일 분기. 행 front/right/back/left (left는 right 반전, 장비 비대칭 추후 검토). 열 idle0/idle1/walk0..3. 24셀/해상도, 총 48셀. Pivot은 JSON 참조. 레이어 순서 legs/body/head/hair/gear/scarf; 6개 파츠는 합성 가능하지만 실제 헤어/옷 교체 옵션·공통 리깅·체형·다종족 호환 구현 완료 아님. 모든 프레임 투명 배경, nearest 정수 확대는 미리보기만. 쿼터뷰 실제 가독성 및 동작의 자연스러움은 미검증. 48px 우선 비교 추천, 최종 게임 해상도 확정 아님.

## 재현 및 검증
[전체 ZIP](CHAR-01-male-native-pixel.zip) (103093 bytes, SHA256 b5715a048ee97dc6d07fb597153b295dfc915a68515ff8f79e741645e1255bde)에는 네이티브 PNG 2장/단독 정면 2장/12개 레이어 PNG/2개 인덱스 픽셀 JSON/비교 PNG/GIF/코드/검증/requirements/manifest 총 24개 파일 포함. Library /VOID CARAVAN/Design System/Starter Characters/CHAR-01-male-native-pixel.zip, libfile_86406f67eb988191ae460ef60656b33c. [manifest](manifest.json) 파일별 해시, 크기 및 규격. [renderer](draw_captain.py), [검증](verify_captain.py), [Pillow 12.3.0](requirements.txt) 별도 Git 보존. ZIP을 별도 작업 폴더에 풀고 다음 수행:
```sh
python -m pip install -r requirements.txt
python verify_captain.py
python draw_captain.py --out ./reproduced
```
미리보기 보드 재생성에는 DejaVuSans 및 DejaVuSans-Bold 시스템 폰트 필요(폰트 파일 미포함, 실제 게임 폰트 승인 아님). 로컬 검증 PASS: 두 크기/24셀, renderer RGBA=시트/정면, 레이어 합성=시트, JSON 복원=시트, 0/255 alpha, 방향별 4개 걷기 포즈 구분. 실제 모션 평가·Godot·모바일·프레임 타이밍 및 사용자 최종 수용 NOT_RUN. [32px 시트](captain_male_32_sheet.png), [48px 시트](captain_male_48_sheet.png).
후속: 사용자 생김새 차이 지적에 따라 시각 승인 보류. 승인 SD를 먼저 제작한 후 남주 64/96px 정지 포즈 비교·정체성 수정부터 진행. 이후 여주 동일 격자/레이어, 파츠 교체 및 추가 방향/idle/walk 검증. 시작 펫/함선 상세 시안은 별도. 기존 STEP03 잠금과 DEV 게이트 유지.


## CHAR-PIPELINE-01 — 캐릭터 기본 제작 순서 (2026-12-02 승인)
[필수 캐릭터 제작 Flow](../../CHARACTER_PRODUCTION_FLOW.md): 원화/정체성 → SD/게임용 단순화 시안 및 방향 승인 → 코드 기반 네이티브 정지 포즈(주인공 64/96px 비교 후보) 및 외형 확인 → 모델시트/파츠 → 필요한 애니메이션 → 기술/시각 QA 및 VISUAL-ARCHIVE-01 보존. 이미 승인된 동일 SD 재사용 가능. SD는 역할별 조절, 실제 픽셀은 직접 좌표/색 코드 또는 생성형 AI·자동 축소(DEV-027), 어느 쪽이든 같은 게이트와 사용자 승인. CHAR-01 32/48px v1 기술 PASS이나 생김새 차이 사용자 지적, 시각 승인 보류/연구 보존. 다음 SD→64/96 정지 포즈 비교부터. 새 시안/런타임/DEV 승인 아님.
