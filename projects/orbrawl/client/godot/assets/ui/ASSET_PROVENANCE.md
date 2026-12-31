# ORBRAWL Godot 메뉴 UI 에셋 출처

## 2026-12-31 상점과 여정 배너

`atlas_rpg/`의 독립 SVG 8개는 ORBRAWL 전용으로 직접 작성했다. 추가 외부 라이선스 의존성은 없다. 상업 게임 캡처는 화면 배치 비교에만 사용했다.

|원화|크기|쓰임|
|---|---|---|
|`market_oak.svg`|720×108|상점 고정 분류 띠|
|`market_active.svg`, `market_idle.svg`|178×96|분류 선택과 기본 상태|
|`market_focus.svg`|686×222|S 무기 여섯 종을 올리는 배경|
|`market_crate.svg`|680×410|일반 선택 상자 배경|
|`road_grove.svg`, `road_twins.svg`, `road_crown.svg`|380×236|첫 관문 숲길, 쌍둥이 문의 두 창, 수호자 일륜의 배경|

상자 그림과 S 배너의 `shop_elite.svg`, 장비 SVG, 적 초상 `ranger.png`·`sentinel.png`·`warden.png`는 기존 프로젝트 에셋이다. 배경과 아이콘·문구·조작 영역은 분리한다.

## 2026-12-31 장비 메인·성장·공용 탭

`atlas_rpg/`의 ORBRAWL 자체 벡터 원화로, 외부 게임 픽셀이나 추가 라이선스 파일은 포함하지 않는다.

|종류|파일과 용도|
|---|---|
|신규 6개|장비 배경 `gear_paper.svg`, 빈 슬롯 `pocket.svg`, 부위 표시 `stamp_weapon.svg`·`stamp_armor.svg`·`stamp_ring.svg`·`stamp_charm.svg`|
|신규 6개|전투력 `crest.svg`, 능력치 바탕 `statbed.svg`, 바로가기 띠 `belt.svg`, 슬롯 강화 `upgrade.svg`, 가방 제목 `stash.svg`, 정렬·합성 버튼 `aqua.svg`|
|신규 1개|성장 배경의 빛과 별 `growth_sky.svg`|
|수정 5개|능력치 카드 `stat_max_hp.svg`·`stat_attack.svg`·`stat_defense.svg`, 선택·비선택 탭 `tab_lit.svg`·`tab_rest.svg`|

## 2026-12-31 장비 상세창

`atlas_rpg/` 아래 독립 SVG 17개를 ORBRAWL용으로 직접 작성했다. 외부 이미지나 아이콘을 추출하지 않았고 추가 제3자 라이선스 의존성은 없다.

- `folio.svg`는 높이가 변하는 종이 패널, `folio_epic.svg`와 `folio_legend.svg`는 이름과 등급 리본이다.
- `folio_band.svg`와 `folio_row.svg`는 제목 띠와 채색 가능한 행이다. `folio_gem.svg`와 `folio_lock.svg`는 적용 상태와 잠긴 효과를 표시한다.
- `folio_mark.svg` 위에 `folio_weapon.svg`, `folio_armor.svg`, `folio_ring.svg`, `folio_charm.svg` 중 하나를 배치해 부위를 구분한다.
- `folio_water.svg`, `folio_lime.svg`, `folio_idle.svg`는 보조·주요·비활성 행동, `folio_close.svg`와 `folio_undo.svg`는 닫기와 합성 되돌리기다. 아이템과 재화는 기존 게임 에셋을 재사용한다.

## 2026-12-30 · 획득과 성장

`atlas_rpg/prism.svg`는 이전 버전 장비 상세창의 결과 배경이다. `atlas_rpg/radiance.svg`는 획득한 장비, 강화한 능력, 새 누적 상자 뒤에 잠시 나타나는 빛살이다. 두 파일 모두 프로젝트용으로 직접 작성한 독립 SVG다. 제3자 원본과 별도 라이선스 의존성은 없다.

> 망치와 연계 타격용 [추가 그림 6개, 연계 배너와 5개 효과음의 원본·배합](../../../../docs/COMBAT_ART_SOURCES.md)을 별도로 기록했다.

> 2026-12-27 전투 교체분의 [원화 요청, 개별 파일, 효과음 원본과 배합](../../../../docs/COMBAT_ART_SOURCES.md)을 참조한다. 아래 초기 전투 공 SVG, 기존 카드와 합성 전투음에 관한 기록은 이전 버전의 이력이다.

## 새 독립 에셋

| 파일 | 형식 | 용도 | 출처 |
|---|---|---|---|
| `icons/armor-breastplate.png` | 투명 PNG, 1280×1280 | 갑옷 슬롯/장비 카드 | 2026-12-04 OpenAI image_gen으로 ORBRAWL 기존 홈 아이콘의 판타지 광택·외곽선 스타일에 맞춰 신규 생성 |
| `icons/defense-shield.png` | 투명 PNG, 1280×1280 | DEF 능력치/방어 슬롯 | 동일 |
| `icons/equipment-ring.png` | 투명 PNG, 1280×1280 | 반지 슬롯/인벤토리 | 동일 |
| `icons/equipment-amulet.png` | 투명 PNG, 1280×1280 | 장신구 슬롯/인벤토리 | 동일 |
| `icons/health-heart.png` | 투명 PNG, 1280×1280 | HP 능력치/성장 카드 | 동일 |
| `frames/button_gold.svg` | SVG NinePatch | 주요 확인/강화 CTA 배경 | ORBRAWL용으로 직접 작성 |
| `frames/button_violet.svg` | SVG NinePatch | 보조 버튼·선택하지 않은 카테고리 | ORBRAWL용으로 직접 작성 |
| `frames/item_common.svg` | SVG NinePatch | 일반 아이템 프레임 | ORBRAWL용으로 직접 작성 |
| `frames/item_rare.svg` | SVG NinePatch | 희귀 아이템 프레임 | ORBRAWL용으로 직접 작성 |
| `frames/item_epic.svg` | SVG NinePatch | 영웅/에픽 아이템 프레임 | ORBRAWL용으로 직접 작성 |
| `frames/item_legendary.svg` | SVG NinePatch | 전설/S 화면 예시 프레임 | ORBRAWL용으로 직접 작성 |
| `frames/modal_panel.svg` | SVG NinePatch | 팝업의 불투명 배경·테두리·상단 강조선 | ORBRAWL용으로 직접 작성 |
| `frames/close_button.svg` | SVG NinePatch | 팝업 닫기용 독립 버튼 표면 | ORBRAWL용으로 직접 작성 |
| `frames/content_surface.svg` | SVG NinePatch | 정보 패널용 낮은 대비의 단일 프레임 배경 | ORBRAWL용으로 직접 작성 |
| `icons/close_x.svg` | SVG 아이콘 | 팝업 닫기 아이콘 | ORBRAWL용으로 직접 작성 |

## 2026-12-05 메뉴 리디자인 추가 에셋

| 파일 | 형식 | 용도 | 출처 |
|---|---|---|---|
| `dungeons/gold-vein.png` | PNG, 1280×1280 | 모험의 골드 던전 카드 배경 | OpenAI image_gen으로 ORBRAWL을 위해 신규 생성. 원작 이미지 입력/복제 없음 |
| `dungeons/crystal-grotto.png` | PNG, 1280×1280 | 모험의 강화 재료 던전 배경 | 동일 |
| `dungeons/guardian-arena.png` | PNG, 1280×1280 | 모험의 보스 도전 배경 | 동일 |
| `dungeons/ancient-tower.png` | PNG, 1280×1280 | 모험의 장기 도전 카드 배경 | 동일 |
| `frames/chapter_surface.svg` | SVG NinePatch | 메인 챕터 진행·CTA 패널 | ORBRAWL UI용 직접 제작 |
| `frames/equipment_surface.svg` | SVG NinePatch | 장착 장비 정보와 슬롯 패널 | 동일 |
| `frames/inventory_surface.svg` | SVG NinePatch | 보유 장비/필터/인벤토리 패널 | 동일 |
| `frames/stat_summary.svg` | SVG NinePatch | ATK/DEF/HP/전투력 요약 | 동일 |
| `frames/power_summary.svg` | SVG NinePatch | 성장 화면 총 전투력 강조 | 동일 |
| `frames/reward_surface.svg` | SVG NinePatch | 누적 성장 보상 트랙 | 동일 |
| `frames/growth_attack.svg` | SVG NinePatch | 공격력 전용 성장 행 | 동일 |
| `frames/growth_defense.svg` | SVG NinePatch | 방어력 전용 성장 행 | 동일 |
| `frames/growth_health.svg` | SVG NinePatch | 체력 전용 성장 행 | 동일 |
| `frames/dungeon_art_frame.svg` | 투명 SVG NinePatch | 던전 일러스트 위에 씌우는 희귀도 색조 테두리 | 동일. 내부를 투명하게 유지해 배경 그림을 가리지 않음 |
| `frames/dungeon_caption.svg` | SVG NinePatch | 던전 아트의 하단 텍스트 대비용 페이드 캡션 | 동일 |

## 2026-12-06 장비·성장 2차 레이아웃 에셋

| 파일 | 형식 | 용도 | 출처 |
|---|---|---|---|
| `backgrounds/equipment_loadout_stage.png` | PNG | 장비 캐릭터/슬롯 무대 배경 | OpenAI image_gen으로 ORBRAWL용 신규 생성. Capybara Go! 원본 에셋 입력 없음 |
| `backgrounds/growth_showcase_stage.png` | PNG | 성장 캐릭터 전시 배경 | OpenAI image_gen으로 ORBRAWL용 신규 생성. Capybara Go! 원본 에셋 입력 없음 |
| `frames/equipment_inventory_surface.svg` | SVG NinePatch | 장비 인벤토리 표면 | ORBRAWL UI용으로 직접 제작 |
| `frames/inventory_filter_active.svg` | SVG NinePatch | 선택된 인벤토리 품질 필터 표면 | ORBRAWL UI용으로 직접 제작 |
| `frames/growth_stat_card.svg` | SVG NinePatch | HP/ATK/DEF 성장 카드 표면 | ORBRAWL UI용으로 직접 제작 |

## 2026-12-12 상점·모험 배너 에셋

| 파일 | 형식 | 용도 | 출처 |
|---|---|---|---|
| `frames/shop_section_ribbon.svg` | SVG NinePatch | 상점 카테고리 제목 바 | ORBRAWL UI용으로 직접 제작 |
| `frames/shop_category_rail.svg` | SVG NinePatch | 상점 내부 카테고리 고정 레일 | 동일 |
| `frames/shop_product_elite.svg` | SVG NinePatch | 기본 장비 상자 상품 배너 바탕 | 동일 |
| `frames/shop_product_hero.svg` | SVG NinePatch | 상위 장비 상자 상품 배너 바탕 | 동일 |
| `frames/shop_item_callout.svg` | SVG NinePatch | 상품별 구성 설명 말풍선 패널 | 동일 |
| `frames/shop_draw_multi.svg` | SVG NinePatch | 10회 뽑기 CTA 표면 | 동일 |
| `frames/adventure_chapter_banner.svg` | SVG NinePatch | 챕터 진행·아트·CTA를 담는 가로 배너 | 동일 |
| `frames/adventure_banner.svg` | SVG NinePatch | 던전 종류별 가로 목록 배너 | 동일 |

각 프레임은 용도별로 분리한 벡터 에셋이며 NinePatchRect로 배치한다. 사용자가 제공한 Capybara Go! 스크린샷의 원본 UI·그림·문구를 복사하지 않았다. 상품 상자 및 던전/공 캐릭터 그래픽은 별도 ORBRAWL 에셋으로 유지한다.

Godot 에디터/CLI가 생성한 `.import` 파일은 SVG/PNG 리소스의 가져오기 설정 메타데이터다. 이미지 원본과 구분되며 별도 수작업 아트가 아니다.

AI 생성 PNG는 사용자가 제공한 ORBRAWL UI 아트 방향을 참고해 새로 생성했다. Capybara Go!, Archero 2 또는 다른 상용 게임의 원본 캐릭터·로고·아이콘·UI 이미지를 잘라 쓰거나 벡터화하지 않았다. SVG 프레임은 직접 작성했으며 NinePatchRect로 크기를 조절한다. 이 에셋들은 구현된 메인 메뉴 화면의 사용 범위에 한정한다.

## 기존 ORBRAWL 에셋 재사용

상단 프로필/재화, 다섯 하단 탭, 상자, 상품, 무기 및 배경용 독립 그래픽은 `assets/home/capybara_review/`에 있는 ORBRAWL 자체 에셋을 재사용한다. 화면 프레임은 `header_plate.svg`, `avatar_frame.svg`, `currency_chip.svg`, `nav_rail.svg`, `menu_panel.svg`, `reward_track.svg`, `reward_fill.svg`를 NinePatchRect로 불러온다. 버튼 표면과 아이콘, 글자는 서로 다른 UI 노드다.

글꼴은 기존 `assets/fonts/NotoSansKR-Variable.ttf` 및 `assets/fonts/OFL.txt`를 유지한다. 메뉴 화면은 Godot `FontVariation`으로 Noto Sans KR 가변 글꼴의 굵기 축을 사용한다.

## UI 검수 데이터와 실제 데이터

`tests/ui_review_fixture.gd`의 상품·보유 장비·던전·성장 수치는 UI 렌더링 검수만을 위한 샘플이다. 일반 게임 실행은 이 fixture를 로드하지 않는다. 샘플은 `ProfileStore`에 저장되지 않고 재화/보상/장비/성장을 변경하지 않는다. 정상 실행에서 실제 프로필에 데이터가 없는 화면은 빈 상태 또는 비활성 상세로 표시한다.

외부 이미지 URL과 직접 열람/검색 인덱스 구분은 [`UI_REDESIGN_RESEARCH.md`](../../../../docs/UI_REDESIGN_RESEARCH.md) 및 [`BENCHMARKS.md`](../../../../docs/BENCHMARKS.md)를 참조한다. 상용 게임의 캡처·리소스는 프로젝트에 포함하지 않는다.


## 2026-12-14 로비 GUI 키트

`assets/ui/atlas_rpg/`의 독립 SVG 47종과 배너 셰이더는 이번 작업에서 직접 작성한 ORBRAWL 전용 소스다. 외부 아이콘 팩이나 원작 캡처의 픽셀은 포함하지 않았다. 별도의 제3자 라이선스를 부여하지 않는다. 아래 목록은 확장자를 생략했다.

| 파일 | 용도 |
|---|---|
| key_sun, key_sky, key_leaf, key_slate, key_coral, key_launch | 주요·보조·다중·비활성 버튼, 경고용 변형, 전투 시작 |
| tab_rest, tab_lit, face, hud, pill | 탭 기본과 선택, 프로필, 상단 바, 금액과 상태 표시 |
| panel, paper, notice, title, journey, track, fill | 본문, 상세, 전투력 띠, 팝업 머리, 보상 배너, 진행도 바탕 및 채움 |
| halo, ground, sky, exit, arrow, tick, lock | 빛, 그림자, 배경, 닫기, 화살표, 완료, 잠금 |
| slot_legend, slot_epic, slot_rare, slot_basic | 전설·영웅·희귀·기본 프레임 |
| shop_elite, shop_myth, shop_market, speech, shelf | 상자와 보급품 배너, 설명, 분류 제목 |
| stat_attack, stat_defense, stat_max_hp | 공격력, 방어력, 체력 카드 |
| horizon_story, horizon_gold, horizon_materials, horizon_boss, horizon_tower, edge | 여정과 네 도전 배너 하부 및 공통 윤곽 |
| orbit, sigil, spark, veiling | 발판, 문양, 반짝임과 명암 |
| horizon.gdshader | 도전 배너 그림의 왼쪽 경계 혼합 |

`assets/ui/backgrounds/night_market.png`는 OpenAI 내장 이미지 생성 도구로 제작한 신규 상점 무대다. 남색 진열대, 양옆의 물약과 랜턴, 비어 있는 중앙 받침대를 요청했다. OpenAI 서비스 이용 조건에 따른 생성물이며 별도 무료 에셋 라이선스나 독점성을 주장하지 않는다. 상품, 아이콘, 문자, 버튼은 런타임에 따로 배치한다.

기존 공, 아이콘, 배경과 Noto Sans KR은 원래 출처와 OFL 고지를 유지했다. 축소용 밉맵 설정은 로비 리소스에만 적용했다. 원작 영상, 스크린샷, 비교판은 프로젝트에 포함하지 않았다.

### 2026-12-14 로비 추가 에셋

| 경로 | 용도 | 제작과 사용 근거 |
|---|---|---|
| `backgrounds/sunset_terrace.png` | 홈의 황혼 테라스와 깃발 | OpenAI 이미지 생성 도구로 새로 제작 |
| `backgrounds/armory.png` | 여섯 슬롯 뒤의 햇빛 드는 무기고 | OpenAI 이미지 생성 도구로 새로 제작 |
| `backgrounds/starlight.png` | 성장 화면의 별빛 정원 | OpenAI 이미지 생성 도구로 새로 제작 |
| `atlas_rpg/chapter_wings.svg` | 챕터 번호 양옆의 날개 문장 | 프로젝트용으로 직접 작성한 벡터 |
| `atlas_rpg/scroll_grip.svg` | 스크롤 가능한 메뉴의 위치 표시 | 프로젝트용으로 직접 작성한 벡터 |

경로는 이 문서의 폴더 기준이다. 새 PNG는 배경 레이어만 담으며 기존 공, 문자, 재화와 버튼은 별도 노드다. 생성물에 OpenAI 서비스 이용 조건이 적용된다. 새 SVG에는 외부 도형이나 글꼴이 포함되지 않는다. 유료 리소스, 원작 게임 이미지 및 영상 프레임을 게임에 넣지 않았다.

### 2026-12-17 로비 구성 요소

| 경로 | 용도 | 출처 |
|---|---|---|
| `atlas_rpg/display_dais.svg` | 상점에서 상자와 첫 보급품 아래에 놓는 타원형 받침대 | ORBRAWL용으로 새로 작성한 벡터 |
| `atlas_rpg/receipt.svg` | 구간 보상과 보급품 수령 시 상세창 위의 알림 띠 | ORBRAWL용으로 새로 작성한 벡터 |

두 파일 모두 외부 도형, 글꼴, 게임 캡처를 포함하지 않는다. 별도 제삼자 에셋 사용료나 라이선스는 없다. 문구, 품목과 그림자는 별도 노드다. 검수용 GUI 시트에는 기존 파일을 합쳐 SVG 51개와 배경 PNG 4개를 표시했다.

`icons/`의 armor-breastplate, defense-shield, equipment-amulet, equipment-ring, health-heart와 `../home/capybara_review/`의 adventure_shortcut, content_menu, growth_shortcut은 Godot 가져오기 설정에서 긴 변을 최대 512px로 제한했다. 원본 PNG와 기존 이용 조건은 그대로다.

### 2026-12-18 여정 안내와 선택 탭

| 경로 | 변경과 용도 | 출처 |
|---|---|---|
| `atlas_rpg/guide.svg` | 688×64 비율의 전용 여정 안내 띠. 제목과 상태 사이에 표시를 두고 문구는 별도 레이블로 유지 | ORBRAWL용 신규 벡터 |
| `atlas_rpg/tab_lit.svg` | 활성 탭의 빛살, 두 별, 외곽 광택과 하단 두께 조정 | 기존 ORBRAWL 벡터를 직접 수정 |
| `atlas_rpg/veiling.svg` | 수직 명암을 유지하고 원본 폭을 8px로 축소 | 기존 ORBRAWL 벡터를 직접 수정 |

외부 래스터, 글꼴이나 타사 도형을 새로 포함하지 않았다. 검수 시트는 이 폴더의 `atlas_rpg/` SVG 52개와 `backgrounds/` PNG 4개를 모아 표시한다.

원본 PNG 및 기존 이용 조건은 유지했다. Godot 가져오기 설정의 긴 변 상한은 `../home/orb_knight_hero.png` 1024, 위 12월 17일 아이콘 목록 중 `icons/` 5개는 384, `../home/capybara_review/` 3개는 224다. `atlas_rpg/sky.svg`의 래스터 배율은 0.5다. `dungeons/`의 ancient-tower, crystal-grotto, gold-vein, guardian-arena는 960, `backgrounds/night_market.png`는 1152로 제한했다. 이 다섯 장과 `../home/verdant_portal_background.png`에는 축소용 밉맵을 생성한다.

## 2026-12-20 전투 전용 에셋

`../combat/`의 SVG 32개는 ORBRAWL용으로 직접 작성한 벡터 원본이다. 외부 게임에서 추출한 그림이나 소리는 없다. 프로젝트 기존 배경 sunset_terrace, atlas_rpg 패널·버튼, 통화 아이콘과 Noto Sans KR은 위 기록의 이용 조건을 유지한다.

- 공 5종은 knight, duelist, lancer, ranger, warden이다.
- 장비와 발사체 8종은 sword, fang, spear, bow, hammer, arrow, bolt, shooter다.
- 경기장과 효과 4종은 court, door, rift, impact다.
- HUD와 결과 장식 8종은 pause, plaque, banner, wing, blue, coral, jade, charge다.
- 스킬 그림 7종은 echo, twin, salvo, fury, wind, vital, siphon이다.
- `scripts/combat/duel_audio.gd`에서 자체 합성한 벽 접촉, 타격, 반격, 격파, 발사 및 문 효과음을 사용한다.

### 2026-12-20 전투 아트 개정

`../combat/`의 전투 SVG는 총 51개다. 기존 20개를 수정하고 19개를 추가했다. 아래 이름은 확장자를 생략했다. 모두 ORBRAWL용으로 직접 작성한 벡터이며 외부 이미지나 소스 파일을 포함하지 않는다. 프로젝트와 동일한 배포 조건을 따르며 추가 외부 라이선스는 없다. 편집 가능한 원본과 Godot 가져오기 설정을 함께 관리한다.

| 용도 | 수정 | 추가 |
|---|---|---|
| 공과 스카프 | knight, duelist, lancer, ranger, warden | streamer |
| 검 두 종류, 창, 활, 망치, 쇠뇌와 받침 | sword, fang, spear, bow, hammer, shooter | mount |
| 일반 화살, 검기, 쇠뇌 화살, 보스 탄 | arrow, bolt | quarrel, blast |
| 바닥, 충격, 조준, 발사 표식, 광원, 검과 투사체 잔상, 파편, 격파와 열린 문 | court, impact | aim, mark, glow, swing, wake, spark, shatter |
| 체력계 틀과 채움 |  | hp, blood |
| 구간명, 교전 상태, 충전과 스킬 장착 영역, 빈 자리, 선택 카드와 강조 | banner, plaque | rack, socket, dormant, choice, skill_aura |
| 검기, 쌍검, 일제 사격, 연환검 | echo, twin, salvo | chain |

## 회랑 통합 3차 · 2026-12-27

`res://assets/combat/`에 전용 SVG 63개를 추가했다. 이 프로젝트에서 경로와 그라디언트를 직접 작성하거나 프로젝트 자체 SVG를 변형했다. 새 외부 소재, 유료 팩, 타사 캡처·아이콘이나 외부 라이선스 의존성을 추가하지 않았다. 기존 프로젝트 자산의 이용 조건을 유지한다.

| 파일명 (.svg) | 사용 위치 |
|---|---|
| gear/ 아래 34개 | [대여 장비 목록](../../scripts/combat/armory.gd)의 각 아이템 ID 하나에 같은 이름의 장비 상세·슬롯·아이콘 한 개가 대응한다. |
| relic_mirror, relic_marlin, relic_vesper, relic_tailor, relic_goose, relic_magpie | 일반군과 구별되는 S군 실물 무기, HUD 및 장비 화면 |
| dagger, staff, fin, shaft | 쌍단검, 지팡이, 발사된 촉과 남은 자루 |
| sentinel, guard, pillar, rail | 방패병 얼굴·방패, 기둥과 복도의 레일 |
| bell, cut, hoop, ink, moon, petal, seed, shuttle, wave, courier | 종, 절단, 굴렁쇠, 도장, 조각, 꽃잎, 씨, 제기, 파동, 씨를 나르는 새 |
| lantern, letter, paper_kite, parcel, top | 등불, 우편소, 연, 달항아리, 팽이 조우 |
| knight, sword, swing (기존 3개 수정) | 기사 투구·스카프, 검날, 휘두른 자리의 짧은 잔상 |

효과음은 `scripts/combat/duel_audio.gd`에서 자체 파형·감쇠와 독립 난수의 잡음으로 합성한다. 녹음 샘플과 음악 파일은 추가하지 않는다. 글꼴은 기존 Noto Sans KR과 OFL을 유지한다.
