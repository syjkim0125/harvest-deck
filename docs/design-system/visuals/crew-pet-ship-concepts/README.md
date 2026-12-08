# 동료·펫·함선 콘셉트 그림 (DEV-024, 2026-12-08)

사용자 제공 콘셉트 그림 18장(사용자가 직접 만든 생성 AI 그림, 참고용). 원본 바이트 그대로 보관. 픽셀 제작 세션에 넘기기 위해 저장소에 올렸다(DEV-022 선례; 저장소는 공개).
이 그림들은 **참고 원화**이며 승인된 캐릭터 디자인·게임 에셋이 아니다. 픽셀은 [CHAR-PIXEL-02](../../NATIVE_PIXEL_CHARACTER_STANDARD.md)·[CHAR-VISUAL-QA-01](../../CHARACTER_VISUAL_REVIEW_PROTOCOL.md)에 따라 직접 찍은 픽셀 맵을 코드로 재현한다(자동 축소·트레이싱 금지).

## 사용자 결정
- "캐릭터는 6명 모두 처음에 고를 수 있는 동료로 하자. 나중에 게임 진행 중에 얻을 수 있는지는 나중에 정할게."
- 기획 틀(동료: 직업·전열/후열·카드·함선 업무·숙련·성격·고유 행동 / 펫: 종 특성·탐험·전투 지원·기질 / 함선: 4능력치·정원·모듈·확장·개조)과 픽셀 방식(함선 sprite-stacking, 펫·동료 직접 픽셀 맵 + 코드 재현, 효과 pixelfx)은 제안대로.
- 픽셀 디자인은 별도 세션에서 바로 시작. 펫·함선 명단(비슷한 것 통합 여부)은 비교 페이지에서 결정 예정.

## 파일
| 파일 | 내용 | 크기 | bytes | SHA-256 |
|---|---|---|---|---|
| [c1-pilot.png](refs/c1-pilot.png) | 동료 시트 — 주황 재킷·헬멧 파일럿(이름 미정), 초록 꼬마 생물, 전투기 | 1199×1312 | 3124547 | `1360f5f436dc2f88c3ee13158720c00264f5f2c856da777ffdde9f9bd6e7628b` |
| [c2-scout-wren.png](refs/c2-scout-wren.png) | 동료 시트 — 흰머리·쌍안경 수색대원(가칭 렌), 토끼귀 드론, 6륜 탐사차 | 1199×1312 | 3010698 | `ced992d1e6a1415a9b3533fd6e8eb9559d5d07ed5e14cfe238764471b2ba581e` |
| [c3-assault-dax.png](refs/c3-assault-dax.png) | 동료 시트 — 빨간 스카프·해골 견갑 돌격대원(가칭 닥스), 로켓포, 방벽 포탑 | 1199×1312 | 3115555 | `8270b3cd19393c44dfa0e570f3fb309e60393cb08059890c02a65d4ce58fb22b` |
| [c4-engineer-mio.png](refs/c4-engineer-mio.png) | 동료 시트 — 보라 머리·렌치 엔지니어(가칭 미오), 토끼귀 드론, 크레인 보행기 | 1199×1312 | 3052546 | `634d1121325c52d42b34f3b67a62840e7d7bd798888b8f07915754e0609dd3b9` |
| [c5-medic-haru.png](refs/c5-medic-haru.png) | 동료 시트 — 분홍 머리·십자 헤드폰 의무관(가칭 하루), 의료 드론, 이동 의무실 | 1199×1312 | 3059567 | `29cd1013ae81a42df322a8ad27b842afa66cd42f1ec26f653cbba3fd3a592a1f` |
| [c6-negotiator-sage.png](refs/c6-negotiator-sage.png) | 동료 시트 — 초록 땋은 머리·모자 교섭가(가칭 세이지), 고양이, 노점 함선 | 1199×1312 | 3064107 | `8ced33df38c2077d34389a310b8dd0249c18b3514be4b623dd410105d92a66bb` |
| [set01-pets-momo-bram-luma.png](refs/set01-pets-momo-bram-luma.png) | 펫 — Momo(정찰 여우), Bram(방어·채집 천산갑), Luma(지원·감지 해파리), 따뜻한 양피지풍 | 1448×1086 | 3565012 | `4f5b9e3ec3de674afeb973dbd1bbeb9826356cd795f965651441ecc2cecf042a` |
| [set02-ships-sparrow-mastodon-halo.png](refs/set02-ships-sparrow-mastodon-halo.png) | 함선 — Sparrow(고속 정찰), Mastodon(인양·방어), Halo(탐사·지원), 3면도·실루엣 | 1448×1086 | 3388616 | `a18d28c33585757f3371ce3e93f8fc3a2bfe05d508ece63f9ee8491eba44cf58` |
| [set03-pets-tiko-pipkin-nyx.png](refs/set03-pets-tiko-pipkin-nyx.png) | 펫 — Tiko(등반·도둑), Pipkin(채집·치유 잎양), Nyx(은신·보호막 나방가오리) | 1448×1086 | 3651536 | `1f9bda7e554b4f4b52d16c3dbd8985b98c326612aeb993cd505fcaa14088f57a` |
| [set04-ships-needle-hearth-crescent.png](refs/set04-ships-needle-hearth-crescent.png) | 함선 — Needle(전령·타격), Hearth(거주·수리), Crescent(측량·은신) | 1448×1086 | 3411737 | `06eff3b72a3f79bdef9d00c3d23fd803e0201b1ee164e3c2dd434f2fce8d3102` |
| [set05-dark-lumiel-moston-kaen-aetherwhale-voltcaravan-oraclering.png](refs/set05-dark-lumiel-moston-kaen-aetherwhale-voltcaravan-oraclering.png) | 어두운 보라 선택 화면 — 펫 루미엘·모스톤·카엔, 함선 에테르 웨일·볼트 캐러밴·오라클 링 | 1672×941 | 2350650 | `2709e4c436afae29ac05f676b5c2f1d802cb83297d0cfe730f52a07544c7d8a9` |
| [set06-dark-lumis-niol-morpin-nomad-oseon-arka.png](refs/set06-dark-lumis-niol-morpin-nomad-oseon-arka.png) | 어두운 보라 선택 화면 — 펫 루미스·니올·모르핀, 함선 노마드·오세온·아르카 | 1536×1024 | 3499472 | `16c083739a0535bcfa1ef6f87454b3ee464675f812b4b20d7e5ae116583e3102` |
| [set07-dark-unlabeled-frog-robodog-wingcat-whale-cargo-ring.png](refs/set07-dark-unlabeled-frog-robodog-wingcat-whale-cargo-ring.png) | 이름 없음 — 버섯 개구리·로봇 짐개·날개 고양이, 정원 고래선·화물차·고리선 | 1672×941 | 2566629 | `406e3f091cc706a3d780abc3a3fa0d699caa17f1ee5294d8ca5bcd24e274ce81` |
| [set08-warm-unlabeled-goggle-beast-griffin-robocat-airship-cargo-moth.png](refs/set08-warm-unlabeled-goggle-beast-griffin-robocat-airship-cargo-moth.png) | 이름 없음 — 고글 짐승·그리핀·로봇 고양이, 비행선·화물선·나비 날개선 | 1672×941 | 4072529 | `b843ab5d7897ca5d7114c587bfc566f19cb13f7bd509f99066b3bd68b1d686fe` |
| [set09-dark-beep3-lumip-nexer-soleia-gravrig-vaylis.png](refs/set09-dark-beep3-lumip-nexer-soleia-gravrig-vaylis.png) | 어두운 보라 — 펫 비프-3·루미프·넥서, 함선 솔레이아·그라브리거·베일리스 | 1672×941 | 2673512 | `9e4449a31ad9428140befaaacf236983d2e71825dc1d81c0167ce80a855029c4` |
| [set10-dark-skip-glim-teragon-serenity-dreadmine-biodome.png](refs/set10-dark-skip-glim-teragon-serenity-dreadmine-biodome.png) | 어두운 보라 — 펫 스키프·글림·테라곤, 함선 세레니티·드레드마인·바이오돔 | 1672×941 | 3468967 | `de7bebf23f6bc5d486b71d20e342a992a2f2abe26009415f912325c11289e44b` |
| [set11-warm-moku-neo-kalen-caravan01.png](refs/set11-warm-moku-neo-kalen-caravan01.png) | Nomad Echo — 펫 모쿠·네오·카렌, 함선 카라반호(Caravan-01) 단면·3면 | 1672×941 | 4097644 | `b532afbc80d7e8a1ad719c7555db5269a484643c6b23d1a7da82b1e923819bb7` |
| [set12-warm-hoa-tork-nebl-lighthouse-drifter.png](refs/set12-warm-hoa-tork-nebl-lighthouse-drifter.png) | 펫 호아·토르크·네볼, 함선 바람의 등대(Lighthouse Drifter) 3면도·단면 | 1672×941 | 3053463 | `4ecf7aee70f6cd5d1409e833168a5598ce549fae568a29b87af56609577f46ac` |

동료 c2–c6의 가칭·역할은 [STEP 03 §10.6](../../../development/steps/03-character-creation.md)의 첫 동료 카드 cp0–cp4와 같다. c1 파일럿은 6번째 동료(이름·역할 미정).
상태: REPO_VERIFIED(로컬 해시 기록, 커밋 후 재조회는 커밋 기록 참조).

## 기획 비교 페이지 (2026-12-08, 결정 대기)
[동료·펫·함선 기획안](https://claude.ai/artifact/An72wgLt4BcapZ5c6EzPLD) (비공개, 2026-12-08 DEV-025 결정 반영본으로 갱신: 펫 30종·함선 26척 도감, 시작 펫 모모·글림·티코, 함선 4계열) · 원문 [plan-page.html](plan-page.html) · 썸네일은 위 원본에서 [crop_thumbs.py](crop_thumbs.py)로 잘라 만든 표시용 파생본(저장소에는 스크립트만, `python3 crop_thumbs.py refs <출력폴더>`로 재생성).
제안: 비슷한 펫·함선을 한 종의 변이/한 함선의 개조 갈래로 묶음 → 펫 11종(시작 3: 호아·토르크·루마, 만남 8), 함선 3계열(스패로우·랜턴=바람의 등대·뮬=마스토돈) × 개조 3갈래 + 생체 고래선(특별). 동료 6명 직업·숙련·고유 행동·카드·전문화·관계 카드·장비 모듈 가설. 사용자 선택 6개 대기. 모든 이름·수치는 가설.

## 사용자 결정 — DEV-025 (2026-12-08)
사용자: "일단 다 추천대로 가보자. 내가 필요하면 나중에 바꿀게. 시작펫 3종은 새끼 모모, 글림, 티코로 가고.. 이 변이?진화? 시스템 자체는 좋은데 일단 지금 있는 모든 펫들은 다 다른 개체로 취급하자. 진화체나 변이체는 나중에 추가로 디자인할게. 함선도 스패로우급 뮬급 랜턴급 생체 고래형으로 4개로 카테고리 나눈건 좋고, 각각 개체는 다른 취급 ㄱㄱ 개조한 형태는 내가 나중에 추가할게. 픽셀 색은 섞어. 나머지는 추천대러 가자."
- 통합 방식: 페이지의 "변이·개조 갈래로 흡수" 대신 **모든 펫·함선 그림 = 각각 다른 개체**. 변이·진화(펫)와 개조 형태(함선) 체계는 유지하되 그 그림은 사용자가 나중에 따로 디자인한다. 페이지의 "변이:/개조:" 표시는 당시 제안.
- 시작 펫 3종: **모모(새끼, set01) · 글림(set10) · 티코(set03)**. 나머지 펫은 모두 개별 종으로 길에서 만남(D40).
- 함선 계열 4개: 스패로우급 · 랜턴급 · 뮬급 · 생체 고래형. 그림 하나 = 함선 한 척. 시작 함선은 D32대로 3척(스패로우 · 랜턴급 바람의 등대 · 뮬급 마스토돈), 생체 고래형은 나중에 얻음.
- 픽셀 색: **섞기** — 생물·동료·함선은 따뜻한 쪽(동료 시트·양피지 세트), 공허 계열(공허 여우 니올·넥서·닉스 같은 차원 생물, 고리·은신 함선의 공허 장치)만 어두운 보라 세트 색.
- 나머지 추천안: 파일럿 동료 가칭 **리코(Riko)** = c1(주황 재킷·흰 헬멧 파일럿). 동료 6명 기획(페이지 동료 절), 확장 3단계·모듈·동료 모듈, 성장 공통 규칙은 페이지 추천대로(모두 가설).

### 시작 펫 3종 기획 (가설, 힘·감각·민첩·공명 1–5, 합 10)
| 펫 | 역할 | 힘/감각/민첩/공명 | 종 특성 | 전투 카드 | 기질 |
|---|---|---|---|---|---|
| 모모 (새끼) | 균형 정찰 | 1/3/3/3 | 큰 귀: 먼 소리·위험을 먼저 듣고 숨은 길을 찾는다 | 경고 울음(아군 하나 회피) · 깨물기(약한 공격) | 호기심 많음, 큰 소리를 무서워함 |
| 글림 | 수리·정화 지원 | 1/2/2/5 | 몸 바꾸기: 함선 틈을 메워 수리 보조, 오염·독 정화 | 젤리 막(작은 보호막) · 정화 방울(나쁜 상태 1개 해제) | 우주 먼지를 먹음, 건조한 곳을 싫어함 |
| 티코 | 등반·도둑 | 2/2/5/1 | 높은 곳에 올라 물건을 가져오고, 적·상점에서 슬쩍한다(세력 관계 위험) | 슬쩍(적 강화 하나 빼앗기) · 할퀴기(공격) | 반짝이는 것을 좋아함, 갇히면 스트레스 |

### 함선 그림 26척의 계열 배정 (제안, 사용자가 옮길 수 있음)
| 계열 | 함선 (출처 세트) |
|---|---|
| 스패로우급 (고속·소형) | 스패로우(02) · 니들(04) · 카라반호(11) · 노마드(06) · 이름 없는 비행선(08) |
| 랜턴급 (탐사) | 바람의 등대(12) · 헤일로(02) · 크레센트(04) · 오라클 링(05) · 아르카(06) · 베일리스(09) · 솔레이아(09) · 세레니티(10) · 이름 없는 고리선(07) · 이름 없는 나비 날개선(08) |
| 뮬급 (작업) | 마스토돈(02) · 하스(04) · 볼트 캐러밴(05) · 그라브리거(09) · 드레드마인(10) · 이름 없는 화물선(07) · 이름 없는 화물선(08) |
| 생체 고래형 | 에테르 웨일(05) · 오세온(06) · 바이오돔(10) · 이름 없는 정원 고래(07) |

펫 그림 30종은 각각 개별 종이다(세트 01·03·05–12 각 3종). 이름 없는 6종(07 개구리·짐 로봇·날개 고양이, 08 고글 짐승·그리핀·등불 고양이)은 이름 미정.
