# ORBRAWL (오브롤)

> [출전 캐릭터와 고유 능력](docs/CHARACTERS.md) · 홈이나 장비에서 캐릭터를 선택하고 원하는 별 단계로 보상 없는 체험을 시작할 수 있다.

> [제1장 초록의 회랑](docs/CORRIDOR_V3.md)에서는 장비 탭에서 무기를 고르고 홈에서 전투를 시작한다. 24방과 6회 조우를 지나 마지막 수호자를 물리치는 구성이다. 아래 날짜별 항목은 각 시점의 기록이다.

**상태:** 프리프로덕션 / HTML 시제품 V0, Godot 전투 수직 단면 및 로비 메뉴 UI 구현·CLI QA 완료 (2026-12-04). Android 내보내기·실기기 검수와 전체 정식 콘텐츠/밸런스는 미완료다.

## 게임 정체성

Android 우선, 세로형 9:16 화면의 2D 자동 물리 난투 + 장비 수집·성장 모바일 RPG. 공(Orb)들이 경기장을 자동으로 돌아다니며 회전 무기/투사체 등으로 싸운다. 플레이어는 직접 조이스틱으로 이동시키지 않고, 장비·능력치·진행 콘텐츠를 선택한다. 쇼츠/광고에서 보는 공의 충돌·반동·우발적인 대결이 전투의 중심이다.

- **게임명:** ORBRAWL (확정, 상표/마켓 중복 검증 별도 필요)
- **정식 엔진:** Godot 4 + GDScript + Godot MCP, Android 우선
- **화면:** 세로형 9:16
- **시각 방향:** 무료 리소스/자체 제작. 궁수의 전설 2 계열 판타지 모바일 RPG UI 구조·분위기와 이전에 검토한 Casual Fantasy GUI (Survivor-like) 유료 팩의 미감을 '참고'만 하며 원본 유료 에셋을 사용하지 않음
- **우선 참고작:** Ball of Ages(전투), Archero 2/Survivor.io/Capybara Go!(홈·성장·상점), Brotato(무기/빌드)

## 정본 문서

- [DESIGN_BIBLE.md](docs/DESIGN_BIBLE.md): **확정/채택/미확정 구분과 기획 최상위 정본**
- [COMBAT_AND_STAGES.md](docs/COMBAT_AND_STAGES.md): 전투와 메인 스테이지/던전
- [CHAPTERS_AND_RUN_SKILLS_V1.md](docs/CHAPTERS_AND_RUN_SKILLS_V1.md): 궁수의 전설 2의 3종 메인 챕터와 EXP 레벨업 3택1 스킬을 ORBRAWL에 맞게 재설계 (미구현)
- [UI_UX.md](docs/UI_UX.md): 세로형 화면 구성·하단 탭·내비게이션
- [PROGRESSION.md](docs/PROGRESSION.md): 공방체 골드 강화, 장비/숙련도
- [ECONOMY_AND_GACHA.md](docs/ECONOMY_AND_GACHA.md): 가상 상품, 수익화, 재화와 권위
- [BENCHMARKS.md](docs/BENCHMARKS.md): 게임별 참고 구조와 권리 주의
- [HTML_PROTOTYPE.md](docs/HTML_PROTOTYPE.md): 제작 예정인 브라우저 시제품 범위
- [ROADMAP.md](docs/ROADMAP.md): 작업 순서와 완료 조건
- [브라우저 실행형 시제품](client/prototype/index.html): 홈·장비·상점·성장·모험·물리 전투 연결
- [Godot 클라이언트 V0](client/godot/README.md): 첫 정식 엔진 수직 단면과 반복 QA 방법
- [Godot 수직 단면 검수 기록](docs/GODOT_VERTICAL_SLICE_V0.md): 구현 범위·임시 데이터·검증/미검증 사항
- [시제품 QA](tests/PROTOTYPE_QA.md): 기능 검증 결과와 추가 검수 범위

## 작업과 구현 범위

**HTML V0 시제품은 제작·커밋 완료.** [client/prototype/index.html](client/prototype/index.html)을 브라우저에서 열어 5탭과 전투·장비·상점·성장·던전을 직접 체험할 수 있다. CSS·JavaScript 포함 단일 파일이며 외부 라이브러리·구매 에셋 없이 동작한다. 임시 재화·장비·보상은 localStorage에 저장된다. **실제 Android 실기기 성능/저장 검증과 Godot 구현·결제 서버 연동은 아직 하지 않았다.**

HTML V0 시제품과 Godot V0 수직 단면은 서로 독립 구현이다. Android 실기기·내보내기, 전체 장비 경제, 추가 챕터 유형, 실제 결제/서버는 아직 검증하지 않았다.

공용 규칙은 [루트 RULES.md](../../RULES.md)와 [저장소 구조 계약](../../docs/REPOSITORY_STRUCTURE.md), [dev-playbook 최신 main](https://github.com/q93503128-a11y/dev-playbook)을 따른다. project 전용 구현·문서 이외 다른 프로젝트를 변경하지 않는다.

## 2026-12-02 연속 챕터 V0.2

사용자 피드백을 반영해 **방을 하나 클리어할 때마다 홈으로 돌아오던 오류**를 수정했다. [브라우저 시제품](client/prototype/index.html)은 첫 1-1(잡몹 하나)에서 시작해 1-7까지 한 번의 챕터 도전으로 이어진다. 1-1 클리어 즉시 1-2 자동 진입, HP와 전투 중 특성 누적, 마지막 구간에서만 최종 보상/결과창 표시. 현재 7개 구간은 연속 플레이 검증용 축약 데모이며 궁수의 전설 2 전체 스테이지 길이나 물리 전투 완성도를 그대로 재현했다는 뜻이 아니다.

## 2026-12-02 두 번째 HTML 시제품

[동작하는 2차 전투 시제품](client/prototype/index.html): 기본 UI를 유지하면서 **3개 메인 도전 타입(방형/웨이브형/생존형)**, 방형 공 자동 문 이동, EXP 기반 레벨업 3택1, 공의 반발 물리·회전 무기 스윕 검사, 정사각형 난투 경기장을 추가했다. **10방/12웨이브/80초는 빠른 시험을 위한 축약 구성**이며 정식 챕터 길이나 스킬 경제·진짜 Android 앱을 구현한 것은 아니다. [QA 기록](tests/PROTOTYPE_QA.md).


## 2026-12-02 Godot 첫 수직 단면

[Godot 4.7.2 클라이언트](client/godot/)에 홈 화면, 단계/상품 팝업, 자동 공 난투, 3교전(일반 1명 → 일반 2명 → 보스), EXP 3택1, 자동 문 이동, 승패 결과와 보상 수령을 독립 구현했다. 320×700·450×800 실제 렌더링 화면과 전체 승리/패배 보상 경로를 CLI 기반 QA로 확인했다. 전투 및 경제 수치는 시험용이며, 장비 상세 기능·Defense/Survival·Android 설치/실기기 검수는 포함하지 않는다. 자세한 구현/제약은 [Godot 수직 단면 검수 기록](docs/GODOT_VERTICAL_SLICE_V0.md)을 본다.

## 2026-12-04 로비 메뉴 UI

기존 홈과 게임 시스템을 유지하면서 상점·장비·모험·성장 화면 구조, 공통 HUD/하단 메뉴, 독립 NinePatch/PNG UI 에셋을 Godot에 추가했다. 상품·장비·던전·성장 수치가 아직 정식 프로필 데이터가 아니므로 화면 검수 fixture로만 표현하고 실제 저장/경제에는 연결하지 않는다. 세 해상도에서 화면과 주요 메뉴 경로를 CLI로 확인했다. 세부 상태와 미검증 범위는 [UI_UX.md](docs/UI_UX.md), [Godot 클라이언트 README](client/godot/README.md), [에셋 출처](client/godot/assets/ui/ASSET_PROVENANCE.md)를 참고한다.
