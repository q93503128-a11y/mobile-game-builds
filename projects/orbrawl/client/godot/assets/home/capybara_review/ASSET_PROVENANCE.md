# 홈 화면 재현 에셋 출처 및 매핑

## 출처

이 폴더의 PNG 그래픽은 ORBRAWL용으로 새로 생성했다. Capybara Go! 스크린샷은 화면 비율·레이아웃·시각적 위계를 관찰하는 데만 사용했으며, 원작 화면이나 아이콘을 잘라 붙이지 않았다. 외부 게임의 로고, 캐릭터, 상품 이미지도 가져오지 않았다.

`source/`는 생성 원본 배경·아이콘·버튼 아틀라스를 보관하는 로컬 작업 폴더다. `.gdignore`로 Godot 스캔·내보내기에서 제외하고, `.gitignore`로 원본 시트와 import 캐시를 PR에 넣지 않는다. 실제 화면에서 쓰는 개별 아이콘과 버튼 표면은 별도 PNG로 버전 관리한다. 버튼 배경과 콘텐츠 아이콘은 별도 UI 노드로 유지한다.

## 장면별 매핑

| 에셋 | 사용 위치 |
|---|---|
| `twilight_arena.png` | 세로형 판타지 경기장 배경 |
| `chapter_event_banner.png` | 상단 중앙 챕터 진척 보상 배너; 진행 값과 상자 상태는 실제 프로필 데이터 |
| `primary_start_button.png` | 전투 시작 CTA 배경; 아이콘과 문구는 별도 UI |
| `content_menu.png` | 좌측 상단 콘텐츠 메뉴 버튼 |
| `growth_shortcut.png`, `adventure_shortcut.png` | 하단 좌우 대형 성장/모험 버튼 표면; 아이콘·문구 분리 |
| `nav_tiles/*.png` | 하단 5개 탭의 개별 배경 표면; 각 탭 아이콘·문구 분리 |
| `icons/profile_orb.png` | 기존 플레이어 공 아바타 |
| `icons/currency_*.png` | 보석·골드·성장 재료 |
| `icons/reward_chest_*.png` | 챕터 보상 상자 3개 |
| `icons/gift_parcel.png`, `icons/offer_bundle.png` | 진척 보상 및 예시 상품 진입 |
| `icons/shortcut_*.png` | 상점·장비·홈·모험·성장·보상 바로가기 |
| `icons/weapon_swords.png` | 전투력 및 전투 시작 표식 |

## 재사용 벡터 프레임

`frames/`의 SVG는 ORBRAWL 전용으로 작성했다. `header_plate.svg`, `currency_chip.svg`, `avatar_frame.svg`, `status_strip.svg`, `reward_track.svg`, `reward_fill.svg`, `menu_panel.svg`, `nav_rail.svg`는 Godot `NinePatchRect`로 사용한다. `hero_ground_shadow.svg`, `chapter_arrow_left.svg`, `chapter_arrow_right.svg`, `plus_badge.svg`, `claim_check.svg`는 개별 정적 그래픽이다.

## 데이터와 글꼴

프로필 이름, 레벨, 전투력, 골드, 보석, 재료, 챕터 진행도와 상자 수령 상태는 기존 `ProfileStore` 데이터에서 읽는다. 기존 데이터에 에너지 값이 없어 에너지 수량·입장 비용·재화량을 새로 표시하지 않는다. 상품 카드는 기존 예시 상품 화면으로 연결한다.

`assets/fonts/NotoSansKR-Variable.ttf`는 Google Fonts의 Noto Sans KR 배포본이고 OFL 전문이 함께 포함돼 있다. 글꼴은 이 작업에서 교체하지 않았다.
