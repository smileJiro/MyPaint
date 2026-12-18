# canvas/pixel-format

- [채택] 캔버스는 24비트 BGR DIB. 고전 그림판과 같고 이식할 필터 모듈의 ImageBuffer와 형식이 맞는다
- [폐기] 알파 채널(32비트)과 투명 PNG 저장. Windows 11 그림판의 투명도는 레이어에 딸린 기능이라 범위 밖이다. 투명 PNG는 흰 배경에 합성해서 불러온다
