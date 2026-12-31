# ORBRAWL Godot 클라이언트 V0

홈·장비의 [캐릭터](../../docs/CHARACTERS.md)에서 영입 전에도 여섯 캐릭터의 0~5성을 보상 없이 체험할 수 있습니다. 테스트용 별도 프로필 설정과 실행 명령은 링크를 참고하세요.

Godot 4.7.2 안정판의 [초록의 회랑 플레이 검토본](../../docs/CORRIDOR_V3.md)입니다. 전체 제작 완료나 Android 실기기 검수를 의미하지 않습니다.

## 실행

Godot 4.7.2에서 이 디렉터리의 `project.godot`을 열고 실행합니다. 기본 씬은 `scenes/Main.tscn`입니다. 화면은 세로형 720×1280 기준이며, 게임 중 공의 이동은 자동입니다. 플레이어는 전투를 시작하고, EXP 레벨업 카드와 일시정지/결과 UI를 선택합니다.

## 검수 스크립트

터미널에서 프로젝트 디렉터리로 이동해 Godot CLI를 실행합니다. 렌더링 캡처가 필요한 스크립트는 `--headless`로 실행하지 않습니다.

```powershell
$project = (Resolve-Path .).Path
$env:APPDATA = Join-Path $env:TEMP ('orbrawl-run-' + [guid]::NewGuid())
New-Item -ItemType Directory -Path $env:APPDATA | Out-Null
godot --path $project --fixed-fps 60 --resolution 450x800 --script res://tests/playthrough_qa.gd
```

`playthrough_qa.gd`는 전체 전투를 자동으로 실행하고 스킬 선택을 진행합니다. 스크린샷과 로그를 `%TEMP%\orbrawl_qa`에 저장합니다. `defeat_policy_qa.gd`는 첫 보상까지 클리어한 뒤 네 번째 방에서 검수용 패배를 발생시켜, 보상 보존과 패배 결과를 확인합니다. 이 패배는 자연 플레이 밸런스 확인이 아닙니다.

`capture_ui_states.gd`는 320×700 화면에서 단계 보상/상품/스킬/승리 결과 UI를 캡처하고, 보상 수령·중복 방지·예시 상품 구매를 호출합니다. 같은 임시 `APPDATA`를 `profile_readback_qa.gd`에 지정하면 프로세스 재시작 뒤 저장값을 확인할 수 있습니다.

프로필은 Godot의 `user://orbrawl_profile.cfg`에 저장됩니다. 검수에서 사용한 수치는 시험용이며 최종 게임 밸런스나 경제 결정이 아닙니다.

## 시연 범위

제1장 24방에서 EXP 3택1과 별도의 조우, 자동 이동, 승패와 구간 보상을 검수합니다. 장비 탭에서 대여 무기를 선택하고 장착한 후 홈에서 전투를 시작합니다. 장착은 실행 중 유지됩니다. 실제 수집·강화·합성, Defense/Survival 모드, 실제 결제, 서버, Android APK/실기기 검수도 포함되지 않습니다.

한국어 글꼴 Gowun Dodum을 `assets/fonts/`에 포함했습니다. 라이선스 고지는 `assets/fonts/OFL.txt`를 확인하세요.

## 로비 홈 디자인

홈 화면은 `scripts/ui/home_screen.gd`에서 화면 요소와 기존 `ProfileStore` 데이터 연결을 분리해 구성합니다. Capybara Go!의 레이아웃을 기준으로 삼은 검토용 화면이며, 원작 이미지를 사용하지 않고 ORBRAWL용 그래픽을 새로 제작했습니다. 배경, CTA, 챕터 배너, 좌우 버튼 표면, 하단 탭 표면, 재화·콘텐츠·보상 아이콘을 개별 이미지로 유지하고, 크기 변경이 필요한 프레임만 NinePatch SVG로 사용합니다. 현재 에셋·데이터 매핑은 `assets/home/capybara_review/ASSET_PROVENANCE.md`에 기록했습니다. 글꼴은 OFL 전문을 포함한 Noto Sans KR 가변 글꼴이며 다른 화면의 기존 글꼴은 유지합니다. 원본 디자인과 비교한 뒤 사용자가 수정 방향을 정하기 전까지 이 화면은 1차 재현본입니다.

Windows 데스크톱 실행은 현재 모니터의 사용 가능 영역 안에 9:16 창을 맞추고 가운데 배치합니다. 창 크기 조절을 허용하며 캔버스 비율은 유지합니다. Android/iOS 실행에는 데스크톱 창 크기 조절을 적용하지 않습니다.

홈 검수에는 `home_flow_qa.gd`의 오퍼·보상·탭·전투 시작 흐름과 `home_responsive_qa.gd`의 320×700, 393×873, 450×800 레이아웃 캡처를 사용합니다. 실제 Android 기기, 노치/세이프 에어리어와 터치 체감은 이 검수에 포함되지 않습니다.

## 로비 탭 UI 검수

`scripts/ui/lobby_kit.gd`에서 로비 공통 UI와 이미지 수명을 관리합니다. `scripts/ui/menu_screen.gd`는 상점·장비·모험·성장 메뉴의 공통 스크롤 동작을 담당합니다. 개별 메뉴 구현은 `lobby_shop.gd`, `lobby_gear.gd`, `lobby_adventure.gd`, `lobby_growth.gd`에 있습니다. `tests/ui_review_fixture.gd`의 상품·장비·던전·성장 샘플은 `menu_screens_qa.gd`만 전달해 사용합니다. 일반 게임 실행은 이 파일을 불러오지 않으며 샘플 값도 `ProfileStore`에 쓰지 않습니다. 정상 실행에서 저장 데이터에 없는 상품 목록·던전 및 성장 비용은 허위로 만들지 않고 빈 상태 또는 비활성 정보 화면으로 둡니다.

```powershell
$project = (Resolve-Path .).Path
$env:APPDATA = Join-Path $env:TEMP 'orbrawl_qa-menu-profile'
godot --path $project --script res://tests/menu_screens_qa.gd
```

Godot 4.7.2 CLI로 320×700에서 43장, 393×873에서 45장, 450×800에서 41장, 짧은 가용 영역을 재현한 450×735에서 9장으로 총 138장을 `%TEMP%\orbrawl_qa\menu-redesign`에 기록합니다. `ui-live-*`는 일반 실행 경로의 화면이며, 검수용 상품과 장비를 넣은 화면은 별도로 확인합니다. 일반·S 선택 상자 및 획득처에서 장비·모험으로 이동하는 경로, 여섯 장비 슬롯, 5열 인벤토리, 세로로 나열된 모험 배너, 성장 카드 세 개, 팝업과 스크롤 위치를 검사합니다. 탭 재선택, 연속 입력, Escape와 뒤로가기 알림, 보상 우선 표시와 프로필 불변 여부도 검사합니다. 긴 수치 표시, 320px 너비의 활성 버튼 크기, 투명한 수령 버튼의 조기 입력 차단, 결제 없는 검수 신호, 스크롤 도중 크기 변경과 탭 전환, 전투 진입 시 로비 배경 참조 해제를 검사합니다. 실기기 제스처 검사는 별도입니다.

메뉴 검수는 화면을 구성한 직후의 TextureRect, NinePatchRect에 실제 이미지가 연결됐는지도 확인합니다. 첫 진입과 반복 전환은 별도 프로세스에서 측정합니다. 다음 명령은 프로젝트 폴더의 PowerShell에서 실행합니다.

```powershell
$env:APPDATA = Join-Path $env:TEMP ('orbrawl-profile-' + [guid]::NewGuid())
New-Item -ItemType Directory -Path $env:APPDATA | Out-Null
godot --path . --rendering-method gl_compatibility --disable-vsync --max-fps 60 --resolution 393x873 --script res://tests/lobby_profile_qa.gd
```

첫 홈과 각 탭의 화면 구성 및 첫 렌더링 시간을 기록하고, 다섯 탭을 120바퀴 순환합니다. 끝에 홈의 노드, 고아 노드, 이미지 수와 텍스처 사용량이 첫 바퀴 직후와 같은지 검사합니다. 전투에 진입해 장비 배경 참조가 해제되는지도 봅니다. 탭별로 60 Hz 두 프레임보다 오래 걸린 횟수와 최대 지연이 발생한 바퀴도 출력합니다. 소요 시간은 합격 조건에 쓰지 않습니다. 명령 끝에 `-- --first-only`를 붙이면 최초 순회와 한 바퀴의 반복만 실행합니다.

[로비 입력과 전환 검수](../../docs/UI_REDESIGN_RESEARCH.md#2026-12-17-로비-입력과-전환-검수)와 [첫 진입과 반복 전환](../../docs/UI_REDESIGN_RESEARCH.md#2026-12-18-첫-진입과-반복-전환)에 관찰과 한계를 기록했습니다.

메뉴 에셋 및 출처는 `assets/ui/ASSET_PROVENANCE.md`, 외부 화면 관찰과 날짜/한계는 `../../docs/BENCHMARKS.md`에 둡니다. 이 메뉴 작업에서도 Godot MCP 도구는 제공되지 않아 Godot CLI로 실행·캡처했습니다.

## 회랑 검수

각 스크립트는 새 APPDATA에서 시작합니다. 기존 계정 폴더에서 실행하지 않습니다. 아래는 프로젝트 폴더 기준의 한 가지 재현 예입니다. 별도의 메뉴 샘플을 불러오지 않습니다.

```powershell
$env:APPDATA = Join-Path $env:TEMP ('orbrawl-corridor-' + [guid]::NewGuid())
New-Item -ItemType Directory -Path $env:APPDATA | Out-Null
$env:TEMP = $env:APPDATA
$env:TMP = $env:APPDATA
godot --path . --resolution 393x873 --fixed-fps 60 --disable-render-loop --script res://tests/corridor_qa.gd -- dawn 44 393 twin echo turret salvo pot png
```

`png`는 각 구간을 렌더하고 실제 입력 이벤트로 선택합니다. 인자는 무기 ID, 시드, 너비, 우선 선택 ID 목록입니다. 선택 ID 뒤에 `gear china gilt reverb silver brass`처럼 갑옷·반지 둘·장신구 둘을 지정할 수 있습니다. `--headless`로 검사할 때는 `png`를 빼세요. 영상은 `--disable-render-loop`와 `png` 대신 엔진 인자 `--write-movie 경로.avi`로 기록합니다. `mechanics_qa.gd`는 별도 접점과 후보 검증, `combat_art_qa.gd`는 일시정지·재시도·완주 보상 버튼을 검사합니다.
