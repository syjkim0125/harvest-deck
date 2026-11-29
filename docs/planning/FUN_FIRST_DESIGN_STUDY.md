# 재미 중심 설계 보강 — v0.6 사용자 플레이 피드백 (2026-11-29)
> **연구·구현 수용 기준 문서.** D01–D108 승인 방향 유지, D109 미결. 아래 상황·자원·수치·역할·입력은 검증 후보이며 새 기능·전투 규칙·캐릭터·최종 아트의 승인이 아니다. 실제 사용자가 v0.6을 재미없다고 평가함(HUMAN_REJECTED). 기획이 아니라 기능의 존재만으로 진척을 판단한 구현 방식부터 수정한다. [실행 게이트](../FUN_FIRST_QUALITY_GATE.md) · [통합 GDD](../LIVING_GALAXY_VISION.md) · [원본 시각 색인](DECISION_VISUAL_INDEX.md).

## 재미의 공통 구조
Koster의 문제·예측·피드백·변주를 실제 플레이의 한 사이클로 구체화한다: 단서 → 판단 → 행동 → 즉시 읽히는 결과 → 배운 규칙 → 다른 조건의 재적용. 시각·소리의 쾌감은 이 과정의 보강이지 대체물이 아니다. 경로 두 개를 추가해도 결과가 같다면 의미 있는 선택이 아니다. 작업 카운터 증가도 다음 행동에 영향을 주지 않으면 운영의 재미가 아니다.
- [Raph Koster 2025](https://www.raphkoster.com/2025/11/03/game-design-is-simple-actually/) · [2011 Feedback does not equal game design](https://www.raphkoster.com/2011/01/04/feedback-does-not-equal-game-design/).
- 60~120초 동일 구간을 전후 비교하는 것은 시험 설계 후보이지 고정 재미 시간/튜토리얼 길이 아님.

## P0 전투: 의도·무게·리듬·접촉·회복
D20–23/D94/D95/D106. v0.6은 고정 스프라이트와 회전 무기, 단순 효과가 연결되어 있으나 신체의 준비·중심 이동·힘 전달 및 적의 피격 반응이 충분히 구별되지 않는다. 새 공격/콤보/장비/피해 규칙 없이 기존 Thornback과 기존 블레이드를 동일 조건에서 비교.
![원본 자체 도식 — 타격의 시간 구조](visuals/fun-first-impact.svg)

| 구간 | 제작 가설 | 검증 |
|---|---|---|
| 입력/준비 | 의도 즉시 읽힘, 무게중심과 무기·팔의 준비 자세, 적 공격 예고 분리 | 드래그/탭 누락 및 오작동, 실제 입력→첫 반응 프레임 기록 |
| 가속/접촉 | 명중 위치와 공격 궤적·적 실루엣이 일치, 실제 충돌 단일 이벤트 | 유효 범위/각도/LOS/피해 중복 회귀 유지 |
| 피격 | 방향성 있는 반동·경직/변형, 국소 효과, 소리와 짧은 정지 동기화, 절제된 카메라 | 동일 명중·빗맞음 비교, 효과 타임스탬프, 과도한 흔들림·가림 방지 |
| 회복 | 공격의 마무리와 다시 조작 가능해지는 순간을 분리해 읽기 쉽게 함 | 입력 반응성·명중 후 회피/이동 확인, 취소/버퍼 정책은 미결 |
| 변주 | 무기/대상/상황의 무게와 리듬 차등 방향 | 구체 장비·신규 규칙은 상세 승인 뒤; 단순 데미지 증가 아님 |

타격감 연구 Lin et al. [IEEE GEM 2022 / arXiv 초록](https://arxiv.org/abs/2208.06155): 비교 연구에서 hit-stop, sound coherence, camera control이 관련될 가능성. 보편 최적 프레임 수를 제시한 것이 아니다. [Designing Game Feel](https://doi.org/10.1109/TG.2021.3072241), [Dotemu Absolum Press Kit](https://www.dotemu.com/PressKit/project/Games/Absolum), [Supergiant Hades II](https://www.supergiantgames.com/games/hades-ii/), [SayGames Chainsaw Juice King 공식 소개](https://say.games/news/chainsaw-juice-king-launch/). 실제 영상 원본의 연속 프레임 분석은 NOT_RUN. 체인소/과일 메커니즘은 폐기 유지. 기존 승인된 회화적 스타일을 픽셀/원작 아트로 바꾸지 않는다.
- [REF-39](REFERENCE_GALLERY.md#ref-39) Absolum: 공격 포즈·궤적/접촉 대비.
- [REF-40](REFERENCE_GALLERY.md#ref-40) Hades II: 쿼터뷰 공격 영역, 배경과 위험 가독성.
- [REF-45](REFERENCE_GALLERY.md#ref-45) Chainsaw Juice King: 공식 홍보 이미지, 반복 타격감은 움직이는 원본으로 후속 검증.
- A/B 시험: 동일 적·동일 위치·동일 공격, 정상 명중/빗맞음/회피; 입력·접촉·피해·효과·회복 이벤트 로그 및 실제 전후 영상 또는 연속 렌더(영상 NOT_RUN 표시). 사용자에게 무게감, 방향, 소리, 조작 반응성을 직접 비교 요청. 더 많은 파티클만 추가하면 불합격.

## P1 탐험: 호기심이 다음 판단을 만든다
D11/D19/D24–29/D101/D105. 기존 Veyra의 길·유적·발광 식물이 이름과 수집 버튼으로 끝나는 상태에서 환경 단서와 활용 가능한 발견으로 개선. 같은 공간 내 서로 다른 판단이 가능해야 한다.
![원본 자체 도식 — 발견의 연결](visuals/fun-first-discovery.svg)
- 가설 A: 멀리 보이는 발광 흔적을 따라가면 위험을 피하는 경로의 정보를 얻게 된다. 가설 B: 직접 경로는 자원 접근이 빠르지만 위험 또는 준비 비용이 있다. 전투하지 않아도 해결 가능. 정확한 환경 속성, 위험, 보상·지식 효과는 미결.
- 발견의 의미: 관찰/정보는 후속 길 선택이나 준비에 쓰여야 한다. 단순 로그 +1·자원 상자 +1·목표 위치 표식 반복은 불합격. 발견 자체의 경이감과 유용한 정보의 균형, 생태 변화·가림·실루엣·음향을 함께 검증.
- [Nintendo GDC 2017](https://www.gdcvault.com/play/1024562/Change-and-Constant-Breaking-Conventions), [Subnautica GDC 2019 세션 설명](https://www.gdcvault.com/play/1025745/The-Design-of-Subnauticann): 부분 정보, 실제 조합 가능한 환경, 미지의 감정과 느슨한 유도. 강연 전문 영상은 미재생.
- [REF-41](REFERENCE_GALLERY.md#ref-41) Zelda: 지형과 발광 랜드마크; [REF-42](REFERENCE_GALLERY.md#ref-42) Subnautica: 생태·시야·도구; 기존 [REF-19](REFERENCE_GALLERY.md#ref-19) Tunic: 시점과 숨은 길.
- 초견 사용자가 긴 설명·강제 화살표 없이 자발적으로 우회하고, 발견의 의미와 다음 행동을 말할 수 있는가? 다른 루트와 결과가 실제로 다르고 귀환·저장이 유지되는가? 인간 평가 전 재미 달성 선언 금지.

## P2 함선/동료: 필요한 사람, 실제 결과, 위임의 선택
D38–49/D50/D102, 관련 운영·제작·교역 방향. Mira의 이동과 체크 카운터는 기능 검증일 뿐이다. 업무의 입력/산출/시간/시설/능력과 다른 일을 못 하는 기회비용이 다음 항해에 연결되어야 함.
![원본 자체 도식 — 동료와 탐험 루프](visuals/fun-first-crew-loop.svg)
- 가설: 동일한 동료/시설에 회수물 조사와 정비 준비의 필요가 생긴다면, 플레이어가 한 가지 우선순위를 선택하고 결과를 직접 보게 한다. 조사로 얻는 정보 또는 정비 결과의 차이는 실제 다음 경로 선택에 활용된다. 구체 모듈·정비 비용·장비·효과·의뢰·연구 규칙은 승인 전 후보.
- 장소/업무/상태가 실제로 일치하고 업무 완료 이유가 자연스럽게 보이며 동료 성격·전문성·관계가 장기 애착에 기여하도록 한다. 안전한 반복 작업은 자율 처리, 간편 관리와 중요 순간 직접 상호작용을 모두 지원. 무조건 업무 버튼 반복이나 강제 수면/식사 관리 금지.
- [Bugbyte 공식 업데이트](https://store.steampowered.com/oldnews/?appgroupname=Space+Haven&appids=979110&enddate=1775026800&feed=steam_community_announcements)에서 업무 우선순위 AI 조정 확인. [REF-43](REFERENCE_GALLERY.md#ref-43) 접근/작업 오류, [REF-46](REFERENCE_GALLERY.md#ref-46) 시설과 개별 상태, 기존 [REF-25](REFERENCE_GALLERY.md#ref-25) 생활 공간.
- 같은 자원을 갖고 서로 다른 우선순위 선택 후 준비 결과·실제 위치/업무 및 후속 플레이가 달라지는가? 사용자가 지시의 결과를 이해하는가? 반복 관리만 증가하면 불합격.

## P3 통합: 돌아오고 싶은 본거지와 다시 나가고 싶은 우주
탐험에서 정보/자원/관계를 얻어 귀환 → 실제 함선·동료·장비·연구/교역으로 활용 → 다음 탐험의 준비와 선택이 달라짐. [MINTROCKET 공식 PR](https://pressmintrocket.oopy.io/dave_the_diver)은 탐험으로 획득한 재료를 식당에 쓰고 재투자로 더 깊은 탐험을 여는 연결을 명시한다. [REF-44](REFERENCE_GALLERY.md#ref-44) 잠수 채집 + 기존 [REF-04](REFERENCE_GALLERY.md#ref-04) 식당 활용 화면을 비교. 우리 게임은 특정 낮밤 시간표, 강제 상점 운영, 원작 경제·미니게임을 채택하지 않는다. 덱/경제는 이미 승인된 방향과 순서·세부 승인 내에서만 연결. 별도의 시작 플로우 D109도 미결 유지.
- 성공 가설: 플레이어가 다음에 무엇을 해보고 싶은지 자신의 이유로 말하고, 첫 플레이에서 배운 것을 다른 상황에 사용한다. 정해진 튜토리얼 목표 완수·XP/보상 숫자만으로 성공 판단 금지.

## 시각 자료 상태와 우선순위
REF-39~46은 신규 검색에서 실제 이미지가 표시되고 URL이 반환된 8개 보충 자료. REF-04 동일 URL도 재확인. 각 원본 페이지/직접 이미지/관찰 요소/연결 D ID/제외 요소는 [manifest](reference-images/manifest.json), [출처 증거](REFERENCE_EVIDENCE.md), [갤러리](REFERENCE_GALLERY.md)에 기록. 이전 채팅 이미지의 원본과 동일하다고 주장하지 않는다. 공개 저장소에 외부 이미지 바이너리를 재호스팅하지 않음(권리 미확인). 자체 SVG 3개는 파일 저장, 설명용 신규 제작. 정적 이미지는 포즈·구도·공간·정보 계층 참고로 제한하고 타격감과 시스템 인과는 영상/공식 자료/실제 플레이로 별도 검증.
