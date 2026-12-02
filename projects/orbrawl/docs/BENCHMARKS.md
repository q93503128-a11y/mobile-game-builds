# ORBRAWL — External Game Benchmarks

## 원칙

관찰과 프로젝트 채택을 구별한다. 본 표는 사용자가 제공한 원작 이미지와 대화 중 논의한 외부 사례를 분류한 **기획 참고 대장**이다. 원작 세부 수치·스크린샷 최신 버전·공식 출처를 이 커밋에서 새로 독립 검증한 것이 아니다. 수치나 확률은 추정하지 않는다.

| 게임/자료 | 참고 목적 | ORBRAWL 적용 | 주의/확실도 |
|---|---|---|---|
| Ball of Ages (사용자 제공 스크린샷) | 무기 회전·공 충돌·자동 이동 중심의 난투, 장비·직업·던전 | 핵심 전투 콘셉트; 장비 변화가 실제 전투에 반영 | 사용자 설명/이미지와 이전 대화 기반. 판정 공식·아이템 수치 미검증 |
| Archero 2 (궁수의 전설 2) | 캐릭터 중심 홈/중앙 시작 버튼, 판타지 UI, 장비·상점·던전 화면 | 전체 시각 방향·모험 화면·상점/장비 화면 패턴 | 원본 아트·프레임·아이콘 복제 금지 |
| Survivor.io (탕탕특공대) | 중앙 홈 기준 하단 내비, 장비·상자·보상 화면, 전투 빌드 | 익숙한 하단 배치/장비 정보 및 성장 흐름 참고 | 정확한 메뉴 배열은 버전별 차이 가능, 우리 고정 순서가 우선 |
| Capybara Go! (카피바라 Go!) | 골드 소모 공격/방어/체력, 누적 성장 단계·보상, 상품·패키지 | **기본 성장 방식의 최종 선택**. 상점 구성 참고 | 구체적인 수치/상승 공식·추가 숙련 노드 미검증 |
| Brotato | 다중 무기, 특성/아이템 시너지, 짧은 웨이브 | 장비 전략 및 짧은 반복 전투의 기획 참고 | 그대로 6무기 슬롯으로 확정하지 않음 |
| Backpack Brawl | 장비 조합/시너지의 선택 재미 | 조합 효과의 아이디어 수준 | 가방 퍼즐 자체는 확정하지 않음 |
| Legend of Slime / Legend of Mushroom / Blade Idle 등 | 던전/성장 화면 비교 당시 제시된 사례 | 최종 디자인 채택 근거가 아님 | 사용자가 부적합하다고 지적한 화면/스타일을 ORBRAWL 정본으로 되살리지 않음 |
| Casual Fantasy GUI (Survivor-like) 유료 에셋 | 판타지 버튼, 파란색·금색 입체감, 장비 카드와 UI 밀도 | **미감 참고만**. 유사한 독자 무료 자산을 제작 | 구매하지 않은 유료 파일 사용/역추출 금지 |

## 스크린샷 링크·화면별 관찰 기록

- [SCREENSHOT_REFERENCES.md](SCREENSHOT_REFERENCES.md): 사용자 첨부 8장 식별 대장과 공식 원작/벤치마크 갤러리 링크. 원본 이미지는 GitHub에 미업로드.

## 무기·한 판 내 강화 외부 조사

- [WEAPONS_AND_RUN_UPGRADES_RESEARCH.md](WEAPONS_AND_RUN_UPGRADES_RESEARCH.md): Ball of Ages, Weapon Ball Fight, Weapon Ball Battles, Archero 2, Survivor.io, Brotato의 무기·시너지·3선택 강화 구조 비교. 아직 정식 무기 슬롯 수·스킬 구성을 확정하지 않는다.

## 장비 희귀도·S계열·효과 해금 연구

- [GEAR_RARITY_AND_FUSION_RESEARCH.md](GEAR_RARITY_AND_FUSION_RESEARCH.md): Archero 2·Capybara Go! 장비 계열(S)/희귀도(에픽·전설·신화)/강화레벨/합성을 분리하고, 실존 무기 등급별 특수효과 해금 사례 정리. 게임 적용 방식은 아직 제안으로 유지.

## 2026-12-02 장비 6슬롯·부위별 기본 능력치 확인

- **Archero 2**는 무기/목걸이/반지의 강화 기본 스탯이 **ATK**, 갑옷/투구/신발의 강화 기본 스탯이 **HP**인 6부위 장비 구조. 강화 투자도 개별 아이템보다 장비 부위에 귀속되어 장비 교체 시 유지됨. https://archero-2.game-vault.net/wiki/Gear , https://archero2hub.com/en/gear/upgrade , https://mturbogamer.com/2026/10/archero-2-gear-upgrade-guide/ (비공식 게임 공략/위키, 2026-12-02 재검증)
- **Capybara Go!**는 무기(ATK)·갑옷(HP)·반지×2(ATK+DEF)·장신구×2(HP+DEF)의 6개 위치. 반지/장신구는 각각 2개 효과 중첩·기존 장착 위치의 강화 레벨 승계, 무기/갑옷의 주 스탯 강화 상승량이 반지/장신구보다 큰 편. https://capybara-go.game-vault.net/wiki/Equipment (2026-06-06 위키 수정판), https://www.namu.moe/w/카피바라%20Go! (비공식 한국어 정리). **2026-12-02 최신 사용자 결정으로 ORBRAWL 장비 기본 스탯/부위는 카피바라 Go!를 정본으로 채택**하고, 궁수의 전설 2의 6부위 배치는 비교만 유지한다.
- 스크린샷 화면 참고: https://www.9game.cn/gjcs2/10628556.html (중국어 장비 화면), https://constante.tistory.com/entry/궁수의전설2-무과금-공략-가이드-20레벨-돌파-후기-요약 (한국어 장비 화면). 화면 배치와 자료를 관찰용으로 쓰고 자산 재배포 금지.
- **ORBRAWL 최신 V0 기준안:** [EQUIPMENT_COMBAT_V0.md](EQUIPMENT_COMBAT_V0.md) — 카피바라 Go!식 장비 6위치의 ATK/DEF/HP, 일반/S계열, 슬롯 강화, 주무기/한 판 보조 공격, 스테이지 강화 최소 규칙. 구체적인 원작 수치/턴제 효과를 그대로 사용하지 않음.

## 장비 스탯 최신 결정의 우선순위 (2026-12-02)

- **최신 정본:** 장비 슬롯과 부위별 기본 능력치 = **카피바라 Go!** (무기 ATK / 갑옷 HP / 반지×2 ATK+DEF / 장신구×2 HP+DEF). 궁수의 전설 2의 6개 고유 슬롯(무기/목걸이/반지/갑옷/투구/신발)은 앞선 **폐기된 안**이다.
- **유지:** 전체 판타지 UI 스타일/모험 카드 = 궁수의 전설 2 참고. 장비 합성·S급·등급별 해금은 기존 조사와 V0 참고를 유지. 동일 슬롯 투자 승계/강화 보존.
- 원작 비공식 장비 스탯/설명은 버전별 변화 가능. V0 구체 강화 계수·재료 수/가격은 게임 내 정량 검증 후 확정.

## 최종 선택과 폐기 이력

- 하단 메뉴는 **상점 → 장비 → 홈 → 모험 → 성장**, 중앙이 홈.
- 모험 던전의 세로형 목록은 활용 가능하지만 **버섯커 키우기식 시각 디자인은 기각**. 궁수의 전설 2 스타일로 통일.
- 성장 트리형(나뭇가지형/2열 직선형) 제안은 **사용자가 기각**. **카피바라 Go!식 공방체 골드 강화 + 누적 성장 단계**를 채택.
- 사용자 요청은 유료 템플릿 구매가 아니라, 유사한 수준의 UI를 무료·독자로 제작하는 것.

## 추후 정량 검증 등록 형식

조사할 때마다 [출처 URL / 관측 일시·게임 버전 / 화면/수치 원문 / 1차·2차 자료 여부 / 증거 유형(직접 관측·공식·커뮤니티·추정) / 게임에 적용하는 이유 / 적용 여부]를 기록한다. 실측하지 않은 수치를 '외부 게임 그대로'라며 기재하지 않는다.

## 2026-12-02 추가 조사 — 스테이지/보스 설계

| 외부 근거 | 확인된 구조 | ORBRAWL 설계상 적용 |
|---|---|---|
| Archero 2 App Store 공식 출시 이력, v1.0.6 | 메인 챕터 모드 **Defense, Room, Survival** 3종을 명시. Dungeon Gold Cave, Seal Battle 등 별도 모드 소개. https://apps.apple.com/si/app/archero-2/id6502820653 | 단일 방형/연속 방형/웨이브/생존형을 혼합하고 메인/모험 역할 분리. 정확한 방 수·시간 복제 금지 |
| Archero 2 보스 플레이 공략 캡처 | 회전 보호체와 예고된 범위 공격을 활용하는 보스 사례. 2025-04-19. https://dnjmgames2100.hatenablog.com/entry/2025/04/19/143303 | 회전 방패형 보스 및 경고 장판 아이디어. 자동 공도 대응 가능한 충돌 메커니즘으로 재설계 |
| Archero 2 Seal Battle 플레이 캡처 | 원형 구역·다중 회전 위험물·전투 시간/점수 HUD 사례. 2025-02-06. https://dnjmgames2100.hatenablog.com/entry/2025/02/06/232039 | 특수 경기장/장애물/보스 기믹 시각 참고 |
| Survivor.io 커뮤니티 스테이지 정리 | 사각형·넓은/세로형 맵, 짧은/긴 진행 시간을 구분. https://www.reddit.com/r/Survivorio/comments/1b81qy6/ | 경기장 모양/경계·공간감 차이. 시간이 길다고 품질이 좋은 것은 아님 |
| Survivor.io Special Ops 비공식 공략 | **보스 2마리 동시 등장**, 첫 보스 처치 후 두 번째를 일정 시간 안에 처치하는 임무 사례. https://mturbogamer.com/2023/04/survivor-io-special-ops-guide-coins-grade/ | 2보스 및 순차/동시 클리어 조건 아이디어. 원본 제한 시간은 그대로 도입하지 않음 |
| Capybara Go! Hard Mode 비공식 위키 | 장별 전투 일수(진행 단위)가 달라지는 구조. https://capybara-go.game-vault.net/wiki/Hard_Mode | 모든 챕터가 같은 개수의 교전으로 강제될 필요가 없다는 참고. 본 게임의 물리 전투와는 다른 방식임 |

근거 신뢰 구분: 공식 앱 설명은 유형 존재 확인에 강함. 커뮤니티/공략 캡처는 특정 버전의 플레이 관찰에 유용하지만 모든 버전에 보편화하지 않음. 상기 보스 타입·공 수·챕터별 예시 이름은 ORBRAWL의 **독자적 제안**이며 원작의 확정 디자인이라고 주장하지 않는다.

## 2026-12-02 — 메인 챕터 3종/전투 중 스킬 획득 조사

- 공식 v1.0.6 App Store: Room/Defense/Survival 3종: https://apps.apple.com/si/app/archero-2/id6502820653
- 게임 위키 Campaign: Room 50방(10방 보스)/Waves 50웨이브(10웨이브 보스)/Timed 6분(3·6분 보스) 및 마일스톤 보상: https://archero-2.game-vault.net/wiki/Campaign
- 국내 2025-03 플레이 공략: 세 진행 형식과 시간형 최종 보스·구간 변형: https://twilightdiary.tistory.com/7
- LevelWinner 2025-05 가이드: 적 EXP 레벨업 3택1, 일반/희귀/에픽/전설 능력, 특수 이벤트, 웨이브형/시간형 EXP 수령 시점: https://www.levelwinner.com/archero-2-beginners-guide/
- 스킬 위키: 획득 경로와 한 판 임시 스킬, 일부 중복 획득 효과: https://archero-2.game-vault.net/wiki/Skills
- 자세한 ORBRAWL 도입 설계(원작 확인/독자 기준안/미확정 분리): [CHAPTERS_AND_RUN_SKILLS_V1.md](CHAPTERS_AND_RUN_SKILLS_V1.md)
