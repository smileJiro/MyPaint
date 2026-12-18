# structure/folders

- [채택] 헤더는 `MyPaint/Public/`, cpp는 `MyPaint/Private/` 아래 같은 하위 경로에 둔다. 코드를 재사용할 때 외부에 공개할 인터페이스인지 아닌지 구분하려는 것이고, 작성자가 예전부터 지켜 온 습관이다
- [채택] 분류는 `0.Util` → `1.System` → `2.Object` → `3.UI` 네 개이고 의존은 같거나 작은 번호 쪽으로만 향한다
