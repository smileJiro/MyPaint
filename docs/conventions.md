# MyPaint 코딩 표준

이 프로젝트의 모든 코드에 적용하는 규칙입니다. 사람이 쓰든 AI가 쓰든 같은 규칙을 따릅니다.
규칙을 바꿔야 할 일이 생기면 이 문서를 먼저 고치고, 바꾼 이유는 개발 컨텍스트에 남깁니다.

## 1. 이름

| 대상 | 규칙 | 예 |
|---|---|---|
| MFC 창 계열 클래스 (`CWnd`, `CDialog` 파생) | `C` + PascalCase. MFC 관례를 따름 | `CMainDlg`, `CCanvasView` |
| 프로젝트 기반 클래스 (MFC 클래스를 감싼 공통 베이스) | `C` + 이름 + `Base` | `CDialogBase`, `CWndBase` |
| 순수 C++ 클래스 (MFC를 상속하지 않음) | PascalCase, 접두사 없음, `mp` 네임스페이스 | `mp::Canvas`, `mp::UndoStack` |
| 인터페이스 (순수 가상 함수만 있는 클래스) | `I` + PascalCase | `mp::ITool`, `mp::ICommand` |
| 함수, 메서드 | PascalCase. MFC 메서드와 섞여도 일관되게 보이도록 | `ApplyFilter()`, `GetPixel()` |
| 멤버 변수 | `m_` + camelCase | `m_zoom`, `m_undoStack` |
| 정적 멤버 변수 | `s_` + camelCase | `s_instanceCount` |
| 지역 변수, 매개변수 | camelCase | `dirtyRect`, `imagePoint` |
| 상수 (`constexpr`, `const` 전역) | `k` + PascalCase | `kMaxUndoCount` |
| 열거형 | `enum class` + PascalCase, 값도 PascalCase | `ToolType::Pencil` |
| 사용자 정의 메시지 | `WM_MP_` + 대문자 | `WM_MP_CANVAS_CHANGED` |
| 리소스 ID | MFC 관례(`IDD_`, `IDC_`, `ID_`, `IDR_`) + 대문자 | `IDC_BTN_PENCIL` |
| 치트 명령 이름 | 소문자 단어, 하위 명령은 공백 구분 | `tool pencil`, `zoom 4` |

- 헝가리안 표기(`nCount`, `szName`, `bEnabled`)는 쓰지 않습니다. **MFC가 정한 시그니처를 재정의할 때만** 원래 매개변수 이름(`pDX`, `nFlags`)을 그대로 둡니다.
- 약어는 단어처럼 씁니다: `DibSection`, `RoiRect` (`DIBSection`이 아님).
- bool은 질문형으로 짓습니다: `IsModified()`, `m_hasSelection`.

## 2. 파일, 폴더, Visual Studio 필터

### 파일

- 클래스 하나에 파일 한 쌍. 파일 이름은 **클래스 이름에서 접두사 `C`를 뺀 것**입니다: `CCanvasView` → `CanvasView.h/.cpp`.
- 이식한 필터 모듈도 이 표준(이름, 네임스페이스 `mp`)에 맞춰 옮깁니다. 스타일이 다른 코드가 섞이면 유지보수 비용이 계속 들기 때문입니다.

### 분류

모든 코드는 아래 네 분류 중 하나에 속합니다. 번호가 작을수록 기반에 가깝습니다. **의존은 같은 번호이거나 더 작은 번호 쪽으로만** 향합니다. 예를 들어 `Object`는 `UI`를 include하지 않습니다.

| 번호. 분류 | 내용 | 예 |
|---|---|---|
| `0.Util` | 어디서나 쓰는 작은 도구. 다른 분류에 의존하지 않음 | RAII 가드, 픽셀 유틸리티, 예외 타입, 로그 |
| `1.System` | 객체를 만들고, 묶고, 실행하는 관리자 | 치트 명령 시스템, 실행 취소 기록, 파일 입출력, 필터 팩토리와 파이프라인 |
| `2.Object` | 시스템이 다루는 대상 | 캔버스 문서(픽셀 버퍼), 그리기 도구, 이미지 필터 |
| `3.UI` | MFC 창과 대화 상자 | 프로젝트 기반 클래스, 메인 대화 상자, 캔버스 뷰, 필터 대화 상자 |

각 분류 아래에는 기능이나 클래스 묶음 단위로 하위 분류를 둡니다: `2.Object\Filter\Grayscale`, `1.System\Command`.

### 실제 폴더: 헤더는 Public, cpp는 Private

```
MyPaint/
├─ pch.h, pch.cpp, framework.h, targetver.h, Resource.h, MyPaint.rc   ← 프로젝트 공통 파일은 루트
├─ Public/
│   ├─ Util/...
│   ├─ System/Command/CommandRegistry.h
│   ├─ Object/Filter/Grayscale/FilterGrayscale.h
│   └─ UI/...
└─ Private/
    ├─ Util/...
    ├─ System/Command/CommandRegistry.cpp
    ├─ Object/Filter/Grayscale/FilterGrayscale.cpp
    └─ UI/...
```

- **모든 `.h`는 `Public/`, 모든 `.cpp`는 `Private/`** 아래에 둡니다. 두 폴더의 하위 구조는 똑같이 맞춥니다.
- 실제 폴더 이름에는 번호를 붙이지 않습니다(`Util`, `System`, `Object`, `UI`). 번호는 include 경로를 길게 만들 뿐이라, 정렬이 필요한 Visual Studio 필터에만 씁니다.
- 프로젝트 공통 파일(`pch`, `framework.h`, `targetver.h`, `Resource.h`, `.rc`)은 MFC 마법사가 기대하는 위치인 프로젝트 루트에 그대로 둡니다.
- 포함 디렉터리에 `$(ProjectDir)Public`이 들어 있으므로, include는 `Public/` 아래 경로로 씁니다: `#include "System/Command/CommandRegistry.h"`.

### Visual Studio 필터 (`.vcxproj.filters`)

이전 ImageProcessor 프로젝트의 필터 규칙을 그대로 씁니다.

- 최상위 필터는 **번호가 붙은 분류 이름**입니다: `0.Util`, `1.System`, `2.Object`, `3.UI`. 번호가 있어서 솔루션 탐색기에서 기반 → 상위 순서로 정렬됩니다.
- 하위 필터는 실제 폴더의 하위 경로와 같은 이름을 씁니다: `2.Object\Filter\Grayscale`.
- **같은 클래스의 `.h`와 `.cpp`는 같은 필터**에 둡니다. 실제 폴더는 Public과 Private으로 나뉘어 있어도, 솔루션 탐색기에서는 한곳에서 함께 열 수 있게 하기 위해서입니다.
- 프로젝트 공통 파일(`pch`, `framework.h`, `targetver.h`, `Resource.h`)과 진입점(`MyPaint.h/.cpp`)은 필터 없이 루트에 둡니다.
- 리소스 파일(`.rc`, `.rc2`, 아이콘)은 `Resource` 필터에 둡니다.
- 파일을 추가하거나 옮길 때는 `.vcxproj`와 `.vcxproj.filters`를 함께 고칩니다. 필터에 속하지 않은 파일이 남지 않게 합니다.

## 3. 서식

- 들여쓰기는 공백 4칸입니다. 탭은 쓰지 않습니다. 세부 설정은 저장소 루트의 `.editorconfig`를 따릅니다.
- 중괄호는 함수, 클래스, 제어문 모두 다음 줄에 둡니다(Allman). 제공된 패키지 코드와 같은 방식입니다.
- 한 줄 120자를 넘기지 않습니다.
- 소스 파일은 UTF-8로 저장합니다. 프로젝트가 `/utf-8`로 컴파일하기 때문입니다.

## 4. 헤더와 cpp

- 헤더는 `#pragma once`로 시작합니다.
- 모든 cpp의 첫 include는 `#include "pch.h"`입니다.
- include 순서: `pch.h` → 이 cpp의 짝 헤더 → 프로젝트 헤더 → 표준 라이브러리 헤더. 그룹 사이에 빈 줄을 둡니다.
- 헤더에서 `using namespace`를 쓰지 않습니다.
- 헤더에는 필요한 최소한만 include하고, 포인터나 참조로만 쓰는 타입은 전방 선언합니다.
- cpp에서 `DEBUG_NEW`를 쓰는 블록(`#define new DEBUG_NEW`)은 include 바로 다음에 둡니다. 메모리 누수 위치를 추적하기 위해서입니다.

## 5. 클래스 작성

- 재정의에는 `override`를 붙이고 `virtual`은 다시 쓰지 않습니다. 더 이상 재정의하면 안 되는 클래스에는 `final`을 붙입니다.
- 인자가 하나인 생성자는 `explicit`입니다.
- 멤버 변수는 선언하는 자리에서 초기화합니다: `int m_zoom = 1;`
- 복사와 이동은 의도를 드러냅니다. 기본으로 충분하면 `= default`, 금지하려면 `= delete`. 창 클래스와 GDI 자원을 가진 클래스는 복사를 금지합니다.
- 상태를 바꾸지 않는 메서드는 `const`입니다.
- 반환값을 무시하면 안 되는 함수에는 `[[nodiscard]]`를 붙입니다.
- 형 변환은 `static_cast`, `reinterpret_cast`만 씁니다. C 스타일 캐스트는 쓰지 않습니다. MFC 매크로 내부는 예외입니다.
- 매직 넘버는 이름 있는 상수로 바꿉니다.

### 선언 순서

```cpp
class CCanvasView : public CWndBase
{
public:
    // 생성, 소멸
    // 공개 메서드
protected:
    // MFC 재정의 (OnCreate 등 가상 함수)
    // 메시지 핸들러 (afx_msg)
    DECLARE_MESSAGE_MAP()
private:
    // 비공개 메서드
    // 멤버 변수
};
```

### 메시지 맵

- 핸들러 선언 순서와 메시지 맵 항목 순서를 같게 둡니다.
- 메시지 핸들러는 짧게 유지합니다. 입력을 해석해서 로직 클래스의 메서드를 부르는 일만 합니다.
- 클래스 마법사가 만든 기반 클래스 호출(`CDialog::OnSize(...)`)은 지우지 않습니다.

## 6. 메모리와 자원 관리

MFC에는 가비지 컬렉션이 없습니다. MFC가 따로 권장하는 스마트 포인터도 없어서, 자원 종류에 따라 아래처럼 나눠 씁니다.

| 자원 | 관리 방법 |
|---|---|
| GDI 객체 (펜, 브러시, 비트맵, 폰트) | MFC 래퍼(`CPen`, `CBrush`, `CBitmap`, `CFont`)를 지역 변수나 멤버로 둡니다. 소멸자가 `DeleteObject`를 부릅니다. |
| DC | `CPaintDC`, `CClientDC`를 지역 변수로 둡니다. 메모리 DC는 `CDC` 멤버나 지역 변수로 둡니다. |
| DC에 선택한 객체 | 직접 만든 RAII 가드로 원래 객체를 복원합니다(아래 참고). |
| `CreateDIBSection`으로 만든 `HBITMAP` | 만들자마자 `CBitmap::Attach`로 넘겨 소유권을 래퍼에 둡니다. |
| 자식 창 (캔버스 뷰, 컨트롤) | 부모 클래스의 **멤버 객체**로 둡니다. 부모와 수명이 같아 `new`가 필요 없습니다. |
| 모달 대화 상자 | 지역 변수로 만들고 `DoModal()`을 부릅니다. |
| 직접 만든 객체 (도구, 명령, 필터) | `std::unique_ptr`로 소유합니다. 다른 곳에서는 원시 포인터나 참조로 **관찰만** 합니다. |
| 픽셀 버퍼, 목록 | `std::vector`, `std::deque` 등 표준 컨테이너. MFC 컬렉션(`CArray`, `CList`)은 쓰지 않습니다. |
| 마우스 캡처 | `SetCapture`와 `ReleaseCapture`를 짝지어 부르고, `WM_CAPTURECHANGED`에서 상태를 정리합니다. |

### 직접 만드는 RAII 가드

MFC에 없는 것만 작게 만듭니다. 범용 스마트 포인터는 만들지 않습니다.

```cpp
// DC에 GDI 객체를 선택하고, 범위를 벗어나면 원래 객체로 되돌린다.
class SelectObjectGuard final
{
public:
    SelectObjectGuard(CDC& dc, CGdiObject& object)
        : m_dc(dc), m_old(dc.SelectObject(&object)) {}
    ~SelectObjectGuard() { if (m_old) { m_dc.SelectObject(m_old); } }
    SelectObjectGuard(const SelectObjectGuard&) = delete;
    SelectObjectGuard& operator=(const SelectObjectGuard&) = delete;
private:
    CDC& m_dc;
    CGdiObject* m_old;
};
```

### 금지

- `new`, `delete`를 직접 쓰지 않습니다. `std::make_unique`를 씁니다. 예외: MFC가 `delete this`로 스스로 지우는 모덜리스 창(`PostNcDestroy` 재정의). 이 창은 `unique_ptr`로 감싸면 두 번 삭제되므로 감싸지 않습니다.
- `GetDlgItem`, `CWnd::FromHandle`이 돌려주는 포인터를 저장하거나 `delete`하지 않습니다. MFC가 관리하는 임시 객체라 유휴 시간에 지워질 수 있습니다.
- DC에 선택된 상태의 GDI 객체를 소멸시키지 않습니다. 삭제가 실패해 누수가 됩니다.

## 7. 오류 처리

- **프로그래머 실수**(호출 순서 위반, 불가능한 상태)는 `ASSERT`로 잡습니다. 부수 효과가 있는 호출을 검사할 때는 `VERIFY`를 씁니다. `ASSERT`의 식은 Release 빌드에서 사라지기 때문입니다.
- **잘못된 입력**(범위를 벗어난 좌표, 잘못된 명령 인자, 읽을 수 없는 파일)은 `Core`, `Imaging`, `Command`에서 표준 예외(`std::invalid_argument`, `std::out_of_range`, `std::runtime_error`)로 알립니다.
- **예외는 메시지 핸들러 밖으로 나가면 안 됩니다.** MFC는 메시지 처리 중 `CException`만 잡고, 표준 예외는 창 프로시저를 뚫고 나가 프로그램이 종료됩니다. 그래서 사용자 동작의 진입점(메시지 핸들러, 명령 실행기)에서 `try/catch`로 받아, 사용자에게 알리고 로그를 남깁니다.
- 실패 가능한 Win32/MFC 호출(`CreateDIBSection`, `CImage::Save` 등)은 반환값을 확인합니다.

## 8. 그리기 규칙

- 화면에 직접 그리지 않습니다. 캔버스 비트맵에 그리고, `OnPaint`에서 메모리 DC를 거쳐 한 번에 복사합니다.
- `OnEraseBkgnd`는 `TRUE`를 돌려 배경 지우기를 막습니다. 다시 그리기 요청은 `Invalidate(FALSE)`나 `InvalidateRect(&rect, FALSE)`를 씁니다.
- 픽셀을 훑는 작업은 `GetPixel`/`SetPixel` 대신 DIB 메모리를 직접 다룹니다.
- 이미지 좌표와 화면 좌표는 변수 이름으로 구분합니다: `imagePoint`, `screenPoint`. 변환은 좌표 변환 클래스 한 곳에서만 합니다.

## 9. 주석

- 주석은 한국어로 씁니다.
- **무엇을 하는지보다 왜 그렇게 하는지**를 씁니다. 코드만 봐도 알 수 있는 내용은 쓰지 않습니다.
- 공개 클래스와 공개 메서드에는 헤더에 한두 줄 설명을 둡니다. 예외를 던지면 그 조건도 적습니다.
- 임시 코드에는 `// TODO(태그): 내용` 형식으로 남깁니다. 태그는 개발 컨텍스트의 태그와 같은 것을 씁니다.

## 10. 빌드

- 경고 수준 4(`/W4`)를 유지하고 **경고를 오류로 취급**(`/WX`)합니다. 경고를 끌 때는 해당 줄에만 `#pragma warning(suppress: 번호)`로 끄고 이유를 주석으로 남깁니다.
- 외부 라이브러리는 쓰지 않습니다. C++ 표준 라이브러리, MFC, Windows SDK만 씁니다.
- 커밋하기 전에 Debug와 Release x64를 모두 빌드합니다.

## 11. 커밋

- 제목은 영어 명령형 한 줄로 씁니다(50자 안팎): `Add canvas view with double buffering`.
- 본문에는 무엇을 왜 바꿨는지 씁니다.
- 커밋 하나에는 논리적 변경 하나만 담습니다.
