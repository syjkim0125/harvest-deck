# STEP 01 — ART-POLICY-01 실제 적용 작업 명세 (TITLE-HQ-01)
2026-12-01 사용자 승인: 3번 타이틀의 선명도 개선, PC 4K급 업스케일, 무손실, 모바일 별도, Retina 검증, 로딩 최적화. 현재 STEP 01의 수정 요청이며 사용자 최종 수용 아님.
공통 필수 규칙: [ART-POLICY-01](../ART_ASSET_PIPELINE.md).

## Baseline (PR #40)
- 공개 merge f646a087ff40c0b9a3b2120fcaa294ad56607090, deploy run 46570043927 success. 사용자가 실제 타이틀 실행 성공을 보고했으나 화질 저하 피드백. 원본 wallpaper #3 generation f2655e10-bba6-42fd-90d1-4441ccc7dd33 (1672×941), 현재 가로 1440×810 ~292408 bytes / 세로 768×1366 ~96914 bytes. 기존 파생본은 손실 WebP.
- game/src/title.gd: 두 배경 preload, cover + linear, 가로/세로 분기. game/project.godot canvas_items/expand. export_presets.cfg all_resources. PCK에 전체 에셋 전송 가능. 기존 4K/Retina/첫 화면 전송량 실측 미완료.
- B-3 및 다른 원본 보존, 3번 구도와 합성 로고 유지. 3번은 시험 적용이며 영구 확정 아님.

## 작업 순서
- [ ] 승인 원본 실제 파일/sha256 확보, 원본과 이전 배포 파생본 보존. 재생성으로 그림 변경 금지.
- [ ] PC 3840×2160 lossless WebP 마스터급 파생본과 1920×1080/2560×1440 후보를 원본에서 직접 제작; 모바일 기존 세로 구성 기준 1080×1920/1440×2560 별도 제작. 기존 색감·제목·함선·여행자·지평선 유지. 무리한 확대 및 손실본 재압축 금지. 원본 기반 보간이면 그 사실 명시.
- [ ] PNG 비교 및 픽셀 무손실 검증, 해시/크기/가공 도구/파라미터/출처 매니페스트 기록. 고품질 기준 우선, 실제 바이트에 따라 tier 선정.
- [ ] game/src/title.gd: 현재 방향 fallback만 우선 선택, 화면 물리 픽셀에 맞는 HQ 요청/교체. 중복 preload 제거, 방향 변경/실패/race 처리, UI 입력 유지.
- [ ] game/export_presets.cfg + .github/workflows/m1.yml: 외부 HQ 에셋을 PCK와 분리하여 버전 해시 URL로 배포하고, 기존 사용하지 않는 타이틀 후보도 export 제외 여부 검증. native fallback 보존. 현재 웹 공개 빌드 경로와 build-info 유지.
- [ ] game/project.godot hiDPI 명시/실제 canvas 검증; 기존 flight 화면 크기와 저장/입력 회귀 금지.
- [ ] game/tests/test_title.gd / capture_title.gd / web_landing.mjs 또는 별도 test_title_hq.mjs: 공통 QA 표에 따라 디스플레이·네트워크·메모리·failure fallback·기존 저장/Continue 회귀. 실제 캡처와 전송량/시간 증거 artifact 업로드. 변경 전후 동일 조건 비교.
- [ ] 별도 STEP01 HQ PR(기존 관련 PR 확인, 중복 금지), exact-head CI 성공 및 렌더 검토 → main 병합 → 실제 공개 배포 SHA/에셋/일반 타이틀 실행 확인 → 사용자에게 검증된 플레이 링크와 화질/로딩 변화 전달.

## 완료 조건
공통 표준의 모든 필수 게이트 충족. 사용자가 이전 버전보다 선명해졌는지 직접 확인해야 한다. 4K/Retina와 로딩 개선은 실측 후에만 완료로 표시. STEP 02 및 다른 기능 변경 금지. 현재 문서 등록 단계이며 HQ 이미지/코드/테스트/배포 아직 NOT_RUN.


## 구현 후보
원본 PNG SHA256 7edc948ea76515f9ed68799cab72e1d41545d7c51550d9d87ec0878c7651ed50; 픽셀 동일 lossless WebP source SHA256 79666dbe1647b519dcd10059b2070892529babdc1b20e8f2fed59cd0f5b122d0, Git blob d01523f63c8f46c01256cbbae66dde0e83bc7a8f. 재현 가능한 Pillow Lanczos 파생 생성 및 decoded pixel 비교, PCK 밖 선택 다운로드 구현 후보. 원본 기반 보간으로 네이티브 4K 디테일은 아님. 실기기 Retina, baseline/cold/warm 반복 계측, 실제 CI/배포 검증은 아직 미완료.
