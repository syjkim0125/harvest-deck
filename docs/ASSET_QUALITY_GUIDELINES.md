# 공통 아트 에셋 제작·최적화 지침 — ASSET-QUALITY-01
2026-12-01 사용자 승인: 이후 에셋도 동일 방식으로 처리. 현재 STEP 01만 구현; 후속 단계 승인 아님.

## 제작 및 원본
- 승인된 원본을 보존하고 원본 파일·생성 ID·해시·라이선스·버전·파생 작업을 기록. 구도/색감/로고/캐릭터 정체성 임의 변경 금지.
- 핵심 회화적 타이틀/로딩/배경은 4K급 마스터(3840×2160 목표), 세로는 별도 1440×2560 목표. 원본이 작으면 고품질 보간+절제된 샤프닝, 확대는 실제 신규 디테일 복원이 아님. 생성형 재해석/과도한 샤프닝 금지. 원본과 100% 확대 비교.
- 실제 화면 비율과 물리 픽셀(DPR)을 고려해 1x/2x, 모바일 별도 파생본. UI/로고는 가능하면 독립 벡터/투명 무손실, 스프라이트는 정수 배율/nearest; 회화적 아트는 linear/mipmap 검토. 모든 에셋을 4K로 만드는 정책이 아님.
- 핵심 아트 무손실 WebP/PNG, 픽셀 아트 무손실, 2D 핵심 아트 VRAM 손실 압축 금지. 큰 환경 에셋은 시각 비교 후 승인된 손실 예외만. Godot import lossless, size limit/필터/alpha 확인.

## 전송·메모리
- 초기 표시용 경량 이미지, 화면에 맞는 HQ 1장만 비동기 요청. 이미 보이는 화면과 입력 유지; 실패 시 fallback 유지. 회전/resize에서 이전 응답 무효화, 중복 요청 제한.
- Web: 대형 HQ 파일을 초기 PCK 밖의 버전/해시 기반 경로로 분리. preload를 runtime load로 바꾸는 것만으로는 PCK 전송량이 줄지 않는다. 사용하지 않는 대형 마스터/후보/다른 비율을 초기 패키지에서 제외. 캐시 무효화는 콘텐츠 또는 빌드 버전 기반.
- 목표 예산: 초기 타이틀 경량 300KB 데스크톱/100KB 모바일 내외; HQ 데스크톱 1–2MB, 모바일 0.5–1MB 희망 목표, 실제 무손실 결과가 더 크면 수치 공개하고 지연 로드/기기별 해상도/별도 승인된 예외로 관리. 압축 파일 용량과 GPU RGBA 메모리(4×w×h)를 구별. 4K RGBA 약 31.6MiB.
- 다운로드 시간은 측정값만 보고. 저속망/오프라인/HQ 실패/회전에서도 메뉴 즉시 사용. 첫 방문과 캐시 재방문 분리 측정.

## 검증·배포 게이트
- 원본/파생의 해상도·포맷·바이트·SHA256, 시각 검토, 빌드 PCK/별도 파일 크기, 실제 브라우저 canvas backing pixels vs CSS/DPR, 로드 요청/시간, 성공/실패/회전 검증을 기록.
- PC 1920×1080 및 DPR2, 모바일 480×854 및 DPR2, 가로/세로/저사양. 실제 렌더에서 로고/별빛/윤곽/색감 및 메뉴 가독성 비교. GPU 한도 및 메모리 고려. Retina 에뮬레이션은 실제 Mac 실기기 검증과 구분.
- 정확한 PR head CI 통과, 공개 build-info SHA 확인, 실제 플레이 링크 제공. 인간 시각 수용은 별도. 기존 타이틀/세이브/게임 플레이 보존.
- 재현 가능한 생성 스크립트와 manifest를 저장. 타이틀 최초 적용: source 원본 lossless WebP, 4K/1440×2560 후보, 기존 경량 fallback, 별도 다운로드.
## 참고
- https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_images.html
- https://docs.godotengine.org/en/stable/tutorials/rendering/multiple_resolutions.html
- https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html
- https://web.dev/learn/performance/image-performance
- https://developers.google.com/speed/webp/docs/webp_lossless_alpha_study
공식 엔진/웹 문서 기반. 특정 상용 게임 내부 구현을 검증했다는 의미는 아님.
