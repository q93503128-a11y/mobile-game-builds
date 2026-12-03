# ORBRAWL Godot 클라이언트 V0

Godot 4.7.2 안정판으로 작성한 첫 플레이 가능 수직 단면입니다. 전체 제작 완료나 Android 실기기 검수를 의미하지 않습니다.

## 실행

Godot 4.7.2에서 이 디렉터리의 `project.godot`을 열고 실행합니다. 기본 씬은 `scenes/Main.tscn`입니다. 화면은 세로형 720×1280 기준이며, 게임 중 공의 이동은 자동입니다. 플레이어는 전투를 시작하고, EXP 레벨업 카드와 일시정지/결과 UI를 선택합니다.

## 검수 스크립트

터미널에서 프로젝트 디렉터리로 이동해 Godot CLI를 실행합니다. 렌더링 캡처가 필요한 스크립트는 `--headless`로 실행하지 않습니다.

```powershell
$project = (Resolve-Path .).Path
$env:APPDATA = Join-Path $env:TEMP 'orbrawl_qa-run-profile'
godot --path $project --script res://tests/playthrough_qa.gd
```

`playthrough_qa.gd`는 전체 전투를 자동으로 실행하고 스킬 선택을 진행합니다. 검수용으로 게임 시간을 2배로 설정하며, 스크린샷과 로그를 `%TEMP%\orbrawl_qa`에 저장합니다. `defeat_policy_qa.gd`는 첫 교전을 클리어한 뒤 두 번째 교전에서 검수용 패배를 발생시켜, 보상 보존과 패배 결과를 확인합니다. 이 패배는 자연 플레이 밸런스 확인이 아닙니다.

`capture_ui_states.gd`는 320×700 화면에서 단계 보상/상품/스킬/승리 결과 UI를 캡처하고, 보상 수령·중복 방지·예시 상품 구매를 호출합니다. 같은 임시 `APPDATA`를 `profile_readback_qa.gd`에 지정하면 프로세스 재시작 뒤 저장값을 확인할 수 있습니다.

프로필은 Godot의 `user://orbrawl_profile.cfg`에 저장됩니다. 검수에서 사용한 수치는 시험용이며 최종 게임 밸런스나 경제 결정이 아닙니다.

## 시연 범위

홈, 3교전 방형 챕터, EXP 3택1, 검/창/활/망치 공격, 보스 원거리 예고 공격, 자동 문 이동, 승패 결과, 단계/완주 보상과 예시 상품이 포함됩니다. 장비 탭은 6슬롯 구조만 보여주며 실제 장비 수집·장착·강화·합성은 미구현입니다. Defense/Survival 모드, 실제 결제, 서버, Android APK/실기기 검수도 포함되지 않습니다.

한국어 글꼴 Gowun Dodum을 `assets/fonts/`에 포함했습니다. 라이선스 고지는 `assets/fonts/OFL.txt`를 확인하세요.

## 로비 홈 디자인

홈 화면은 `scripts/ui/home_screen.gd`에서 화면 요소와 기존 `ProfileStore` 데이터 연결을 분리해 구성합니다. Capybara Go!의 레이아웃을 기준으로 삼은 검토용 화면이며, 원작 이미지를 사용하지 않고 ORBRAWL용 그래픽을 새로 제작했습니다. 배경, CTA, 챕터 배너, 좌우 버튼 표면, 하단 탭 표면, 재화·콘텐츠·보상 아이콘을 개별 이미지로 유지하고, 크기 변경이 필요한 프레임만 NinePatch SVG로 사용합니다. 현재 에셋·데이터 매핑은 `assets/home/capybara_review/ASSET_PROVENANCE.md`에 기록했습니다. 글꼴은 OFL 전문을 포함한 Noto Sans KR 가변 글꼴이며 다른 화면의 기존 글꼴은 유지합니다. 원본 디자인과 비교한 뒤 사용자가 수정 방향을 정하기 전까지 이 화면은 1차 재현본입니다.

Windows 데스크톱 실행은 현재 모니터의 사용 가능 영역 안에 9:16 창을 맞추고 가운데 배치합니다. 창 크기 조절을 허용하며 캔버스 비율은 유지합니다. Android/iOS 실행에는 데스크톱 창 크기 조절을 적용하지 않습니다.

홈 검수에는 `home_flow_qa.gd`의 오퍼·보상·탭·전투 시작 흐름과 `home_responsive_qa.gd`의 320×700, 393×873, 450×800 레이아웃 캡처를 사용합니다. 실제 Android 기기, 노치/세이프 에어리어와 터치 체감은 이 검수에 포함되지 않습니다.
