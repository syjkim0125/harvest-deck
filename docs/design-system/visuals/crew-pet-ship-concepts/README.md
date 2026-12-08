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
[동료·펫·함선 기획안](https://claude.ai/artifact/An72wgLt4BcapZ5c6EzPLD) (비공개) · 원문 [plan-page.html](plan-page.html) · 썸네일은 위 원본에서 [crop_thumbs.py](crop_thumbs.py)로 잘라 만든 표시용 파생본(저장소에는 스크립트만, `python3 crop_thumbs.py refs <출력폴더>`로 재생성).
제안: 비슷한 펫·함선을 한 종의 변이/한 함선의 개조 갈래로 묶음 → 펫 11종(시작 3: 호아·토르크·루마, 만남 8), 함선 3계열(스패로우·랜턴=바람의 등대·뮬=마스토돈) × 개조 3갈래 + 생체 고래선(특별). 동료 6명 직업·숙련·고유 행동·카드·전문화·관계 카드·장비 모듈 가설. 사용자 선택 6개 대기. 모든 이름·수치는 가설.
