# ORBRAWL (오브롤)

**상태:** 프리프로덕션 / 기획 문서 등록 (2026-12-02). HTML 시제품과 Godot 프로젝트는 아직 생성되지 않았다.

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
- [UI_UX.md](docs/UI_UX.md): 세로형 화면 구성·하단 탭·내비게이션
- [PROGRESSION.md](docs/PROGRESSION.md): 공방체 골드 강화, 장비/숙련도
- [ECONOMY_AND_GACHA.md](docs/ECONOMY_AND_GACHA.md): 가상 상품, 수익화, 재화와 권위
- [BENCHMARKS.md](docs/BENCHMARKS.md): 게임별 참고 구조와 권리 주의
- [HTML_PROTOTYPE.md](docs/HTML_PROTOTYPE.md): 제작 예정인 브라우저 시제품 범위
- [ROADMAP.md](docs/ROADMAP.md): 작업 순서와 완료 조건

## 작업과 구현 범위

우선은 기획과 화면 구조를 기록한다. 다음 작업에서 브라우저용 **홈/장비/상점/성장/모험/전투가 실제로 연결되는 세로형 HTML 시제품**을 만든 뒤 시각·조작·전투감을 검토한다. 그 후 Godot 정식 구현으로 옮긴다. 지금은 코드를 구현하거나 HTML 시제품이 작동한다고 주장하지 않는다.

공용 규칙은 [루트 RULES.md](../../RULES.md)와 [저장소 구조 계약](../../docs/REPOSITORY_STRUCTURE.md), [dev-playbook 최신 main](https://github.com/q93503128-a11y/dev-playbook)을 따른다. project 전용 구현·문서 이외 다른 프로젝트를 변경하지 않는다.
