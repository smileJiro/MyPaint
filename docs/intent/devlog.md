# devlog 기획 의도

인터뷰로 확정한 의도입니다. `docs/intent/mypaint.md`의 작업 3번과 4번을 한 작업으로 묶은 것입니다. (작성일 2026-12-18)

## 목표 (Why)

5번 이후 설계와 구현에서 결정이 빠르게 쌓이기 전에, 개발 컨텍스트를 기록하고 다시 읽는 틀을 정한다.
이후 세션의 Claude가 코드를 쓰기 전에 해당 기능의 결정만 골라 읽을 수 있어야 한다.

## 대상 (Who)

- **기록의 1차 독자**: 이후 세션의 Claude
- **지표를 보는 사람**: 사용자
- 평가자에게는 README에서 구조를 소개하는 것으로 충분하다.

## 만들 것

1. **기록 구조**: `docs/devlog/<영역>/<기능>.md`
   - 기록 하나는 한 줄이다.
   - 각 줄 앞에 성격을 나타내는 접두(맥락, 채택, 폐기 등)를 붙인다.
   - 파일은 첫 기록이 생길 때 만든다.
2. **`devlog` 스킬**: 기록을 쓴다. 맞는 파일에 접두가 붙은 한 줄을 추가하고, 파일이 없으면 만든다.
3. **`CLAUDE.md` 읽기 규칙 한 줄**: 브레인스토밍을 시작할 때 해당 기능 파일을 읽는다.
4. **첫 기록 6건**: 24비트 BGR, 멀티스레딩 보류, 치트 스크립트 검증, 필터 이식과 stride, v143, Public/Private
5. **hit/miss 집계 프로그램**: 기능 파일을 찾으러 갔을 때 관련 기록이 있었으면 hit, 없었으면 miss로 파일 단위 횟수를 올린다. 목적은 devlog 시스템 자체를 유지할지 판단하는 것이다.

### 파일 단위 (합의한 수준)

의도 문서의 기능 표에 있는 항목 하나가 파일 하나가 되는 수준이다. 아래는 예시이며, 파일은 필요할 때 만든다.

| 폴더 | 파일 |
|---|---|
| `build/` | `toolset.md`, `warnings.md`, `static-link.md` |
| `structure/` | `folders.md`, `base-classes.md` |
| `canvas/` | `pixel-format.md`, `double-buffering.md`, `zoom-pan.md`, `coordinates.md` |
| `tools/` | `pencil-eraser.md`, `shapes.md`, `fill.md`, `picker.md`, `selection.md`, `clipboard.md` |
| `edit/` | `undo-redo.md` |
| `ui/` | `palette.md`, `stroke-width.md`, `status-bar.md` |
| `file/` | `open-save.md`, `close-confirm.md` |
| `filter/` | `port.md`, `preview.md`, `filter-dialog.md` |
| `verify/` | `cheat-command.md`, `scenario-script.md`, `nightly-run.md` |
| `perf/` | `threading.md` |

## 완료 기준 (Success)

- 새 세션이 `CLAUDE.md` 규칙만 보고 브레인스토밍을 시작할 때 해당 기능 파일 한두 개만 읽고, 조회 결과를 hit 또는 miss로 집계한다.
- 스킬을 호출하면 맞는 파일에 접두가 붙은 한 줄이 추가된다.
- 첫 기록 6건이 들어 있다.
- 사용자가 명령 하나로 파일별 hit/miss 횟수를 볼 수 있다.

## 제약 (Constraint)

- **작성 규약은 얇게**: 기록이 쌓여도 읽기 비용이 커지지 않아야 한다. 기록은 한 줄이고, 가장 직접 관련된 파일 한 곳에만 쓴다.
- **훅은 쓰지 않는다**: 개발 병목이 심해진다. 스킬과 `CLAUDE.md` 규칙으로만 운영한다.
- **기록 시점은 두 가지뿐**: 주요 기능 구현 완료, 브레인스토밍 종료
- **집계 숫자는 devlog 파일 밖에 둔다**: 읽기 비용을 늘리지 않기 위해서다.
- **통째로 걷어낼 수 있어야 한다**: 다른 코드나 문서가 devlog에 의존하지 않게 한다.

## 이번 범위가 아닌 것 (Out of scope)

- 훅이나 자동 강제 장치
- 읽기 전용 스킬
- 색인 파일과 태그 체계(폴더 구조가 대신한다)
- 결정 하나당 파일 하나 방식
- 여러 줄짜리 배경 설명
- 줄 단위 hit/miss 판정
- 지표를 근거로 한 자동 삭제(판단은 사용자가 한다)
- README 작성(`mypaint.md` 11번에서 한다)

## 브레인스토밍에서 확정할 것

- 스킬 위치(`.claude/skills/devlog/`에 두고 커밋하는 안)
- 접두의 정확한 목록과 한 줄의 표기 형식(날짜를 넣을지 등)
- 집계 프로그램의 구현 수단과 위치
- 찾는 기능 파일이 아예 없을 때 miss로 셀지 여부
