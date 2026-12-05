# 홈 화면 에셋 출처 및 매핑 — 이전 시안

> 아래 표는 이전 홈 시안의 기록이다. 현재 홈 화면은 `capybara_review/`의 새 독립 에셋을 사용한다. 현재 에셋의 출처·매핑은 [`capybara_review/ASSET_PROVENANCE.md`](capybara_review/ASSET_PROVENANCE.md)를 본다.

## 생성형 이미지에서 파생한 독립 아이콘

`home_icons_atlas.png`는 ORBRAWL용 캐주얼 판타지 아이콘 아틀라스 원본이다. 이 파일은 별도 게임의 화면이나 원본 UI를 복사한 자료가 아니며, 생성형 이미지로 제작했다. 원본은 재생성·수정 시 확인할 수 있도록 보관하고 실제 UI에서는 개별 PNG만 사용한다.

| 파일 | 홈 사용 위치 |
|---|---|
| `icons/orb_logo.png` | 프로필 아바타 및 ORBRAWL 워드마크의 심벌 |
| `icons/coin.png` | 골드 재화 |
| `icons/gem.png` | 보석 재화 |
| `icons/growth_token.png` | 강화 재료 재화 |
| `icons/swords.png` | 전투력 및 전투 시작 |
| `icons/chest_gold.png` | 진척 보상 제목 및 첫 상자 |
| `icons/chest_blue.png` | 두 번째 진척 상자 |
| `icons/chest_purple.png` | 세 번째 진척 상자 |
| `icons/chest_gift.png` | 예시 상품 카드 |
| `icons/shop.png` | 하단 상점 |
| `icons/armor.png` | 하단 장비 |
| `icons/home.png` | 하단 홈 |
| `icons/compass.png` | 하단 모험 |
| `icons/growth.png` | 하단 성장 |

아틀라스의 아이콘은 투명 여백을 보존해 개별 PNG로 잘랐다. 사용하지 않는 셀은 별도 에셋으로 등록하지 않았다. 버튼 동작, 보상 상태, 실제 재화 값은 각 UI 노드가 게임 데이터에서 읽는다.

## 재사용 UI 프레임

`frames/`의 SVG는 ORBRAWL 전용으로 작성했다. `button_blue.svg`, `button_gold.svg`, `button_gold_cta.svg`, `panel_navy.svg`, `panel_offer.svg`, `resource_chip.svg`, `progress_track.svg`, `progress_fill.svg`는 Godot `NinePatchRect`로 늘려 사용한다. 모서리와 테두리는 보존하고 가운데 영역을 확장한다. `plus_badge.svg`, `claim_check.svg`, `character_shadow.svg`는 독립 정적 이미지다.

승인 시안과 다른 상용 게임의 이미지·아이콘·프레임 파일 자체는 가져오지 않았다. 해당 자료는 배치와 정보 위계 참고에만 사용했다.

## 글꼴

`assets/fonts/NotoSansKR-Variable.ttf`와 `assets/fonts/NotoSansKR-OFL.txt`는 Google Fonts의 Noto Sans KR 배포 디렉터리에서 가져왔다. OFL 전문은 프로젝트에 동봉한다. 출처: <https://github.com/google/fonts/tree/main/ofl/notosanskr>. Godot에서는 가변 `wght` 축과 embolden 설정으로 홈 UI의 굵기를 조절한다. 다른 화면에서 사용하던 Gowun Dodum 파일은 제거하거나 교체하지 않았다.

## 기존 이미지

`orb_knight_hero.png`와 `verdant_portal_background.png`는 이번 변경에서 재생성하거나 편집하지 않았다. 기존 홈의 배경과 캐릭터를 유지하고 캐릭터 크기·위치 및 별도 발판 그림자만 조정했다.
