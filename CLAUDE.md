# MyPaint

MFC 대화 상자 기반 그림판 채용 과제.

- 과제 요건과 제약: `docs/assignment.md` (기획보다 우선)
- 목표, 범위, 작업 순서와 진행 상태: `docs/intent/mypaint.md`
- 코딩 규칙: `docs/conventions.md`

## 작업 지시 해석

- 지시의 의도나 목적이 불분명하면 계획을 세우거나 코드를 쓰기 전에 `interview-me` 스킬을 호출해 필요한 정보를 수집한다.
  - 불분명한 경우: 왜 하는지(목적), 누구를 위한 것인지(대상), 무엇이 되면 끝인지(완료 기준), 무엇을 지켜야 하는지(제약) 중 하나라도 빠져서 결과가 달라질 수 있을 때
  - 오타 수정, 단순 조회, 대상과 방법이 명확한 지시는 묻지 않고 바로 수행한다.
- 인터뷰로 확정한 의도는 `docs/intent/<주제>.md`에 목적과 범위가 아닌 것을 포함해 저장한다.

## 코드 작업

- 코드 작업을 맡은 세션이나 에이전트는 **시작할 때 한 번만** `docs/conventions.md`를 읽는다. 같은 세션 안에서 다시 읽지 않는다.
  - 에이전트에게 코드 작업을 맡길 때는 지시문에 이 규칙을 포함한다.
- 코드 작업은 superpowers 플러그인 스킬로 아래 순서를 따른다.
  1. **브레인스토밍**: `superpowers:brainstorming`으로 설계 방향을 정한다.
     - 시작할 때 다룰 기능의 `docs/devlog/<영역>/<기능>.md`를 읽는다. 관련 기록이 있었으면 `tools/devlog/devlog-stat.cmd hit <영역>/<기능>`, 없었거나 파일이 없으면 `miss`로 호출한다.
     - 브레인스토밍이나 주요 기능 구현이 끝나면 `devlog` 스킬로 기록을 남긴다.
  2. **기능 명세**: `superpowers:writing-plans`로 명세와 구현 계획을 문서로 남긴다.
  3. **구현**: `superpowers:executing-plans` 또는 `superpowers:subagent-driven-development`로 계획대로 구현한다.
  4. **검증**: `superpowers:verification-before-completion`으로 빌드와 동작을 확인한 뒤에만 완료라고 보고한다.
- 의도가 불분명하면 이 흐름보다 먼저 `interview-me`로 의도를 확정한다.
