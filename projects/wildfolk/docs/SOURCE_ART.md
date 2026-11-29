# 품질 교정 Asset 출처

기본 세계/캐릭터/Item Icon은 기존 자체 제작 아트를 유지했다. 이번에는 Worn Overlay 네 PNG와 Dash, 글꼴만 교체했다. 최종 파일은 client/Assets/Wildfolk/Art 및 Resources에 있다. 기존 손/눈/아이템 Icon은 유지한다. Asset Generator는 큐레이션된 Overlay/Dash를 덮어쓰지 않는다.

Armor는 imagegen built-in 편집 모드로 제작했다. 기존 해당 Worn PNG를 편집 대상으로, 이번 작업에서 직접 캡처한 quality-baseline-equipment.png를 스타일 참고로 사용했다. 모두 투명 배경이다. 생성 픽셀을 다시 그리지 않고 투명 여백/기존150×150 Sprite Canvas에 맞추는 Import packaging만 수행했다. 원본은 로컬 generated_images에 보존한다.

공통 Prompt: direct overhead top-down, front/down; circular peach base and two small eyes visible through transparent open center/front; standalone wearable overlay only, no face/body/eyes/hands in output; natural dark outline, matte readable broad planes, no band/ring/front-view RPG chestplate, no neon/candy/pastel/text/horns.

| Asset | Prompt 차이 | 원본 생성 파일 |
|---|---|---|
| iron_head_worn | 넓은 round domed rear steel crown, substantial stepped side/cheek guards, transparent lower face opening, 2~3 large seams; grey headband 제거 | exec-ae17673e-5274-4d80-8d0e-9fabc4f5768d.png |
| iron_body_worn | broad steel shoulder plates and rear upper back plate, angular stepped silhouette, thicker than leather, open center/front, three steel-gray planes | exec-baab6edd-a9c3-4549-be01-6ab2d86ae658.png |
| leather_head_worn | stitched chestnut brown soft cap, three large leather segments, slim tapered sideguards, clear difference from domed steel, open lower center | exec-3cd003cd-98f5-4530-ad22-f084ef5f7822.png |
| leather_body_worn | thin brown upper back yoke, small layered shoulder flaps, narrow uneven tapered segments, sparse broad straps/stitches, open center | exec-c38098da-784c-4efe-91f2-a1bcdf218ca1.png |

원본 디렉터리: C:/Users/User/.codex/generated_images/01a132a7-29f9-7291-8050-442ea921a350/. 표는 사용한 디자인 Prompt 요약이며 같은 결과를 픽셀 단위로 재생성한다는 보장은 하지 않는다.

Dash는 [Lucide chevrons-right](https://github.com/lucide-icons/lucide/blob/main/icons/chevrons-right.svg)의 stroke를 무광 자연색으로 조정한96×96 PNG다. Art/dash-source.svg와 Lucide-LICENSE.txt에 원본/ISC 및 Feather MIT 고지를 보존한다. 외부 게임 Icon을 추출하지 않았다.

Font는 [Google Fonts Noto Sans KR](https://github.com/google/fonts/tree/main/ofl/notosanskr)의 wght500 static instance다. Resources/NotoSansKR.ttf와 NotoSansKR-OFL.txt를 함께 제공한다. 다른 앱/Windows 시스템 글꼴은 배포하지 않는다. 세부 최종 아트 품질·실기 가독성은 후속 사용자 검수 대상이다.


## 2026-10-15 신규 생물·구조물

사용자 지시에 따라 기존 tools/generate_visual_assets.py의 Pillow polygon/ellipse/line 제작을 ecology_art로 확장했다. rabbit/deer/sheep/skeleton/bone_hand/rusted_sword/wood_wall/stone_wall/wall_post/door_frame/door_leaf/wood_door/slingshot/goblin_tent/camp_box/pebble PNG가 실제 Art 폴더와 Prefab/Item에서 사용된다. --ecology-only로 이 부분만 재생성하며 기본 전체 실행도 같은 함수를 사용한다. 교체된 옛 벽·문 제작 블록은 제거했다.

이번에 시도한 imagegen 시트2개는 사용자 요청으로 원본 파일까지 폐기했고 프로젝트에 Import하지 않았다. 기존 Armor4개는 이전 큐레이션 결과를 유지한다. 새 애니메이션은 기존 캐릭터 손 Transform·새 Frame/Leaf Sprite와 Band LineRenderer를 시간에 따라 조작하며 외부 게임 애니메이션을 추출하지 않았다.


## 2026-10-15 Lowfire Home UI

Krita MCP의 native path/ellipse/line/polygon으로 Lowfire 소문자 혼합 lettering(815×215), 불씨색 i 점과 제본·종이 가장자리·접힌 귀가 있는 수첩 패널(768×896)을 제작했다. Imagegen/Blender/외부 게임 Asset을 사용하지 않았다. 캐릭터 아트 제작 방식은 기존 코드/Pillow다.

편집 원본: art-source/LowfireWordmark.kra, LowfireFieldJournal.kra. 실제 UI: client/Assets/Wildfolk/Art/lowfire_wordmark.png, lowfire_journal.png 및 Sprite import meta. Krita preview 뒤 Unity1920×1080 Home에서 확인했다. Krita의 기존 허용 폴더인 Documents/ChatGPT/테스트/LowfireHomeAssets로 저장/내보낸 다음 일반 파일 복사로 정본과 LIVE에 배치했다. 허용 루트/설정을 변경하지 않았다. 종이의 빈 중앙은 실제 Unity Button/Text를 배치하는 영역이며 메뉴 글자를 이미지에 굽지 않았다.

## 2026-10-16 초기 금속

tools/generate_metal_art.py의 결정적인 Pillow polygon 제작으로10개 PNG를 만들었다. Copper는 낮고 넓은 산화색 광맥, Tin은 갈라진 높은 회색층과 밝은 수평 결, Coal은 어두운 납작한 층상 덩어리다. 재료 아이콘7개와 resource sprite3개를 실제 Item/Prefab에서 사용한다. 기존 접촉 그림자/Health/HitFeedback을 공유하고 새 이미지 생성 모델/외부 게임 Asset/오디오를 사용하지 않았다. 1920×1080 숨김 Unity 자동 렌더의 원본 위치를 사람이 시각 검수했으며 실제 MCP/Game View 조작 테스트는 미수행이다.

## 2026-10-17 World Foundation v2

tools/generate_world_art.py의 Pillow polygon으로 cave/ruin/well/quarry/graveyard/campsite/mine 7개 landmark PNG를 제작했다. 기존 자연색/윤곽/접촉 그림자 계열이며 외부 게임 Asset이나 이미지 생성 모델을 사용하지 않았다. 실제 Unity MCP Game View 검수 화면은 docs/images/world-v2/에 보존한다. 환경 profile/terrain texture는 runtime world-coordinate sampling이며 이미지로 구운 거대 월드를 사용하지 않는다.

## 탐험 광원/길찾기 원본

tools/generate_exploration_art.py(Pillow)가 torch/torch_placed/compass/bearing_arrow 네 sprite를 직접 생성한다. 기존 코드 기반 캐릭터·자연색 아트 방식이며 외부 게임 image/code/asset을 추출하거나 AI 캐릭터 이미지를 추가하지 않았다.

## Workbench I–II Content Expansion (2026-10-18)

이번 신규 아이콘/무기/자연물/시설/문·울타리·Trap은 tools/generate_content_art.py(Pillow) 원본이다. 문은 동일 원본에서 고정 frame과 회전 leaf를 나누어 내보낸다. Krita bridge는 연결되지 않았으며 이미지 생성 도구나 외부 게임 asset은 사용하지 않았다.


## Workbench III 현재 상태 · 2026-10-19

III 원본 아트: tools/generate_tier_three_art.py(Pillow). 기존 Steel/Lantern 도형을 바탕으로 Diamond/Crystal 상위 표현을 만들고 Telescope/Beacon/포탑·모듈/산업 상자/Deep POI를 코드 도형으로 그렸다. 외부 게임의 sprite/model을 사용하지 않았다. 현재 최종 아트가 아니다.

## Sidegrade2-C 자체 아트

`tools/generate_sidegrade_art.py`가사냥꾼창의compact icon128×160과held128×353을직접Pillow로그린다. 무광목재·가공Bone보강·가죽결속·유지된철촉으로표현하며외부asset/layout은사용하지않았다. 기존CharacterFacing/PlayerCombat찌르기를재사용한다.


## Fishing2-D · 원본 생성

`tools/generate_fishing_art.py`의Pillow도형원본으로붕어(crucian_carp),농어(perch),고등어(mackerel),장어(eel),생선소분식(fish_portions)160×128아이콘을작성했다.둥근몸통/가시등/유선형꼬리/긴곡선으로실루엣을구분하며외부게임Asset을사용하지않았다.

## Class icons

6종 class_survivor/warrior/hunter/medic/explorer/engineer는 tools/generate_class_icons.py의 원형·잎·방패·활·십자·나침반·기어 기하 도형으로 직접 생성했다. 외부 이미지/폰트/에셋 없음.128×128 RGBA,384에서 축소. 기존 Lowfire 팔레트/Unity importer 사용.

## Camp Journal UI · 2026-10-22

기존 자체 제작 lowfire_journal.png/lowfire_wordmark.png, class/skill/item icon과 기존 Noto Sans KR/OFL를 재사용한다. tools/generate_journal_icons.py는 paper node/focus ring/seal/lock/Gold coin/Premium Gem 작은6PNG를 원본 Pillow 도형으로 작성한다. 광물 Crystal을 유료 Gem으로 사용하지 않는다. 새 외부 asset/유료 font/외부 게임 screenshot/code/layout을 게임에 포함하지 않는다. 연구용6게임 화면은 외부 로컬 폴더에서만 비교했고 URL/관찰만 REVIEW에 기록한다. Fanpot/Penpot/ImageGen은 이번 UI authoring에 사용하지 않았다.

## Camp Journal symbols · 2026-10-23

`tools/generate_journal_symbols.py`의 자체 Pillow 도형은 UI 전용 `journal_symbols.png` atlas1개(1408×768 RGBA,128×128 cell66개)를 생성한다. Class6·공용Skill6·54경량node조합이며 마지막54개는 공통 사물 도형+효과 표식이다. 기존 Journal Ink(49,63,48), 동일 선 굵기, 투명 배경, 무광 단색이다. 기존 class/skill 개별PNG는 world feedback·Character Sheet에서 계속 사용한다. `JournalSymbolAssets`가 Multiple/FullRect/Uncompressed/Bilinear/Clamp/mipmap off로 import한다. 외부3게임 화면은 연구용으로만 직접 확인했으며 외부asset을 포함하지 않았다. [현재 비교·원인·검수](../validation/journal-icon-finish/REVIEW.md).

## Undead King / Royal Tomb (2026-10-23)

`tools/generate_boss_art.py`의 Pillow 원본15PNG: king_head/crown/crown_broken/torso/cloak/arm/legs/sword/ash, royal_tomb/lid, skull_mark/grave_crack, boss_core_t1/undead_kings_crown. 머리/왕관/갑주/양팔/하체/검/비대칭 망토는 별도 sprite/transform 포즈다. 플레이어 Crown은 온전한 작은 왕관, 보스 Phase3은 기울어진 파손 왕관이다. Terraria/Valheim/Core Keeper의 원칙만 조사했으며 그 게임의 이미지/코드/음원을 사용하지 않았다. 신규 외부 BGM/SFX는 없다.


## 2026-11-01 탐색 아이콘

메뉴의 ui_play/ui_users/ui_settings/ui_profile/ui_award/ui_calendar/ui_next는 [Lucide](https://lucide.dev/license)의 공식 SVG7개다. 기존 Dash와 같은 ISC/Feather 고지를 Art/Lucide-LICENSE.txt로 유지한다. 원본·정확한 source commit·SHA256·변환 결과는 art-source/navigation-symbols/sources.json에 있다. resvg-js2.6.2로128×128 투명 PNG로 rasterize하고, 단색 stroke는 JournalStyle에서 잉크/종이색으로 tint한다. 엔진·npm package는 제작 환경에만 있고 Unity/player 의존성은 추가하지 않았다. Class는 기존 journal_symbols의 자체 emblem을 재사용한다.

## Main Menu Phase 2B — A Soft Forest · 2026-11-06

`art-source/ui-redesign/main-menu-phase2a2-world-harmony-2026-11-05/`의 편집 가능한 A — Soft Forest SVG와 기존 2× PNG 출력을 그대로 사용했다. 새 픽셀이나 텍스트 베이크는 만들지 않았다. Unity `Art/menu_a_*.png`는 정본 PNG의 이름만 명확히 한 복사본이며, Stage 2A.2 source manifest와 export script를 원본으로 둔다.

| Unity asset | 정본 PNG |
|---|---|
| `menu_a_primary_default.png` | `button-primary-default.png` |
| `menu_a_primary_pressed.png` | `button-primary-pressed.png` |
| `menu_a_primary_disabled.png` | `button-primary-disabled.png` |
| `menu_a_secondary_default.png` | `button-secondary-default.png` |
| `menu_a_secondary_selected.png` | `button-secondary-selected.png` |
| `menu_a_secondary_pressed.png` | `button-secondary-pressed.png` |
| `menu_a_secondary_disabled.png` | `button-secondary-disabled.png` |
| `menu_a_dialog_frame.png` | `dialog-frame.png` |

버튼 표면은 720×240px, 버튼 slice 경계는 좌우96px·상하56px다. 확인 프레임은720×520px, 각 변64px다. SVG/PNG와 manifest는 별도로 남아 있으며, Unity importer는 Sprite/Single, Full Rect mesh, PPU200, alpha, bilinear/clamp, mipmap off, Compressed HQ를 적용한다. Canvas 기준 PPU100에서 2× raster art의 slice가 맞도록 한다. 3× resolution Unity Game View에서 9-slice의 중앙/모서리, frame, KO/EN overflow를 검토했다. 실제 Android 기기 DP/safe area는 미검증이다.

문구와 아이콘은 이미지 안에 굽지 않았다. 기존 `lowfire_wordmark`와 Lucide 계열 navigation sprite, Class emblem, Unity Text/localization, Button callbacks 및 Unity 월드 배경을 유지했다. 이 패스는 외부 게임 asset이나 외부 글꼴/새 라이선스 의존성을 추가하지 않는다. 상세 증거는 [Phase 2B review](../validation/ui-redesign-phase2b-main-menu-2026-11-06/REVIEW.md)다.

## Inventory Phase 4C — Flat UI Assets · 2026-11-07

`tools/InventoryUiArtGenerator.cs`와 `tools/generate_inventory_phase4c_art.ps1`가 Inventory용 panel, rail, button, slot, selected-slot의 절제된 flat 2D 표면을 결정적으로 생성한다. 기존 Lowfire 월드 배경, Item/Equipment 아이콘, 글꼴과 Unity UI 텍스트는 재사용한다. 외부 게임 스크린샷·텍스처·폰트는 프로젝트에 포함하지 않았다.

`VisualArtImporter.cs`는 각 Sprite를 9-slice로 가져오며 얇은 가장자리로 모서리와 중앙을 유지한다. 해당 PNG와 편집 가능한 C# 생성 원본은 `client/Assets/Wildfolk/Art/` 및 `tools/`에 있다. 재생성 방법, 비교, 실제 Unity 캡처, 라이선스·실기기 한계는 [Inventory Phase 4C 기록](../validation/inventory-phase4c-commercial-ui-2026-11-07/README.md)을 따른다.

## Home Screen Art/UI Full Remake · 2026-11-29

Six separate image-generation outputs were prepared for the Home screen from the approved reference: a 1672×941 campsite background, three 9-slice/card surfaces, a 3×3 icon atlas, and a transparent Lowfire wordmark. The background is only scenery; no full-screen UI screenshot is embedded. Button wording, labels, dynamic values, and notifications remain real Unity UI content.

The generated source PNGs and their SHA-256 manifest are retained in `art-source/home-screen-remake-2026-11-29/`. Unity copies are imported as Sprites by `VisualArtImporter.cs`; the long and square frames use explicit slice borders. `HomeMenuAtlasIcon.cs` displays atlas cells as independent icon sprites. No existing gameplay, inventory, crafting, or attendance-detail art was replaced. Full source mapping, image sizes, pixel review, and differences from the approved reference are documented in [the Home remake review](../validation/home-screen-remake-2026-11-29/REVIEW.md).

## Home UI quality polish · 2026-11-29

Two independent transparent currency icons (`home_remake_currency_gem.png`, `home_remake_currency_gold.png`) were generated for the profile HUD and imported as bilinear, mipmap-free Sprites. `HomeCardMaskGenerator.cs` creates technical alpha masks from the existing play-card and tile frame silhouettes; it does not replace or redraw those frames. SUIT Regular, SemiBold, and Bold are copied from the upstream [SUIT repository](https://github.com/sun-typeface/SUIT); the bundled copy includes the upstream SIL Open Font License 1.1 text in `client/Assets/Wildfolk/Resources/Fonts/SUIT/LICENSE.txt`. The font is used by Unity Text components, not baked into images. Source selection, import settings, checksums, and captures are in [the Home UI quality review](../validation/home-ui-quality-2026-11-29/REVIEW.md).
