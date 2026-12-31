# ORBRAWL — External Game Benchmarks

## 2026-12-31 · 장비 상자와 모험의 실제 진입 흐름

사용자가 제공한 Capybara Go! 상점·모험 캡처 두 장을 [기존 기록](UI_REDESIGN_RESEARCH.md)과 다시 대조했다. 상점의 상단 진행 바, 여섯 장비, 두 버튼이 있는 배너와 고정 분류 띠를 사용했다. 모험은 왼쪽 상태·보상과 오른쪽 장면이 결합된 세로 목록으로 구성했다. 기존 선택 상자와 관문 보상만 연결했다. 화면에 보이는 원작 확률·추첨·해금 조건은 적용하지 않았다.

## 2026-12-31 · 장비와 특성 화면 재확인

[MiniReview 장비](https://minireview.io/common/uploads/review/screenshot-20241125-135054-capybarago-2523361.jpg)에서 좌우 6슬롯과 전투력, 능력치, 바로가기, 정렬·합성 띠, 5열 목록 순서를 확인했다. [GameWith 특성](https://img.gamewith.jp/gamedb/gameimages/12051/babc25452f73b82fe2c17d824a6ec56e.PNG)에서는 캐릭터 아래에 누적 보상과 세 능력치 카드가 배치된다. 정지 화면으로 확인한 배치만 반영했다. 아래 과거의 열람 실패 기록은 당시 기준이다. [비교와 적용 범위](UI_REDESIGN_RESEARCH.md)

## 2026-12-28 · 캐릭터 수급과 별 승급

[Capybara Go! 커뮤니티 위키](https://capybara-go.game-vault.net/wiki/Adventurers)에서 Piggy Warrior의 보석 3,000개 영입, 길드 조각과 초기 승급 30·30·60·90·120개를 확인했다. [Archero 2 커뮤니티 표](https://archero2hub.com/en/character/shard-table)는 해금 50개 이후 50·100개 등 다른 단계를 제시한다. 두 자료 모두 운영사가 보증한 최신 가격표가 아니다. [ORBRAWL](CHARACTERS.md)의 등급별 공용 조각, 주간 선택 지급과 수정 900개는 검토용 조합이다.

## 2026-12-27 · 선택 중 능력 확인

[Archero 2 소개](https://en.aptoide.com/editorial/archero-2)에 있는 [스킬 선택 원본](https://cdn.aptoide.com/imgs/c/7/3/c738386133b092234829add92ced6293.png)의 픽셀을 확인했다. 가로로 놓인 세 선택 카드와 별개로 우측 하단에 기존 스킬을 확인하는 버튼이 있다. 실제로 눌렀을 때의 동작은 이 자료로 확인할 수 없다. ORBRAWL에서는 세로형 선택지 아래에 진입점을 두고, 조우 선택 중에도 이미 얻은 스킬과 장비를 대조할 수 있게 했다. [검수 기록](COMBAT_POLISH.md)에 자체 실행 영상과 외부 자료의 범위를 나눴다.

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

## 2026-12-02 공싸움 쇼츠·설치물/무기 고유 효과 추가 조사

**실제로 열람한 범위:** [Earclacks YouTube 채널의 Shorts 제목/목록](https://www.youtube.com/@Earclacks/shorts)에는 Crossbow vs Flask, Katana vs Drilly, Super Hammer vs Super Scimitar, Trident vs Boomerang, Super Sword vs Super Scroll 등의 조합이 확인된다. **유튜브 쇼츠 원본 영상 프레임을 재생해 관찰한 것은 아니며, 특정 쇼츠의 화면상 동작을 검증했다고 단정하지 않음.**

**개발자 직접 게시한 게임 업데이트 기록:** [Weapon Ball Fight 공식 App Store](https://apps.apple.com/nl/app/weapon-ball-fight/id6749248257)에는 다음 기능이 구체적으로 나타난다.
- Wrench: 실제 포탑의 크기·회전속도·발사방향을 변경/수정한 이력이 있음 → **별도 공격 설치물** 사례.
- Trapper, Lasso, Flamethrower, Orbital, Minigun, Crossbow 등 회전 검과 다른 동작의 무기군. 정확한 배치·발동 조건은 패치 노트만으로 확정할 수 없음.
- 커스텀 맵 오브젝트: Spike, Bounce Pad, Bear Trap, Grenade, 이동 트리거, 기존 Portals/Volcanos/Hot Potatoes. → **전장 설치물·충돌 반응** 사례.
- Super Bow는 1회 3발 발사를 명시. → **높은 단계에서 기본 무기의 실제 공격 패턴 변화** 사례.
- Custom Balls는 회전속도·거리·공의 크기·튕김 정도·벽 충돌 이벤트 등의 행동 설정을 지원. → 기초 물리/트리거 분리 필요.

**ORBRAWL 적용 판단(독자 제안, 아직 구현·확정 아님):** 무기별 고유 기본 동작 + 고등급/S급 장비의 희귀도 해금 능력 + 레벨업 시 얻는 챕터 임시 능력으로 나눈다. 예를 들어 벽 반사에 따라 출혈 가시/공격 룬을 일시 설치, 렌치형 무기가 일정 횟수 충돌 시 포탑 설치, S급 에픽에서 작은 포탑 1개, 전설에서 지속시간/투사체 패턴 변화, 신화에서 벽 충돌 시 2연타 반격. **이 구체적인 장비 효과/단계는 원작 사실이 아니며 ORBRAWL 설계 후보**다.

**물리 관련 안전 장치:** 설치물의 동시 개수·지속 시간·재설치 쿨타임, 벽/문 생성 위치 충돌, 적에게만 타격되는 판정, 방 전환 시 제거/유지 여부, 공이 빠져나갈 공간을 보장하는 교착 방지가 필요. 기존 사용자 피드백인 **당구공처럼 직선 이동·벽 충돌에 따른 반사**를 바탕으로 하고, 능력/넉백으로만 순간 경로가 변하게 해야 함.

## 2026-12-04 메뉴 화면 시각 자료 기록 (2026-12-05 재검증 상태)

아래는 이전 작업에서 작성한 화면 관찰 기록이다. 2026-12-05에 다시 확인했을 때 사용자 제공 Capybara Go! 홈 이미지는 실제 픽셀을 보았지만, 외부 장비/특성/상점 이미지 URL은 웹 도구에서 이미지 픽셀을 표시하지 못했다(직접 URL 열기는 읽을 수 있는 텍스트가 없다고 반환). 따라서 이 세션에서는 아래 외부 이미지의 배치 설명을 독립적으로 시각 검증하지 못했으며, 기존 설명을 직접 관찰 근거로 간주하지 않는다. 이미지 검색 결과가 반환한 URL/캡션 및 기사/스토어 텍스트는 이미지 자체를 본 사실과 구분한다. 원본 게임 이미지·아이콘·캐릭터는 ORBRAWL 리소스로 복사하지 않았다. 상세 상태는 [UI_REDESIGN_RESEARCH.md](UI_REDESIGN_RESEARCH.md).

| 게임/자료 | 직접 확인한 화면에서 관찰한 점 | 출처와 한계 |
|---|---|---|
| Capybara Go! 사용자 제공 홈 이미지 | 상단 프로필/재화, 이벤트 배너, 좌우 세로 바로가기, 챕터/생존 진행 정보, 중앙 캐릭터 무대, 중앙 보조 기능, 좌우 Guild/Event 버튼, 커다란 Start, 채팅 줄, 5개 하단 탭이 동시에 배치된다. 화면을 넓은 세로 레인으로 나눠 정보량을 높인다. | 이 대화에 첨부된 실제 이미지. 사용자 제공 캡처이며 현재 앱 버전/기기 해상도는 확인되지 않음. |
| Capybara Go! 장비 화면 | 이전 문서에는 캐릭터 주변 장비 슬롯과 하단 인벤토리를 배치한다고 적혀 있다. 이 레이아웃은 이번 세션에서 외부 픽셀로 재확인하지 못했다. | [MiniReview 이미지 URL](https://minireview.io/common/uploads/review/screenshot-20241125-135054-capybarago-2523361.jpg). 이미지 검색 인덱스가 장비/인벤토리 설명을 제공했으나 직접 이미지 표시 실패. |
| Capybara Go! 특성/장비 이미지 | 이전 문서의 성장/장비 레이아웃 설명은 이번 세션에서 외부 픽셀로 재확인하지 못했다. | [GamingonPhone 특성 이미지](https://i0.wp.com/gamingonphone.com/wp-content/uploads/2025/01/capybara-go-talents.jpg), [장비 이미지](https://i0.wp.com/gamingonphone.com/wp-content/uploads/2025/01/capybara-go-equip-section.jpg). URL과 이미지 검색 인덱스 설명만 확인. |
| Archero 2 캠페인/상점 | 이전 문서의 캠페인/상점 배치 설명은 이번 세션에서 외부 픽셀로 재확인하지 못했다. | [캠페인 이미지 URL](https://assetsio.gnwcdn.com/archero-3.jpg?height=1920&width=1920), [GamingonPhone 상점 이미지](https://i0.wp.com/gamingonphone.com/wp-content/uploads/2024/11/archero-2-shop.jpg). 검색 인덱스의 상점 캡션 및 기사 텍스트는 화면 전체를 직접 본 증거가 아님. |
| Archero 2 장비 화면 | 외부 장비 레이아웃 픽셀은 열람하지 못했다. ORBRAWL의 6슬롯·부위 스탯은 사용자 결정인 Capybara Go! 모델을 우선한다. | [BlueStacks 기사 이미지](https://cdn-www.bluestacks.com/bs-images/Archero2_Article_TipsandTricks_EN2.jpg). 이미지 픽셀 직접 검증 불가. |
| 공식 제품 정보 | 개발사/게임 확인 및 제품 소개 텍스트에 한정해 참고했다. 공식 스토어 페이지 텍스트는 특정 화면의 실제 배치·시즌 UI·세부 수치를 증명하지 않는다. | [Capybara Go! App Store](https://apps.apple.com/vc/app/capybara-go/id6596787726), [Archero 2 App Store](https://apps.apple.com/us/app/archero-2/id6502820653), 조회 2026-12-04. Archero 2 페이지는 로그라이크 스킬 희귀도/선택, 카운트다운 생존, 보스/탑/골드 동굴을 기능 소개로 명시하지만 스크린샷별 현재 동작은 별도 플레이 관찰이 아님. |

### ORBRAWL 구현에 반영한 구조

- 공통 프로필/재화 헤더와 중앙 하단 5탭을 유지하고, 탭 전용 콘텐츠를 스크롤 영역 안에 둔다.
- 2026-12-04 당시 장비는 중앙 공+좌우 슬롯+3열 인벤토리, 성장은 ATK/DEF/HP와 누적 보상 진행 띠, 모험은 메인 챕터 카드+2열 보조 콘텐츠 카드(검수 fixture에서만 표시), 상점은 4개 내부 카테고리와 개별 상품 카드를 사용했다. 2026-12-05 현재 장비는 2열 슬롯/2열 인벤토리이며 상세는 [UI_UX.md](UI_UX.md)에 기록한다.
- 이 표는 시각 구조를 채택한 기록이며, Capybara Go!/Archero 2의 수치·희귀도 표·상품·확률을 ORBRAWL 경제나 밸런스로 옮긴 기록이 아니다. 개발 클라이언트에 없는 데이터는 별도 검수 fixture에서만 그리며 실제 프로필/저장과 분리한다.


## 2026-12-14 Capybara Go! 동작 검토

[영상과 타임스탬프](UI_REDESIGN_RESEARCH.md#2026-12-14-메뉴-동작과-그래픽-검수)에 게임 녹화 세 편과 공개 미리보기 세 편을 구분해 기록했다. 관찰 대상은 선택 강조, 보상 등장, 팝업과 전환, 메뉴 구성이다. 이 자료로 교환 가격, 재화량, 확률이나 강화 비용을 확정하지 않았다.

## 2026-12-17 팝업과 수령 피드백

Capybara Go!의 [장비 상세](https://www.reddit.com/r/CapybaraGoGame/comments/1ryqpzg/) 4.70~5.74초, [보상](https://www.reddit.com/r/CapybaraGoGame/comments/1izrkuk/) 9.97~10.80초, [이벤트 선택창](https://www.reddit.com/r/CapybaraGoGame/comments/1ru9qy7/) 4.67~5.30초를 녹화 파일의 해당 구간에서 재확인했다. 배경, 설명, 하단 동작의 등장 순서와 보상 강조를 참고했다. 실제 입력 허용 시점과 수령 후 분류 유지 방식은 ORBRAWL에서 별도로 시험했다. [분석과 검수 결과](UI_REDESIGN_RESEARCH.md#2026-12-17-로비-입력과-전환-검수)를 참조한다.

## 2026-12-18 로비 전환 재대조

위 세 녹화 구간의 프레임을 다시 확인했다. 장비 보석은 5.03초에 작게 나타나고 5.37초에 하단 동작이 보였다. 운송 보상은 10.30초에 작은 아이템과 띠를 주변의 어두운 화면에서 분리했다. 선택창은 4.84~5.17초에 크기가 변하는 동안에도 항목과 동작의 구분을 유지했다. 이번에는 새 탭의 그림이 처음 그려질 때 빠지지 않는지, 상세와 결과의 순서가 유지되는지를 확인했다. [비교 조건](UI_REDESIGN_RESEARCH.md#2026-12-18-첫-진입과-반복-전환)을 참조한다.

## 2026-12-20 전투 영상 확인

[회랑 전투 검수](DUEL_REVIEW.md)에 Ball of Ages 스토어 영상 구간, Weapon Ball Fight와 Earclacks의 타임라인 미리보기, 관찰 범위와 적용 내역을 구분해 기록했다.

이어서 같은 전투의 Godot 실행 전후를 비교했다. Ball of Ages 미리보기의 접점과 피해 표시 분리, Earclacks의 무기별 실루엣과 잔상, Weapon Ball Fight의 투사체와 가장자리 설치물 구분을 검수 기준으로 삼았다. 회전검 끝의 잔상과 발사 지점이 고정된 보스 예고, 벽 쇠뇌의 위치를 실제 경기에서 확인했다. 타사 영상에서 피해량, 충돌 반경이나 공격 주기를 추정해 적용하지 않았다. [검수 기록](DUEL_REVIEW.md#전투-아트-비교)에 ORBRAWL 녹화 시점과 확인 범위를 남겼다.

## 2026-12-26 무기별 접점 재검토

[Ball of Ages 스토어](https://apps.apple.com/us/app/ball-of-ages/id6759306715) 공개 영상 1.20~2.20초 구간을 재검토했다. 아래 네 영상은 약 1초 간격의 공개 타임라인 미리보기다. 연속 재생으로 관찰한 프레임 단위 판정이나 속도 자료로 사용하지 않았다.

| 공개 타임라인 | 화면에서 구별되는 것 | 회랑에 적용한 기준 |
|---|---|---|
| [사슬과 횃불](https://www.youtube.com/shorts/hOPLm9WGWoI) 약 9~17초 | 몸체와 길게 떨어진 머리, 작은 불씨들 | 자루와 망치 머리 접촉을 구분하고 외벽에 남은 표식을 따로 읽게 한다. |
| [시미터와 몽둥이](https://www.youtube.com/shorts/F8NzlA36sv4) 약 18~26초 | 휜 날과 뭉툭한 타격면의 차이 | 적의 붉은 휜 칼과 주인공의 은청색 단검을 분리했다. |
| [삼지창과 수리검](https://www.youtube.com/shorts/eT-UjNvGr_Q) 약 9~17초 | 긴 축을 따라 난 무기와 흩어진 회전체 | 분리되는 창촉, 모서리의 바늘, 굴렁쇠의 크기와 궤적을 다르게 했다. |
| [지팡이와 낫](https://www.youtube.com/shorts/398ilRErApU) 약 9~17초 | 원형 흔적과 날의 위치가 구분된다. | 종의 발동 지점과 남은 테두리를 분리하고 투사체와 다른 시각 언어를 썼다. |

제작한 벡터와 음향은 [출처 문서](../client/godot/assets/ui/ASSET_PROVENANCE.md)에 기록한다. 참고 파일은 프로젝트에 포함하지 않는다.
