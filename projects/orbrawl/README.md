# ORBRAWL (오브롤)

**상태:** 프리프로덕션 / HTML 시제품 V0 구현·Chromium 기본 기능 검증 완료 (2026-12-02). 정식 Godot 프로젝트는 아직 생성되지 않았다.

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
- [시제품 QA](tests/PROTOTYPE_QA.md): 기능 검증 결과와 추가 검수 범위

## 작업과 구현 범위

**HTML V0 시제품은 제작·커밋 완료.** [client/prototype/index.html](client/prototype/index.html)을 브라우저에서 열어 5탭과 전투·장비·상점·성장·던전을 직접 체험할 수 있다. CSS·JavaScript 포함 단일 파일이며 외부 라이브러리·구매 에셋 없이 동작한다. 임시 재화·장비·보상은 localStorage에 저장된다. **실제 Android 실기기 성능/저장 검증과 Godot 구현·결제 서버 연동은 아직 하지 않았다.**

공용 규칙은 [루트 RULES.md](../../RULES.md)와 [저장소 구조 계약](../../docs/REPOSITORY_STRUCTURE.md), [dev-playbook 최신 main](https://github.com/q93503128-a11y/dev-playbook)을 따른다. project 전용 구현·문서 이외 다른 프로젝트를 변경하지 않는다.

## 2026-12-02 연속 챕터 V0.2

사용자 피드백을 반영해 **방을 하나 클리어할 때마다 홈으로 돌아오던 오류**를 수정했다. [브라우저 시제품](client/prototype/index.html)은 첫 1-1(잡몹 하나)에서 시작해 1-7까지 한 번의 챕터 도전으로 이어진다. 1-1 클리어 즉시 1-2 자동 진입, HP와 전투 중 특성 누적, 마지막 구간에서만 최종 보상/결과창 표시. 현재 7개 구간은 연속 플레이 검증용 축약 데모이며 궁수의 전설 2 전체 스테이지 길이나 물리 전투 완성도를 그대로 재현했다는 뜻이 아니다.

## 2026-12-02 두 번째 HTML 시제품

[동작하는 2차 전투 시제품](client/prototype/index.html): 기본 UI를 유지하면서 **3개 메인 도전 타입(방형/웨이브형/생존형)**, 방형 공 자동 문 이동, EXP 기반 레벨업 3택1, 공의 반발 물리·회전 무기 스윕 검사, 정사각형 난투 경기장을 추가했다. **10방/12웨이브/80초는 빠른 시험을 위한 축약 구성**이며 정식 챕터 길이나 스킬 경제·진짜 Android 앱을 구현한 것은 아니다. [QA 기록](tests/PROTOTYPE_QA.md).
