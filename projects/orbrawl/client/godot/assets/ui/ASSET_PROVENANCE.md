# ORBRAWL Godot 메뉴 UI 에셋 출처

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

AI 생성 PNG는 사용자가 제공한 ORBRAWL UI 아트 방향을 참고해 새로 생성했다. Capybara Go!, Archero 2 또는 다른 상용 게임의 원본 캐릭터·로고·아이콘·UI 이미지를 잘라 쓰거나 벡터화하지 않았다. SVG 프레임은 직접 작성했으며 NinePatchRect로 크기를 조절한다. 이 에셋들은 구현된 메인 메뉴 화면의 사용 범위에 한정한다.

## 기존 ORBRAWL 에셋 재사용

상단 프로필/재화, 다섯 하단 탭, 상자, 상품, 무기 및 배경용 독립 그래픽은 `assets/home/capybara_review/`에 있는 ORBRAWL 자체 에셋을 재사용한다. 화면 프레임은 `header_plate.svg`, `avatar_frame.svg`, `currency_chip.svg`, `nav_rail.svg`, `menu_panel.svg`, `reward_track.svg`, `reward_fill.svg`를 NinePatchRect로 불러온다. 버튼 표면과 아이콘, 글자는 서로 다른 UI 노드다.

글꼴은 기존 `assets/fonts/NotoSansKR-Variable.ttf` 및 `assets/fonts/OFL.txt`를 유지한다. 메뉴 화면은 Godot `FontVariation`으로 Noto Sans KR 가변 글꼴의 굵기 축을 사용한다.

## UI 검수 데이터와 실제 데이터

`tests/ui_review_fixture.gd`의 상품·보유 장비·던전·성장 수치는 UI 렌더링 검수만을 위한 샘플이다. 일반 게임 실행은 이 fixture를 로드하지 않는다. 샘플은 `ProfileStore`에 저장되지 않고 재화/보상/장비/성장을 변경하지 않는다. 정상 실행에서 실제 프로필에 데이터가 없는 화면은 빈 상태 또는 비활성 상세로 표시한다.

외부 이미지 자료 URL과 화면 관찰의 날짜/한계는 `docs/BENCHMARKS.md`의 2026-12-04 시각 자료 기록에 둔다. 상용 게임의 캡처·리소스는 프로젝트에 포함하지 않는다.
