# 초록의 회랑 전투 그래픽과 사운드 출처

## 2026-12-30 · 창과 지팡이

`client/godot/assets/combat/`에 ORBRAWL 전용 SVG 8종을 추가하고 11종을 다시 그렸다. 원본은 각 SVG에 포함한다. 외부 에셋과 라이선스를 추가하지 않았다.

| 파일 | 용도 |
|---|---|
| `plumage.svg`, `tide.svg`, `retort.svg` | 백로 깃털, 돛새치 물결, 회마창의 후방 창날 |
| `bud.svg`, `sprig.svg`, `calyx.svg`, `rosette.svg` | 적에게 붙은 봉오리, 바닥의 싹, 씨탄을 키우는 꽃받침, 개화 범위 |
| `flightwing.svg` | 까치의 어깨를 축으로 움직이는 날개 |
| `fin.svg`, `seed.svg`, `petal.svg`, `courier.svg` | 날아가는 창촉, 씨탄, 꽃잎, 씨를 문 까치 본체를 교체 |
| `gear/heron.svg`, `gear/marlin.svg`, `gear/balsam.svg`, `gear/magpie.svg` | 전투 무기와 같은 모티프의 개별 아이콘으로 교체 |
| `gear/burr.svg`, `gear/pouch.svg`, `gear/silver.svg` | 까끄라기, 씨주머니, 은방울 아이콘 교체 |

기존 `pinflare`와 `slipstream`을 섬광과 궤적에 재사용한다. 창의 강화·후방 적중과 날아간 창촉은 기존 `pierce` 음색의 높이를 달리했다. 음원 추가는 없다.

## 2026-12-30 · 실 끊기와 깃화살

`client/godot/assets/combat/`에 ORBRAWL 전용 SVG를 직접 작성했다. 원본 포함, 외부 리소스와 추가 라이선스 의존성은 없다.

| 파일 | 쓰임 |
|---|---|
| `tack.svg`, `filament.svg` | 실밥을 건 지점의 매듭과 반대 날을 잇는 실 |
| `selvage.svg` | 단검 절단과 같은 절단 판정을 사용하는 백중놀이의 잔광 |
| `flight_pin.svg` | 다음 깃화살의 발사점 |
| `heartwood.svg`, `plumeshot.svg` | 기본 화살과 추가 깃화살 |
| `slipstream.svg`, `pinflare.svg` | 가속 잔상과 실 끝·깃 발사 섬광 |
| `gear/spool.svg`, `gear/knot.svg`, `gear/reverb.svg`, `gear/eye.svg`, `gear/wind.svg` | 실타래·붉은 매듭·메아리 고리·바늘눈·바람깃의 그림 교체. 보유 목록과 전투에서 같은 파일 사용 |

기존 `slice`와 `bow`의 재생 음높이로 실을 거는 타격과 절단, 일반 발사와 깃을 동반한 발사를 구분한다. 음원 추가는 없다.

## 2026-12-30 · 장비 반응

`client/godot/assets/combat/`의 `chorus.svg`는 메아리 고리의 파동 외곽, `overtone.svg`는 두 개 장착 시 안쪽 빛결, `moonwake.svg`는 검기, `lantern_flight.svg`는 주마등 잔상으로 사용한다. ORBRAWL 전용으로 직접 작성한 벡터 원본이다. 외부 게임 자산이나 추가 라이선스 의존성은 없다. 회복 수치 옆 은방울은 기존 `gear/silver.svg`를 사용한다.

## 2026-12-29 · 단홍의 도화선

`client/godot/assets/combat/kindle.svg`는 불씨의 고정 위치, `wildfire.svg`는 폭발 범위를 보여준다. 두 SVG는 ORBRAWL 전용으로 직접 그렸다. 이동 중인 불길은 기존 `burst/fuse.png`와 `wake.svg`를 조합한다. 출발점 폭발에는 기존 `burst` 효과음을 낮은 음높이로 재생한다. 외부 그래픽과 음원은 추가하지 않았다.

## 2026-12-28 · 출전 캐릭터

[캐릭터와 고유 능력](CHARACTERS.md)에 사용한 신규 원화는 승인된 ORBRAWL B안을 바탕으로 OpenAI 이미지 생성으로 제작하고 Godot에서 개별 투명 PNG로 분리했다. 경로 기준은 `client/godot/assets/combat`이다.

- `cast/`의 rowan, rico, mano, areun, danhong, boreum은 몸체와 초상화에 공용으로 쓰며 cloth는 움직이는 목도리 꼬리다.
- `burst/`의 whip, jelly, crag, wisp, fuse, mooncap은 순서대로 로완의 반격, 리코의 막, 마노의 파편, 아른의 잔상, 단홍의 불길, 보름의 갓이다.
- `foley/`의 같은 이름 WAV 여섯 개는 직접 합성한 효과음이다. 기존 무기 그림을 재사용했다. 외부 게임의 그림, 음원 및 음악 샘플은 포함하지 않았다.

## 후속 교체 · 망치와 연계 효과

[조건과 실제 검수](HAMMER_RESONANCE.md) · 2026-12-27 KST

`burst/`에 전용 효과 6개를 추가했다. OpenAI 이미지 생성 도구로 검정 바탕 1536×1024 원화를 생성하고 FFmpeg로 아래 정사각형을 나눠 각각 288×288 PNG로 내보냈다. 검은 영역은 가산 합성 시 밝기를 더하지 않는다. `link_banner.svg`는 직접 만든 조합명 프레임이다. 테두리 안의 두 아이콘과 한글은 실행 중에 바뀐다.

| PNG | 왼쪽, 위, 한 변(px) | 용도 |
|---|---|---|
| `rift_stone.png` | 18, 0, 492 | 망치 머리 적중과 여진이 벽에 도달하는 순간 |
| `brass_ring.png` | 526, 0, 480 | 되감기는 파동과 바늘 충전 |
| `comet.png` | 1024, 1, 500 | 유성시와 강화 바늘의 진행 방향 |
| `peony.png` | 12, 489, 500 | 씨앗의 연쇄 개화 |
| `scissors.png` | 518, 491, 496 | 교차하는 검기와 절단 |
| `starfall.png` | 1028, 490, 488 | 관통탄 발동과 조합 성공 |

`foley/`에 기존 Kenney CC0 효과음으로 만든 다섯 믹스를 추가했다. 원본 링크와 변환 방식은 아래 효과음 항목과 같다. 첫 두 효과는 망치와 반향, 다음 두 효과는 연계 강조와 잔타, 마지막은 개화 계열에 사용한다. 아래 파일은 원본 배속, 상대 진폭, 지연을 기록했다. 게임의 볼륨은 별도다.

| 파일 | ms | 원본 배합 |
|---|---:|---|
| `maul.wav` | 420 | `explosionCrunch_003` ×0.7 / 0.96<br>`chop` ×0.56 / 0.78 / +10ms<br>`impactMetal_heavy_000` ×0.8 / 0.47 / +21ms<br>`cloth_3` ×0.71 / 0.24 |
| `peal.wav` | 620 | `impactMetal_heavy_001` ×1.11 / 0.54<br>`impactMetal_light_003` ×1.52 / 0.31 / +38ms<br>`handle_coins` ×0.87 / 0.13 / +53ms<br>`explosionCrunch_001` ×0.85 / 0.5<br>`cloth_3` ×0.62 / 0.22 |
| `surge.wav` | 510 | `cloth_3` ×1.13 / 0.52 / 역재생<br>`explosionCrunch_004` ×1.26 / 0.78 / +41ms<br>`draw_knife_2` ×1.07 / 0.6 / +34ms<br>`impactMetal_light_003` ×1.11 / 0.35 / +59ms<br>`belt_handle_1` ×1.07 / 0.18 / +131ms |
| `scatter.wav` | 150 | `cloth_3` ×1.35 / 0.42<br>`drop_leather` ×1.23 / 0.55<br>`metal_click` ×1.25 / 0.16 / +6ms |
| `shower.wav` | 530 | `knife_slice_2` ×1.12 / 0.87<br>`handle_coins` ×1.14 / 0.57 / +32ms<br>`cloth_3` ×0.77 / 0.51 / +11ms<br>`impactMetal_light_003` ×1.45 / 0.24 / +120ms |

<details>
<summary>전투 효과 원화 프롬프트</summary>

```text
An original premium 2D action game VFX sprite atlas, landscape 3:2. Black background #000000. EXACT 3 COLUMNS, TWO ROWS OF SQUARE CELLS with NO dividing lines. SIX SEPARATE and identically scaled brush-painted magical energy sprites for compositing via additive blending, top down orthographic, vivid warm or cold color, crisp hand-drawn angular tips. Each precisely centered in its own third of the width and half of the height. Each effect contained INSIDE 76 percent of its own square with even solid black margins between sprites and at all outer edges. These are sparse short lived 2D effects, not an illustration of objects. Black negative space throughout, no scenery, no shadows, no text, no logo, no UI, no characters, no actual objects.
1 top left: golden amber THUNDEROUS GROUND FISSURE, several thick stylized molten orange cracks spiraling out in a star around a tiny white point on a flat black ground, jagged splintered rocks fly out. No painted ground.
2 top middle: perfectly ROUND shimmering golden-white brush shockwave concentric sonic ripple ring with flying gold flecks, black EMPTY center. Very thin glowing ring at outer circumference.
3 top right: luminous electric cyan and pale gold horizontal Piercing STAR lance of energy driving sharply to the RIGHT. Delicate tapered twin spiral brushstrokes and sparks around this single angular strike. Very long and thin, aligned to horizontal center.
4 bottom left: spectacular hot magenta and apricot magical peony, brush strokes of swirling pink petal-shaped embers, in a radial explosion. Black hole at center.
5 bottom middle: two ice blue and silver scythe-shaped slashes crossing in a dramatic, sharp X, blue wind. Tiny silver shards.
6 bottom right: deep violet and warm gold, six narrow crystal blades exploding outward in a beautiful spiral around a luminous small hollow star. Black center.
Bold intentional shapes like high-end hand-animated Japanese action RPG effects. Emphasize the spark and cutting edge, strong bright white-gold core along thin brush shapes, limited glow, extremely BLACK background and clean separation. No filled areas of white. No borders.
```

</details>

2026-12-27 KST · [전투 변경과 검수](COMBAT_POLISH.md) · [기존 출처 대장](../client/godot/assets/ui/ASSET_PROVENANCE.md)

경로는 [client/godot/assets/combat](../client/godot/assets/combat) 기준이다. 이 문서는 이번 교체분을 다룬다. 이전에 기록한 절차적 전투음과 전투 공 SVG는 옛 버전의 제작 기록이다.

## 그래픽 87 PNG와 벡터 4종

OpenAI 이미지 생성 도구로 만든 ORBRAWL 전용 원화 여섯 장에서 전투용 PNG를 분리했다. 다른 게임의 스프라이트를 추출하거나 원본 스크린샷을 텍스처로 넣지 않았다. FFmpeg로 개별 영역을 자르고 크기를 맞췄다. 작은 크기의 축소 렌더링에는 밉맵을 사용한다. 원본 프롬프트와 실제 내보낸 파일 목록은 구분했다. 생성물에 대한 독점권이나 출시 전 법률 검토를 의미하지 않는다.

- `courtyard.png` 896×896은 경기장 안쪽만 채운다. 기존 `court.svg`는 바닥 채움을 제거한 테두리다.
- `focus.svg`와 `skill_rim.svg`는 직접 작성한 기록 선택 표시와 등급 테두리다. 기존 `choice.svg`는 스킬 제목과 설명 영역에 맞춰 수정했다.
- 아래의 무기 그림은 화면 표시용이다. 기존 장비 목록용 작은 그림은 `gear/`에 남아 있다. 무기 판정에 PNG의 불투명 영역을 사용하지 않는다.

### 공의 외형과 HUD 초상 · portraits/

| PNG | 픽셀 | 용도 |
|---|---|---|
| `knight.png` | 224×224 | 기사 |
| `duelist.png` | 224×224 | 검사 |
| `ranger.png` | 224×224 | 궁수 |
| `lancer.png` | 224×224 | 창병 |
| `sentinel.png` | 224×224 | 문지기 |
| `warden.png` | 224×224 | 수호자 |

### 물리 무기로 보이는 장착 이미지 · weapons/

| PNG | 픽셀 | 용도 |
|---|---|---|
| `dawn.png` | 256×82 | 새벽의 검 |
| `mirror.png` | 256×79 | 물그림자 |
| `shears.png` | 256×78 | 쪽가위 |
| `tailor.png` | 256×69 | 재단사 |
| `heron.png` | 256×69 | 백로 |
| `marlin.png` | 256×73 | 돛새치 |
| `fault.png` | 256×141 | 여진 |
| `vesper.png` | 256×126 | 저녁종 |
| `balsam.png` | 256×92 | 봉선화 |
| `magpie.png` | 256×87 | 까치밥 |
| `hall.png` | 256×228 | 회랑의 활 |
| `goose.png` | 256×259 | 기러기 |

### 스킬 카드와 획득 기록 · abilities/

| PNG | 픽셀 | 용도 |
|---|---|---|
| `twin.png` | 136×136 | 쌍검 |
| `echo.png` | 136×136 | 연환검 |
| `rear.png` | 136×136 | 회마창 |
| `cross.png` | 136×136 | 엇찌르기 |
| `wedge.png` | 136×136 | 쐐기 |
| `double.png` | 136×136 | 겹울림 |
| `branch.png` | 136×136 | 갈래깃 |
| `eyelet.png` | 136×136 | 바늘귀 |
| `stitch.png` | 136×136 | 박음질 |
| `seam.png` | 136×136 | 되박음질 |
| `calyx.png` | 136×136 | 꽃받침 |
| `bloom.png` | 136×136 | 겹꽃 |
| `atk_increase.png` | 136×136 | 날 벼리기 |
| `fairys_breath.png` | 136×136 | 빠른 손 |
| `fountain_of_life.png` | 136×136 | 재정비 |
| `demon_recovery.png` | 136×136 | 흡혈 |
| `turret.png` | 136×136 | 매복 쇠뇌 |
| `salvo.png` | 136×136 | 일제 사격 |
| `latch.png` | 136×136 | 빗장 |
| `fort.png` | 136×136 | 궁노대 |
| `print.png` | 136×136 | 탁본 |
| `plate.png` | 136×136 | 덧판 |
| `fold.png` | 136×136 | 접어치기 |
| `four.png` | 136×136 | 사방인 |
| `hoop.png` | 136×136 | 굴렁쇠 |
| `teeth.png` | 136×136 | 톱니 |
| `split.png` | 136×136 | 두 갈래 |
| `spokes.png` | 136×136 | 바퀴살 |
| `shuttle.png` | 136×136 | 제기 |
| `silk.png` | 136×136 | 비단술 |
| `kick.png` | 136×136 | 발등치기 |
| `festival.png` | 136×136 | 백중놀이 |
| `seed.png` | 136×136 | 씨뿌리기 |
| `burr_pass.png` | 136×136 | 도꼬마리 |
| `pod.png` | 136×136 | 꼬투리 |
| `garden.png` | 136×136 | 꽃보라 |
| `glaze.png` | 136×136 | 유약 |
| `gather.png` | 136×136 | 조각 줍기 |
| `mend.png` | 136×136 | 금이음 |
| `kiln.png` | 136×136 | 칠보 |
| `inkflower.png` | 136×136 | 먹꽃 |
| `drum.png` | 136×136 | 북채 |
| `meet.png` | 136×136 | 마중 |
| `glass.png` | 136×136 | 유리비 |

### 조우 제목 그림과 선택지 · events/

| PNG | 픽셀 | 용도 |
|---|---|---|
| `armory.png` | 176×174 | 노을무기고 |
| `forge.png` | 176×174 | 뒤집힌모루 |
| `pot.png` | 176×174 | 달항아리배달 |
| `tower.png` | 176×174 | 바람종루 |
| `pharmacy.png` | 176×174 | 물총새약방 |
| `repair.png` | 176×174 | 금실수선방 |
| `letter.png` | 176×174 | 제비꽃우편소 |
| `doors.png` | 176×174 | 쌍둥이문 |
| `lights.png` | 176×174 | 등불 |
| `kite.png` | 176×174 | 연 |
| `top.png` | 176×174 | 팽이 |
| `bottle.png` | 176×174 | 약병 |

### 가산 합성하는 타격 효과 · burst/

| PNG | 픽셀 | 용도 |
|---|---|---|
| `cut.png` | 192×192 | 베기 |
| `seam.png` | 192×192 | 실끊기 |
| `crush.png` | 192×192 | 망치 |
| `parry.png` | 192×192 | 쳐내기 |
| `lance.png` | 192×192 | 찌르기 |
| `bolt.png` | 192×192 | 쇠뇌 |
| `bloom.png` | 192×192 | 꽃잎 |
| `guard.png` | 192×192 | 방어 |
| `break.png` | 192×192 | 격파 |
| `hurt.png` | 192×192 | 피격 |
| `link.png` | 192×192 | 연타 |
| `portal.png` | 192×192 | 문 |

## 효과음 20개

Kenney의 [RPG Audio](https://kenney.nl/assets/rpg-audio), [Impact Sounds](https://kenney.nl/assets/impact-sounds), [Sci-Fi Sounds](https://kenney.nl/assets/sci-fi-sounds)에서 배포한 효과음으로 구성했다. 적용 라이선스는 [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/)이다. 실제 OGG 입수 경로는 [RPG Audio 미러](https://github.com/Boyquotes/kenney-rpg-audio-for-godot/tree/22eb79bb843bbcadcaa6ed119353a33265ffad11/addons/kenney%20rpg%20audio) 및 [Voidclad 미러의 Kenney 파일](https://github.com/euuuuuuan/voidclad-public/tree/main/assets/sfx/kenney)과 [크레딧](https://github.com/euuuuuuan/voidclad-public/blob/main/CREDITS.md)이다. RPG 원본명은 아래 표의 이름에 `.ogg`를 붙인다. 생성 사운드 파일은 가져오지 않았다. 음악은 포함하지 않는다.

`foley/`에 모노 32 kHz, 16비트 PCM으로 저장했다. FFmpeg로 속도와 음높이를 함께 바꾸고 70 Hz 하이패스와 11.5 kHz 로우패스를 적용했다. 앞 무음을 다듬고 레이어별 최대값을 맞춰 합산한 뒤, 끝 39%를 감쇠하고 소프트 리미터를 적용했다. 표는 순서대로 원본명, 재생 배속, 상대 진폭, 지연(기본 0)을 적었다. 게임 내 개별 볼륨과 동시 재생 제한은 [duel_audio.gd](../client/godot/scripts/combat/duel_audio.gd)에서 관리한다.

| 파일 | 길이(ms) | 원본 배합 |
|---|---:|---|
| `strike.wav` | 230 | `chop` ×0.84 / 0.87<br>`cloth_3` ×1.12 / 0.85 / +8ms |
| `hurt.wav` | 300 | `drop_leather` ×0.81 / 0.96<br>`chop` ×0.6 / 0.73 / +5ms<br>`impactMetal_heavy_000` ×0.67 / 0.23 / +12ms |
| `blade.wav` | 290 | `knife_slice` ×1.16 / 0.82<br>`chop` ×0.85 / 0.9 / +11ms<br>`impactMetal_light_002` ×1.18 / 0.19 / +20ms |
| `guard.wav` | 210 | `metal_click` ×0.93 / 0.6<br>`impactMetal_light_003` ×1.3 / 0.46<br>`cloth_3` ×1.4 / 0.45 |
| `swish.wav` | 210 | `draw_knife_2` ×1.23 / 0.75<br>`cloth_3` ×1.8 / 0.48 |
| `rail.wav` | 110 | `metal_latch` ×1.5 / 0.66<br>`drop_leather` ×1.8 / 0.65<br>`impactMetal_light_003` ×0.82 / 0.15 |
| `bow.wav` | 260 | `metal_latch` ×0.96 / 0.9<br>`cloth_3` ×1.84 / 0.54 / +9ms<br>`metal_click` ×1.6 / 0.38 |
| `anvil.wav` | 430 | `chop` ×0.6 / 0.9<br>`explosionCrunch_002` ×1.6 / 0.37<br>`impactMetal_heavy_000` ×0.68 / 0.27 / +20ms<br>`cloth_3` ×0.77 / 0.54 |
| `slice.wav` | 170 | `knife_slice_2` ×1.43 / 0.8<br>`drop_leather` ×1.44 / 0.78 |
| `chime.wav` | 420 | `impactMetal_heavy_002` ×1 / 0.43<br>`impactMetal_light_003` ×1.35 / 0.28 / +68ms<br>`draw_knife_2` ×1.05 / 0.29 |
| `parry.wav` | 400 | `knife_slice` ×1.31 / 0.71<br>`impactMetal_heavy_001` ×1.55 / 0.55<br>`metal_click` ×1.16 / 0.5 / +10ms |
| `burst.wav` | 390 | `chop` ×0.74 / 0.6<br>`explosionCrunch_001` ×2.3 / 0.48<br>`handle_coins` ×1.18 / 0.44 / +24ms<br>`cloth_3` ×0.85 / 0.75 |
| `bolt.wav` | 150 | `metal_latch` ×1.45 / 0.96<br>`draw_knife_2` ×1.67 / 0.52 |
| `gate.wav` | 540 | `cloth_3` ×0.58 / 0.98 / 역재생<br>`handle_coins` ×0.81 / 0.28 / +80ms<br>`drop_leather` ×0.8 / 0.3 / +200ms |
| `bloom.wav` | 370 | `handle_coins` ×1.7 / 0.5<br>`cloth_3` ×1.12 / 0.72<br>`impactMetal_light_003` ×1.65 / 0.48 / +15ms |
| `learn.wav` | 540 | `book_flip_2` ×1.32 / 0.75<br>`handle_coins` ×1.27 / 0.52 / +42ms<br>`impactMetal_heavy_001` ×1.12 / 0.23 / +65ms |
| `open.wav` | 530 | `book_open` ×1.12 / 0.76<br>`handle_coins` ×1.42 / 0.56 / +20ms<br>`impactMetal_heavy_000` ×1.34 / 0.3 / +42ms |
| `snap.wav` | 200 | `belt_handle_1` ×1.31 / 0.66<br>`metal_click` ×1.45 / 0.52 |
| `pierce.wav` | 190 | `draw_knife_1` ×1.29 / 0.78<br>`chop` ×1.15 / 0.95 / +8ms |
| `chain.wav` | 410 | `metal_click` ×1.32 / 0.74<br>`handle_coins` ×1.52 / 0.37 / +12ms<br>`impactMetal_heavy_002` ×1.25 / 0.4 |

## 원화 요청 원문

<details>
<summary>전투 공</summary>

```text
Create a PRODUCTION sprite atlas for ORBRAWL, an original fantasy action billiards game. 3 columns x 2 rows. Exactly six separate fully painted perfectly circular spherical character heads with no bodies, filling 80% of their individual square cells and enough clear gap to slice. Landscape 3:2 genuine transparent PNG. Each is a ball wearing a different miniature knight helmet or creature mask, expressed through the surface of the sphere itself. A chunky die-cut dark outer ink outline around each orb. No spikes or cloth extending outside the round contour except tiny ear tips. All facing the viewer, eyes just below center. These are stylish graphic hand-inked 2D game sprites, bold high contrast screen-print shadow shapes, limited clean color blocks, curved metal reflections and elegant tapered brush marks. Designed to be readable at 44 px. Sharp and charismatic, NOT cute chibis or generative noise. NO hands, bodies, weapons, limbs, interface frames, scenery, sparks, cast shadows, labels or any letters. No light beyond silhouettes.
Top row left to right: 1. hero — lustrous ivory white and glacial aqua rounded knight helm, small gold four-point North Star inset in forehead, big dark navy visor with two vivid determined light cyan eyes, crimson bandana wrapped tight across bottom quarter of the ball, no trailing fabric. 2. vermilion oni mask with a black jagged brow, hot gold eyes, two little ivory tusks on cheeks. 3. dark moss green owl archer hood with two luminous acid lime eyes, angular jade feather brows sweeping to center, tiny gold beak.
Bottom row left to right: 4. ochre bronze desert lancer with a single narrow tangerine visor across entire orb and heavy face bars like a jousting helm. 5. elite plum demon war mask with two swept gilded brow horns following the curve of the dark violet sphere and 2 angry pink glowing eyes. 6. final boss — sinister black and deep burgundy eclipsed sun deity orb with broad golden crown surrounding a single bright cyclops eye with fiery fuchsia pupil and gold ray cheek plates. All six exactly same size. Beautiful polished collectible arcade sprites with clean negative space.
```

</details>

<details>
<summary>능력</summary>

```text
A finished atlas texture for an original hand painted mobile fantasy action game. Portrait 3:4 aspect. STRICT grid SIX equal columns by EIGHT equal rows of skill artwork, exactly 48 unique squares. All tiles edge to edge, perfectly regular, no gutters, no frames, no words, no numbers, no badges. Full bleed dark navy/teal/purple painted backgrounds in every square with a high contrast single large bright central pictogram filling 75% of the tile. Dynamic collectible ability cards painted as chunky cel-shaded graphic art, heavy black tapered ink strokes and crisp white specular lighting, strong value silhouettes and colorful motion sweeps, powerful not cute. Readable as tiny 42px icons. NO letters or UI. Each icon is its own illustration with no overlap. Follow this exact order from left to right, six cells per row.
Row 1: crossed ice blue swords, spinning spiral of swords, silver thrusting spear, two crossed golden spears, iron hammer hitting a rock, ringing bronze bell.
Row 2: glowing green longbow, two fast green arrows piercing one target, red thread through a needle, two crossed sewing daggers connected with red thread, flowering green bud, pink double lotus blossom.
Row 3: orange fiery blade edge, winged boot speeding forward, red heart with green aura, red vampire fangs with blood drop, gold mechanical crossbow, three arrows raining down.
Row 4: explosive fragmenting golden arrow, armored mounted ballista, cyan brushstroke of ink on paper, two stacked jade seals, curved turquoise sharp boomerang, four radiant mint runestones.
Row 5: gold hoop rolling through sparks, golden circular sawblade, two diverging throwing spikes, spinning flaming gold wheel, bright Korean feather shuttlecock, scarlet silk tassel.
Row 6: kicking boot with a white feather, colorful feather explosion, green sprout from a golden seed, spiny green burr, pea pod releasing seeds, storm of pink petals.
Row 7: round glassy blue shield bubble, gathering shards of glass, blue shield with repaired golden cracks, burst of ice shards, black ink splashed lotus, drumstick striking a drum.
Row 8: gold arrow and pink feather meeting, rain of violet glass daggers, gold starburst, green healing potion, open ancient orange scroll, blue treasure chest.
Ensure EXACTLY 6 columns and 8 rows, no margins or text. Each square has its own color and is fully painted and visually distinct.
```

</details>

<details>
<summary>무기</summary>

```text
Transparent PNG sprite atlas for a professional Korean fantasy action game. EXACTLY TWO COLUMNS AND SIX ROWS, 12 DIFFERENT horizontal equipment sprites. Portrait 4:5 atlas. Each of 12 invisible rectangular cells is wide and short. Essential: perfectly flat ORTHOGONAL side view. EACH weapon is lying flat and STRAIGHT HORIZONTAL like this ->, hilt LEFT and tip pointing RIGHT, no tilting. Maintain wide empty vertical spacing between rows so nothing touches. No shadows or glow outside items, no interface elements. Hand-painted sprite art in sharply defined graphic cel-shaded cartoon style with bold near-black outlines, bright colored edge lights, limited shadow planes and polished scalloped metal. The same vocabulary of gold inlay, embossed stars and gems for all. Crisp bold forms, exaggerated proportions, recognizable at 60 px. Only the following list, all facing right.
ROW 1 – two single swords, each straight with point right, a very short hilt. left cell: icy silver knight sword with a star-shaped golden guard and a sky blue fuller. right cell: elegant purple crystalline glass longsword with gold crescent guard.
ROW 2 – two single short straight daggers (one per cell). left: broad faceted jade throwing dagger with a ruby set in a brass handle. right: single scarlet stiletto with silver needle tip and wrapped black leather hilt.
ROW 3 – two long spears extending horizontally. left: white heron lance with long red shaft, white featherhead ending in a wide steel arrowhead on right. right: blue marlin harpoon with navy shaft, two golden fins and piercing icy cyan tip.
ROW 4 – two stout war hammers with short handles at left, big heavy heads at RIGHT. left: golden rune stone sledgehammer with glowing orange fissure in rock. right: amethyst ceremonial hammer with a rounded heavy filigree bronze bell as hammerhead.
ROW 5 – two magical wands. left: green thorny wand with a pink lotus at right tip, right: black purple wand with a stylized white magpie bird curling around a purple stone at far right.
ROW 6 – two compact archer's bows drawn as if firing RIGHT. Vertical slim bowstring on LEFT, short recurved arc shaped like ) on right, with a single nocked horizontal arrow across the center pointing RIGHT. left: forest jade and gold bow, right: silver winged bow with red arrow.
Consistent design, all weapons inside their own cell with clean empty gaps, no inventory plates, no writing or text, no labels.
```

</details>

<details>
<summary>경기장 바닥</summary>

```text
A single flat 2D terrain tile for the playable floor of a fantasy action RPG arena, perfectly SQUARE full bleed. Orthographic view from straight above looking straight down. NO isometric or perspective. An atmospheric painterly cel shaded game environment reminiscent of an abandoned cloister on a misty night. Cool dark muted blue teal-grey flagstones with handcrafted irregular joints and shallow chisel marks, smooth bevels, moss growing between stones ONLY near corners, indigo-violet shadows, sage green leaf litter and a FEW very small windblown peach petals along the periphery. Lighting dim diffuse dappled moonlight through canopy, silhouettes of leaf shadows cast in from the corners. In the center a broad barely visible inlaid circular mosaic of a compass rose in the shape of an elegant eight-point star, worn down and overlaid with the same cracks as the flagstones, cool quiet slate blue. The central 80% must be subtle low detail low contrast mid-dark values for legibility of bright game pieces. Only the four corners near the edges have detailed ivy, fallen leaves, ferns, chips of stone and small tiny cyan flowers. Sophisticated restrained hand-painted graphic shapes, only a few large slabs, polished illustrated top-down video game environment. Absolutely no objects, no raised obstacles, no stairs, no walls, no frame or rails, no grass in the middle, no particles or bright glow or weapons or people. NO INTERFACE, NO CHARACTERS OR LETTERS. Top down overhead square floor texture only.
```

</details>

<details>
<summary>조우</summary>

```text
A polished collectible in-game sprite atlas for an original Korean fantasy arcade RPG. Exactly 12 isolated illustrated cutouts, FOUR equal columns x THREE equal rows in a strict grid, 4:3 landscape, genuine transparent background. NO writing, typography, letters, numbers, labels or frames. Each item is centered ONE per square, equal scale and filling 74 percent of its own cell. Spacious transparent margins and clean gaps. Beautiful punchy hand-inked two-dimensional miniature fantasy props with strong silhouettes, cel-painted rich colors, warm gold trim, ink black shadow shapes, angled three-quarter view, confident bold dark outlines, few large details so these read at small scale. No cast shadows, no ground. Bright rim highlights. All cutouts completely visible and separated.
Row 1 left to right: a rack of two silver swords resting in a red wooden armory stand at sunset, a blacksmith's iron anvil with a hammer and glowing orange rune, round white ceramic moon jar with dark blue crescent and golden lid tied with scarlet tassels, weathered brass temple bell hanging inside a miniature wooden belfry.
Row 2 left to right: a round emerald healing potion with a white feather decoration, spool of golden thread with sewing needle and violet silk, sealed ivory envelope adorned with violet flowers and burgundy wax, two adjacent magical stone doorways in a single icon with warm gold light and teal light.
Row 3 left to right: an old brass lantern with orange fire, a red and cream diamond kite with long striped tails, a blue Korean wooden spinning top wrapped in a red ribbon with little painted horns, a small cyan glass bottle with a cork and crimson string.
Tight three by four arrangement, rich graphic shapes, all equally detailed, separate cutouts, no images touching.
```

</details>

<details>
<summary>타격</summary>

```text
A production 2D visual effects sprite sheet on a pure pitch black (#000000) background, landscape aspect ratio 4:3. EXACTLY 12 separated small luminous hand-painted spell strokes in a perfectly regular grid of FOUR columns and THREE rows with NO dividing lines. For additive blending in an action game. Consistent sharp brush strokes, clean high-impact anime action art with high-contrast white-hot core, stylized chunky shards and short trailing flecks. NOT a scene. No characters, weapons, text, UI, numbers or other objects. No texture in background. Every effect is centered in its own square cell, occupies at most 78 percent of the cell, fading to black on all four edges with a generous black margin around EVERY item. Distinct brush art, brilliant intentional shape design, never generic star icons. Left to right in each row:
Top row 1. an icy aqua diagonal tapered blade slash with a small hit glint exactly at center. 2. two slim pink red crossing slash strokes with paper-thin ends. 3. a hot gold explosive energy crack on the ground with flying pieces of rock. 4. cool white silver metal-on-metal parry with big fan of bright orange sparks.
Middle row 1. a narrow horizontal white and mint lance impact with small shards, 2. a small golden arrow hit flash with three gold splinters, 3. an elegant pink burst of five flying flower petals with bright white core, 4. a diffuse circular explosion of aqua glass shards spreading outward with hollow dark center.
Bottom row 1. Powerful fiery sunset orange explosive defeat effect with dark rock debris. 2. a concentrated crimson red shard starburst. 3. golden circular energy burst with broad brushstrokes of light, hollow black center and swirling gold sparks. 4. a turquoise inward spiral vortex with magic stardust and windswept flakes. Keep clean black background, every design fully isolated within equal square margins.
```

</details>
