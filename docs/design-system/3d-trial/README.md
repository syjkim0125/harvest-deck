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
