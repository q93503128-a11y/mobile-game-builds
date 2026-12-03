# Lowfire 홈 화면 UI 개선 — 기준 시안 반영 검수 보고서

## 기준 및 범위

- 저장소/브랜치: `q93503128-a11y/mobile-game-builds` / `main`
- 작업 시작 기준 HEAD 및 당시 `origin/main`: `406be2a4d085b2e4f411c9aa71fba776e32c8f47`
- 구현 커밋: `cd2adfd71bbe64fb4e1448a479c557efe0630e56`
- Unity: `6000.3.19f1`
- Unity 프로젝트: `projects/wildfolk/client`
- 기준 시안의 프로필·재화 HUD, 큰 플레이 CTA, 두 번째 플레이 카드, 보조 메뉴, 하단 메뉴 위계를 현재 Lowfire의 배경·로고·기존 아트에 맞춰 반영했다. 배경과 Lowfire 로고 파일은 수정하지 않았다.
- 범위는 홈 UI, 이를 적용하는 MainMenu 씬, 전용 시각 QA와 해상도 선택 보조에 한정했다. 신규 폰트와 아트 파일은 만들지 않았고 기존 카드/아이콘 아틀라스를 재사용했다.

## 변경 사항

| 파일 | 변경 |
|---|---|
| `client/Assets/Wildfolk/Runtime/UI/HomeScreen.cs` | 저장 상태에 따른 기본 CTA, 반응형 배치, 프로필/재화 HUD 정렬, 메인·보조·하단 버튼의 아이콘·텍스트 배치 개선 |
| `client/Assets/Wildfolk/Editor/FrontendSceneBuilder.cs` | 기존 장면 카드의 윤곽 마스크, 버튼 프레임, 상세 문구 플라크, 텍스트 외곽선·그림자 적용 |
| `client/Assets/Wildfolk/Editor/HomeRemakeVisualQa.cs` | 격리 QA 프로필 지원, 버튼 문자열의 실제 렌더 문자 수와 preferred height 검사 |
| `client/Assets/Wildfolk/Editor/VisualGameView.cs` | 이미 열린 Game View의 해상도 설정은 `SetSize`를 사용하도록 정리. 창 표시/포커스 호출은 하지 않음 |
| `client/Assets/Wildfolk/Scenes/MainMenu.unity` | 위 홈 UI 변경을 실제 MainMenu 씬에 반영 |

### 디자인 해석 및 잔여 차이

- 메인 CTA를 가장 큰 장면형 버튼으로 두고, 저장된 세계 유무에 따라 `이어하기` 또는 `새 세계 시작` 문구와 보조 정보가 바뀌게 했다. 저장이 있으면 싱글플레이·멀티플레이 카드가 각각 표시된다. 저장이 없을 때는 새 세계 CTA가 싱글플레이 시작 동작을 맡고 멀티플레이 카드가 별도 표시된다.
- 보조 메뉴와 하단 3개 메뉴는 독립 버튼 프레임과 터치 영역을 가진다. 장면 카드는 모서리가 남지 않도록 기존 형태 마스크를 사용한다.
- 844×390에서 작은 정보와 보조 메뉴는 공간 제약으로 압축되어 보인다. 캡처에서 문자는 버튼 안에 들어오지만, 최신 시안의 풍부한 금장 장식·큰 내부 일러스트·더 강한 타이포그래피 밀도까지 동일하게 재현된 것은 아니다. 기존 에셋을 재사용했기 때문에 아트 밀도에는 차이가 남는다.
- 따라서 구현/회귀 검증은 통과했으나 디자인 최종 승인은 `PENDING USER REVIEW`다. 첨부 시안과의 시각적 동일성을 PASS로 주장하지 않는다.

## 원인과 수정 전후

- 수정 전 844×390 캡처에서는 메인 CTA 제목이 렌더링되지 않았고 보조 정보가 프레임과 겹쳐 보였다. Unity TextGenerator 진단에서 제목의 할당 높이는 `69.75`, preferred height는 `80`, 표시 가능 문자는 `0`이었다.
- CTA 및 제목 영역을 재배치하고 상세 정보를 별도 프레임 플라크 안에 두었다. 긴 가로 플라크에는 가로형 프레임/마스크를 사용했다. 글자 크기를 임의로 줄이는 대신 QA가 실제 표시 문자 수와 preferred height를 검증하도록 보강했다.
- 수정 전 증거: [`captures-verified/no-save-ko-844x390.png`](captures-verified/no-save-ko-844x390.png)
- 수정 후 증거: [`captures-final-03/no-save-ko-844x390.png`](captures-final-03/no-save-ko-844x390.png), [`captures-final-03/saved-ko-844x390.png`](captures-final-03/saved-ko-844x390.png)

## 실제 Unity 시각 검증

실제 Unity Editor의 MainMenu Game View에서 원본 픽셀 캡처를 만들고 주요 해상도 샘플을 직접 확대 확인했다. 자동 QA의 기하/텍스트 검증과 시각 판단을 별도로 기록한다.

| 상태 | 언어 | 844×390 | 1280×720 | 1920×1080 |
|---|---|---|---|---|
| 저장 없음 | 한국어 | 캡처/검토 | 캡처/검토 | 캡처 |
| 저장 없음 | 영어 | 캡처 | 캡처 | 캡처 |
| 저장 있음 | 한국어 | 캡처/검토 | 캡처/검토 | 캡처 |
| 저장 있음 | 영어 | 캡처/검토 | 캡처 | 캡처/검토 |

- 별도 캡처: 눌림 상태와 비활성 상태 각 844×390 한국어.
- 결과 목록 및 SHA-256: [`captures-final-03/results.json`](captures-final-03/results.json)
- 최종 증거: PNG 14장과 JSON 1개, 총 `22,609,289` bytes. 디렉터리 내 각 파일의 SHA-256을 확인했다.
- 직접 확인한 항목: 메인 문구 표시, 상세 플라크 프레임 안쪽 마스킹, 카드 텍스트/프레임 배치, 한국어·영어 문자열, 저장 유무별 CTA, footer 버튼 배치, 눌림/비활성 시각 상태. 844×390은 화면 정보가 빽빽하고 최신 시안의 화려한 아트 밀도와 차이가 남아 있어 승인 대기다.

### 844×390 저장 있음 / 한국어

![Unity Game View 844x390 Korean saved state](captures-final-03/saved-ko-844x390.png)

## 기능 및 회귀 검증

- Editor 시각 QA: `captures-final-03/results.json`의 `Passed: true`, 총 14개 캡처. 저장 없음 CTA, 격리 프로필에서 임시 월드를 만든 뒤 홈 복귀 시 이어하기 활성화, 프로필 경로, 프레임 마스킹, 하단 버튼과 상태 피드백 검사를 수행했다.
- EditMode 통과 (2/2):
  - `Wildfolk.Tests.FrontendContractTests.AppStartsAtHomeAndGameplayRemainsEnabled`
  - `Wildfolk.Tests.FrontendContractTests.SaveRulesReferenceGameplayContentAndHomeKeysHaveBothLanguages`
- PlayMode 통과 (2/2):
  - `Wildfolk.Tests.FrontendPlayTests.ActualButtonsStartSaveReturnConfirmCancelAndContinueWithoutDuplicateServices`
  - `Wildfolk.Tests.FrontendPlayTests.CampNavigationAndProfileRowsReachTheirRealDestinations`
- 테스트는 `LOWFIRE_HOME_REMAKE_PROFILE_ROOT`로 지정한 D:의 격리 QA 프로필을 사용했다. 전체 테스트, Android 빌드, 실기기 검증은 하지 않았다. 상점 결제/출석 보상 등 모든 외부 서비스 상태까지 실제 계정으로 검증한 것은 아니다.
- MCP 연결은 `D:/Lowfire-Workspace/mobile-game-builds/projects/wildfolk/client`, Unity `6000.3.19f1`, 활성 씬 `MainMenu`를 확인했다. Unity 창 포커스/Show 호출 없이 검증했다. 콘솔의 C# 오류는 없었으며 기존 Google IOS Resolver assembly load 경고 1건은 남아 있다.

## 기존 로컬 파일과 데이터 보존

- 작업 전 보호 스냅샷: `D:/Lowfire-Workspace/local-only/Lowfire-Home-Reference-Implementation-2026-12-03` (714개 파일, 총 294,569,377 bytes; 작업 전 SHA-256 목록 포함).
- 현재 작업 범위의 3개 사전 변경 소스를 제외한 나머지 기존 스냅샷 파일 `711/711`의 SHA-256이 일치했다. 작업 전 변경된 `DefaultNetworkPrefabs.asset`, 기존 `.meta` 변경과 기타 미추적 파일은 이번 커밋에 넣지 않았으며 로컬에 보존되어 있다.
- 기존 사용자 저장 파일 `client/UserData/world-v1.json`은 현재 32,898 bytes, SHA-256 `9BC7C5F3364E9DAF3E3676F94423AD0C8EFFF884517603A641DBC384BE37EEB4`, 마지막 수정 시각 `2026-11-16 20:33:43`이다. QA는 격리 프로필을 사용했다. 작업 전 이 저장 파일의 해시를 기록하지 않았으므로 전후 바이트 동일성은 `UNVERIFIED`다.
- 기존 프로젝트 내 사용자 저장 데이터 및 네트워크 프리팹 관련 변경을 초기화하거나 커밋하지 않았다.

## 상태 요약

- 코드/레이아웃 회귀 검증: `PASS`
- 캡처·언어·해상도 검증: `PASS` (요청 조합 전부 캡처, 주요 샘플 원본 시각 검토)
- 사용자 기준 시안 대비 최종 디자인 승인: `PENDING USER REVIEW`
- Android/실기기: `UNVERIFIED`
- 기존 사용자 저장 파일의 전후 해시 비교: `UNVERIFIED`
- 기존 Unity 콘솔 외부 resolver 경고: `UNRESOLVED` (이번 홈 UI 변경과 무관한 기존 경고)
- 커밋: `cd2adfd71bbe64fb4e1448a479c557efe0630e56` — `Improve Lowfire home screen visual hierarchy`
