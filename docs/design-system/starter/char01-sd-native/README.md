# CHAR01-V05 — SD 기반 남녀 네이티브 픽셀 비교
2026-12-02. SD 시안 승인: 사용자 “SD 시안 승인. 이 외형을 최대한 유지해서 코드로 직접 64px·96px 네이티브 픽셀 캐릭터를 제작하고 비교해줘. 원본과 코드도 모두 보존해.” CHAR01-V04를 승인된 SD 시각 기준으로 확정. V05는 정지 포즈 비교 시안이며 외형·런타임 해상도 승인은 아직 대기. [CHAR-01](../CHAR-01.md), [SD 원본](../CHAR-01-SD-v1.md), [CHAR-PIPELINE-01](../../CHARACTER_PRODUCTION_FLOW.md), [PIXEL-ART-01](../../PIXEL_BY_CODE.md), [VISUAL-ARCHIVE-01](../../VISUAL_ARCHIVE_POLICY.md).

## 제작
SD 원본 1536×1024 실제 열람, SHA256 3f928558012da790beac1fd016ae605397a3c568d2112f737a6499d467788a93 확인. 96-unit 구성 좌표의 수동 정의 폴리곤/선/점/팔레트를 각 64px 및 96px 정수 격자에 직접 래스터화. 스프라이트 렌더러는 원본 이미지를 읽지 않으며 AI 이미지 생성/다운샘플/자동 추적 사용 없음. 96px 추가 명암/눈/장식 디테일. 남성 짧은 헤어, 여성 포니테일, 고글, 스카프, 크림 셔츠, 장비와 부츠, 3/4 정지 포즈. 비교 보드만 SD 원본을 크롭하여 표시; 같은 192px 정수 배율 및 네이티브 1×.
## 결과
| 캐릭터 | 네이티브 PNG | 팔레트(투명 포함) | 기술 검증 |
|---|---|---:|---|
| 남 64 | [PNG](captain_male_64.png) | 44 | PASS |
| 남 96 | [PNG](captain_male_96.png) | 51 | PASS |
| 여 64 | [PNG](captain_female_64.png) | 44 | PASS |
| 여 96 | [PNG](captain_female_96.png) | 51 | PASS |
검증: 코드 렌더 RGBA=PNG=인덱스 JSON 복원, 크기 정확, alpha 0/255, 외곽 클리핑 없음. 실제 Godot/모바일/카메라/피벗·파츠/애니메이션 및 최종 시각 수용 NOT_RUN. 96px가 눈/재질을 표현하기 유리하나 원화와 얼굴·헤어 차이가 남을 수 있어 사용자 검토 필요. 런타임 크기 결정 아님.
## 원본 보존
- [manifest.json](manifest.json): 원본 SD 해시, 모든 파일 SHA256/크기. 
- [제작 코드](draw_sd_captains.py), [검증](verify_sd_captains.py), [비교 보드 코드](build_comparison.py), [의존성](requirements.txt), [소스 ZIP](CHAR-01-SD-native-source.zip) (네 PNG와 네 JSON, 코드 포함, 31979 bytes, SHA256 e17edc02c72a26a4588673ae17158307bbd17eebfd5602d1fa60496ccde5f2ca). GitHub blob 바이트 일치 확인.
- Library /VOID CARAVAN/Design System/Starter Characters/CHAR-01-SD-native-comparison.png, libfile_41a6679424408191b9861eeccf201847, 1220×1110 PNG, 326109 bytes, SHA256 ebdc44acf2794e3c3e227c8ea188d5de19c2be9fca7ba898423ce95c2f5f6614. 비교 보드 원본은 Library 저장(리포에 보드 PNG 미커밋).
- Library 전체 ZIP CHAR-01-SD-native-pixel-study.zip, libfile_f79852afc7ec8191b311f4274a13dda4, 352926 bytes, SHA256 3a9cdad86858dd1223d6233772a77c2805c866410aea3f6c08aa8f04a8bb8e7d, 비교 보드 포함. 소스 ZIP도 libfile_5be2b145e5c0819180f3588e9b350c84 보존. 승인 SD 원본 libfile_d9646ff030588191a13ab59e2e7e6305 유지. Library 업로드 성공, 재다운로드 해시 검증 미실시.
## 재현
소스 ZIP 풀기 → `python -m pip install -r requirements.txt` → `python verify_sd_captains.py` → `python draw_sd_captains.py --out ./reproduced`. 비교 보드는 승인 SD PNG와 DejaVu 시스템 폰트가 있는 환경에서 `python build_comparison.py --reference /path/to/CHAR-01-SD-captains-v1.png`. 원본 읽기는 보드 생성에만 사용. 폰트 파일 미포함.
## 다음
사용자 비교·외형 피드백 후 수정/해상도 방향 승인 → 필요한 방향과 파츠 → 모션. 32/48px 이전 연구 보존. STEP03 잠금/기존 DEV 게이트 유지. 게임 코드·배포 변경 없음.
