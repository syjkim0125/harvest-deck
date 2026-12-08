# 3D / 복셀 시험 준비 (2026-12-08, 사용자 결정 전 시험)

사용자: "일단 다른거 승인하기 전에 3d로 시험 먼저 해볼거야. 일단 블렌더 말고 다른 도구가 있는지 확인해볼게. 다른 사람들이 공유한 워크플로 좀 탐색해보고.. 아니면 복셀로 하는건 어때?"
범위: 렌(사람형), 모모(네 발 펫), 스패로우(함선) 세 대상으로 일반 3D와 복셀을 시험해, 쿼터뷰·탑뷰 픽셀 렌더를 지금 픽셀 그림(pixel-roster)과 비교한다. 아트 방식 변경·게임 반영은 별도 결정.

## input/ — 이미지→3D·복셀 도구에 넣을 원화 크롭 (refs/ 원본에서 잘라 1024 px 안팎으로 키움)
| 파일 | 내용 | 쓰는 곳 |
|---|---|---|
| wren-front / wren-side / wren-back | 렌 3면도 각각(원화 시트 오른쪽 위) | 정면 한 장 또는 다중 시점 입력 |
| wren-turnaround | 3면도 한 장 | 시트 입력을 받는 도구 |
| wren-sd-chibi | 시트 아래 SD 꼬마(원본 120×170을 6배, 흐림 있음) | 게임 비례(약 2.8등신)로 만들 때 참고 |
| momo-main | 모모 원화 | 펫 시험 |
| sparrow-main / sparrow-side / sparrow-front / sparrow-side2 / sparrow-3view | 스패로우 대표 그림과 3면도(위에서 본 그림은 원화에 없음) | 함선 시험, sprite-stacking |

## 조사 메모 (업체 설명 위주, 직접 사용 확인 전)
- 3D→픽셀: 브라우저 3D to pixel art(4/8/16방향, Godot SpriteFrames), Sprite Press, PixlyBakery, Godot Pixel Renderer, Blender True Pixel Art Generator.
- 원화→3D: Hyper3D Rodin, Tripo, Meshy, Hunyuan. 원화→복셀: Sorceress Voxel Studio(뼈대 포함 주장), Hyper3D 복셀.
- 복셀 편집·동작: MagicaVoxel(모델링, 프레임식), VoxEdit(뼈대, glTF 동작 내보내기 확인 필요), Blockbench(glTF 확실, 부위 단위 동작만).
- 이 컨테이너: Blender 앱 없음, `bpy` 5.3.1 휠 내려받기 가능 확인(미설치).

## 시험 결과 (2026-12-08)

### 조합 C — 스패로우: 3면도 → 4면 시트 → sprite-stacking 슬라이스 (`sprite-stack/`)
- 실행: `make_sheet.py`(rembg birefnet-general-lite 마스크 ∪ 종이색 거리 마스크, 구멍 채움 → 6 px 블록 다수결로 원본 픽셀화(흐림 처리 없음) → 1 px 외곽선) → 스킬 `views_to_slices.py --slices 55 --order reading --top-nose down --shade 0.15 --colours 32 --bevel 1`.
- 가정: 원화에 위에서 본 그림이 없어 TOP을 **합성**함(옆모습 길이·앞모습 폭·날개 위치 0.58–0.95를 원화에서 읽어 정함). 뒷모습도 없어 앞모습을 좌우 반전해 씀.
- 결과 `check.png`: **시각 불합격(자체 판정)**. 8방향 모두 선체가 상자처럼 뭉치고 잡티가 많으며, 돛·깃발 모양이 사라짐. 1:1 크기에서 함선으로는 읽히지만 pixel-roster `s02-sparrow`보다 확실히 못함.
- 원인: (1) 진짜 TOP 그림 없음 (2) 원화가 부드러운 채색이라 슬라이스를 돌리면 번짐(스킬 게이트 3 위반) (3) 돛·깃발·밧줄이 많은 복잡한 배라 시각 헐(visual hull)이 빈 공간을 메움.
- 결론: 스프라이트 스태킹은 **딱딱한 4면 픽셀 시트를 따로 그렸을 때**만 쓸 만함(상자형 함선·소품). 사람형 동료·펫에는 맞지 않음.

### 조합 A/B — 원화 → TripoSR 메시 → (FormFrame 자동 뼈대) → 쿼터뷰/탑뷰 렌더 → 픽셀 / 복셀화
- 준비함: TripoSR(오픈소스 이미지→3D) 소스와 CPU용 의존성 설치, torchmcubes 대신 scikit-image marching cubes로 바꾸는 패치, 자체 실행 스크립트 `img2mesh.py`(스크래치 공간).
- **실행 안 함**: 이 세션의 권한 판정이 Hugging Face 모델 가중치를 받아 외부 코드를 실행하는 것을 막음. 사용자 허락 전에는 우회하지 않음.

### FormFrame (github.com/sungkue/FormFrame) 평가
- Rust로 짠 GPL-3.0 명령줄 도구(별 105개, 커밋 24개). 이 컨테이너에서 빌드 성공.
- 할 수 있는 것: 메시 정리·리토폴로지, 사람형/네발 **자동 뼈대**(복셀 기반 스키닝), 맵 굽기, CPU 렌더(NPR 포함), 동작 검사.
- 없는 것: 원화→3D 생성, 픽셀/스프라이트 시트 출력. 따라서 단독으로는 못 쓰고, 이미지→3D 도구 뒤 "뼈대 달기·렌더" 단계로만 쓸 수 있음. GPL이라 게임에 코드를 넣지 말고 외부 도구로만 쓰는 것이 안전함.
