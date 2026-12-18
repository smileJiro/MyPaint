# MyPaint 코딩 표준

규칙을 바꿀 때는 이 문서를 먼저 고치고, 이유는 개발 컨텍스트에 남긴다.

## 이름

| 대상 | 규칙 | 예 |
|---|---|---|
| MFC 창 계열 클래스 | `C` + PascalCase | `CMainDlg`, `CCanvasView` |
| 프로젝트 기반 클래스 | `C` + 이름 + `Base` | `CDialogBase`, `CWndBase` |
| 순수 C++ 클래스 | PascalCase, `mp` 네임스페이스 | `mp::Canvas` |
| 인터페이스 | `I` + PascalCase | `mp::ITool` |
| 함수 | PascalCase | `ApplyFilter()` |
| 멤버 / 정적 멤버 | `m_` / `s_` + camelCase | `m_zoom` |
| 지역 변수, 매개변수 | camelCase | `imagePoint` |
| 상수 | `k` + PascalCase | `kMaxUndoCount` |
| 열거형 | `enum class`, 값도 PascalCase | `ToolType::Pencil` |
| 사용자 정의 메시지 | `WM_MP_` + 대문자 | `WM_MP_CANVAS_CHANGED` |

- 헝가리안 표기는 쓰지 않는다. MFC 재정의 시그니처의 원래 매개변수 이름만 예외.
- 이식한 필터 모듈도 이 규칙으로 바꿔서 옮긴다.

## 파일, 폴더, 필터

- 클래스 하나에 파일 한 쌍. 파일 이름은 클래스 이름에서 `C`를 뺀 것.
- **헤더는 `MyPaint/Public/`, cpp는 `MyPaint/Private/`** 아래 같은 하위 경로에 둔다. include는 `Public/` 기준 경로로 쓴다.
- 분류는 네 개이고, **의존은 같거나 작은 번호 쪽으로만** 향한다.

| 분류 | 내용 |
|---|---|
| `0.Util` | RAII 가드, 픽셀 유틸리티, 예외, 로그 |
| `1.System` | 치트 명령, 실행 취소 기록, 파일 입출력, 필터 팩토리와 파이프라인 |
| `2.Object` | 캔버스 문서, 그리기 도구, 이미지 필터 |
| `3.UI` | 프로젝트 기반 클래스, 대화 상자, 캔버스 뷰 |

- 실제 폴더 이름에는 번호를 붙이지 않는다(`Public/Object/Filter/...`).
- VS 필터는 번호 붙은 분류 이름을 쓰고, 같은 클래스의 `.h`와 `.cpp`를 같은 필터에 둔다. MFC 공통 파일(`pch`, `framework.h`, `Resource.h`, `.rc`)과 앱 진입점은 루트에 둔다.

## 주석

- 코드 안에는 주석을 쓰지 않는다.
- 헤더 파일 맨 위에만 그 클래스나 헤더의 목적과 기능을 두세 줄로 적는다.

## 클래스

- `override`, `final`, `explicit`, `const`, `[[nodiscard]]`를 적극적으로 쓴다.
- 창 클래스와 GDI 자원을 가진 클래스는 복사를 금지한다.
- 캐스트는 `static_cast`, `reinterpret_cast`만 쓴다.
- 메시지 핸들러는 입력을 해석해 로직 클래스를 부르는 일만 한다.

## 메모리와 자원

| 자원 | 관리 방법 |
|---|---|
| GDI 객체, DC | MFC 래퍼(`CPen`, `CBitmap`, `CPaintDC` 등)를 지역 변수나 멤버로 |
| DC에 선택한 객체 | `SelectObjectGuard`(직접 만든 RAII)로 원복 |
| DIB `HBITMAP` | 만들자마자 `CBitmap::Attach` |
| 자식 창, 컨트롤 | 부모의 멤버 객체 |
| 모달 대화 상자 | 지역 변수 + `DoModal()` |
| 직접 만든 객체 | `std::unique_ptr`로 소유, 다른 곳은 참조나 원시 포인터로 관찰만 |
| 버퍼, 목록 | 표준 컨테이너. MFC 컬렉션은 쓰지 않음 |

- `new`/`delete`를 직접 쓰지 않는다. 예외는 `PostNcDestroy`에서 `delete this` 하는 모덜리스 창뿐이며, 이런 창은 `unique_ptr`로 감싸지 않는다.
- `GetDlgItem`, `FromHandle`이 돌려준 포인터는 저장하지 않는다.

## 오류 처리

- 프로그래머 실수는 `ASSERT`, 부수 효과가 있는 호출의 검사는 `VERIFY`.
- 잘못된 입력은 로직 계층(`System`, `Object`)에서 표준 예외로 알린다.
- **메시지 핸들러와 명령 실행기에서 반드시 `try/catch`로 받는다.** MFC는 메시지 처리 중 `CException`만 잡으므로, 표준 예외가 창 프로시저 밖으로 나가면 프로그램이 종료된다.
- 실패할 수 있는 Win32/MFC 호출은 반환값을 확인한다.

## 그리기

| 규칙 | 이유 |
|---|---|
| 화면이 아니라 **캔버스 비트맵에 그리고**, `OnPaint`는 그 비트맵을 복사만 한다 | 화면 DC에 그린 내용은 창이 가려지거나 최소화되면 사라진다. 그림의 원본은 항상 비트맵 하나에 있어야 저장, 실행 취소, 필터가 같은 데이터를 다룬다. |
| `OnPaint`는 **메모리 DC에 완성한 뒤 한 번에 `BitBlt`** 한다(더블 버퍼링) | 화면에 바로 여러 번 그리면 중간 상태가 보여 깜빡인다. |
| `OnEraseBkgnd`는 `TRUE`를 돌려주고, 갱신 요청은 `Invalidate(FALSE)` / `InvalidateRect(&rect, FALSE)` | 배경을 먼저 지우는 단계가 깜빡임의 다른 원인이다. 어차피 전체를 덮어 그리므로 지울 필요가 없다. |
| 바뀐 영역만 `InvalidateRect`로 갱신한다 | 큰 캔버스에서 펜 한 획마다 전체를 다시 그리면 드래그가 느려진다. |
| 픽셀을 훑는 작업은 `GetPixel`/`SetPixel` 대신 **DIB 메모리를 직접** 다룬다 | 두 함수는 픽셀마다 커널을 호출해서, 채우기나 필터처럼 수십만 픽셀을 도는 작업이 수 초씩 걸린다. |
| 24비트 DIB는 **행마다 4바이트 정렬 패딩**이 있으므로 항상 stride로 행을 찾는다 | `width × 3`으로 계산하면 너비가 4의 배수가 아닐 때 이미지가 비스듬히 밀린다. 이식할 `ImageBuffer`는 패딩이 없어서 변환할 때 특히 주의해야 한다. |
| 이미지 좌표와 화면 좌표는 변수 이름으로 구분하고(`imagePoint`, `screenPoint`) **변환은 한 클래스에서만** 한다 | 확대·축소와 화면 이동이 들어가면 두 좌표가 달라진다. 변환이 여러 곳에 흩어지면 선택 영역, 도형, 스포이트가 조금씩 어긋나는 버그가 생긴다. |
| 마우스를 누를 때 `SetCapture`, 뗄 때 `ReleaseCapture`, `WM_CAPTURECHANGED`에서 상태 정리 | 드래그 중 창 밖에서 버튼을 떼면 떼는 메시지를 못 받아 드래그가 끝나지 않는다. |

## 빌드

- `/W4` + 경고를 오류로 취급(`/WX`). 경고를 끌 때는 해당 줄에서만 `#pragma warning(suppress: 번호)`.
- 외부 라이브러리 금지. 표준 라이브러리, MFC, Windows SDK만.
- 커밋 전에 Debug와 Release x64를 모두 빌드한다.

## 커밋

- 제목: `유형: 영어 명령형 한 줄` (예: `feat: Add canvas view with double buffering`)
- 유형: `feat`(기능), `fix`(버그), `refactor`(동작 변화 없는 구조 변경), `test`(테스트 시나리오), `docs`(문서), `chore`(빌드 설정, 도구, 정리)
- 본문에는 무엇을 왜 바꿨는지 쓴다. 커밋 하나에 논리적 변경 하나.
