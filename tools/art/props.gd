extends RefCounted
## 인물(NPC), 경비 로봇, 장치(레버·문·승강기·귀환 단말·조사 표시)의 도트 그림.

const P := preload("res://tools/art/pixel.gd")
const Chars := preload("res://tools/art/characters.gd")


static func _box(img: Image, x: int, y: int, w: int, h: int, base: Color) -> void:
	P.rect(img, x, y, w, h, base)
	P.vline(img, x, y, h, P.shade(base, 1.2))
	P.vline(img, x + w - 1, y, h, P.shade(base, 0.74))
	P.hline(img, x, y + h - 1, w, P.shade(base, 0.7))
	P.hline(img, x, y, w, P.shade(base, 1.25))


## 노인 생존자: 흰 머리, 갈색 담요, 지팡이
static func elder() -> Image:
	var pal := {
		"h": P.c(222, 222, 226), "s": P.c(222, 186, 154), "v": P.c(52, 44, 44),
		"o": P.c(150, 112, 74), "c": P.c(104, 88, 72), "b": P.c(70, 60, 50),
		"k": P.c(190, 170, 110), "p": P.c(72, 66, 62),
	}
	var rows: Array = Chars.BODY.duplicate()
	rows.append_array(Chars.LEGS["stand"])
	var img := P.from_rows(rows, pal)
	P.vline(img, 14, 12, 12, P.c(110, 78, 50))       # 지팡이
	P.hline(img, 13, 11, 3, P.c(110, 78, 50))
	P.rect(img, 6, 6, 3, 2, P.c(210, 210, 214))      # 수염
	return P.outline(img, P.c(18, 20, 28)).get_region(Rect2i(1, 1, 16, 24))


## 간호사: 하늘색 제복, 흰 모자, 마스크
static func nurse() -> Image:
	var pal := {
		"h": P.c(96, 66, 58), "s": P.c(236, 206, 184), "v": P.c(40, 36, 44),
		"o": P.c(244, 246, 244), "c": P.c(150, 198, 214), "b": P.c(108, 150, 168),
		"k": P.c(244, 246, 244), "p": P.c(124, 164, 180),
	}
	var rows: Array = Chars.BODY.duplicate()
	rows.append_array(Chars.LEGS["stand"])
	var img := P.from_rows(rows, pal)
	P.rect(img, 5, 1, 7, 2, P.c(246, 248, 246))      # 간호 모자
	P.px(img, 8, 1, P.c(200, 60, 60))
	P.rect(img, 8, 5, 3, 1, P.c(230, 236, 238))      # 마스크
	return P.outline(img, P.c(18, 20, 28)).get_region(Rect2i(1, 1, 16, 24))


## 경비 로봇 (24x26): 둥근 머리에 붉은 눈 하나, 캐터필러
static func robot() -> Image:
	var img := P.new_image(24, 26)
	var steel := P.c(124, 132, 138)
	_box(img, 3, 8, 18, 11, steel)                              # 몸통
	P.rect(img, 6, 11, 5, 4, P.c(58, 64, 70))                   # 패널
	P.rect(img, 13, 11, 5, 2, P.c(190, 60, 52))                 # 경고등
	P.rect(img, 13, 14, 5, 1, P.c(230, 200, 80))
	_box(img, 5, 1, 14, 8, P.c(146, 154, 158))                  # 머리
	P.rect(img, 7, 3, 10, 4, P.c(30, 34, 38))
	P.rect(img, 11, 3, 4, 4, P.c(226, 60, 50))                  # 눈
	P.px(img, 12, 4, P.c(255, 200, 190))
	P.vline(img, 17, 0, 2, P.c(70, 74, 80))                     # 안테나
	P.px(img, 17, 0, P.c(226, 60, 50))
	_box(img, 1, 19, 22, 6, P.c(54, 58, 64))                    # 캐터필러
	for x in range(3, 22, 4):
		P.px(img, x, 22, P.c(124, 130, 134))
	P.stain(img, 3, 8, 18, 11, P.c(130, 84, 48), 0.35, 4.0, 180)
	return P.outline(img, P.c(18, 20, 28))


## 레버 시트 (두 칸 가로, 각 18x26): 왼쪽 = 내려감(꺼짐), 오른쪽 = 올림(켜짐)
static func lever_sheet() -> Image:
	var img := P.new_image(36, 26)
	for i in 2:
		var ox := i * 18
		_box(img, ox + 2, 18, 14, 7, P.c(86, 90, 98))                 # 받침
		_box(img, ox + 5, 12, 8, 7, P.c(110, 116, 124))               # 몸체
		P.rect(img, ox + 7, 14, 4, 2, P.c(30, 32, 36))                # 홈
		var on := i == 1
		var col := P.c(96, 220, 128) if on else P.c(224, 84, 70)
		if on:
			P.line(img, ox + 9, 14, ox + 9, 3, P.c(170, 176, 182))
			P.line(img, ox + 10, 14, ox + 10, 3, P.c(120, 126, 132))
			P.disc(img, ox + 9, 3, 2, col)
		else:
			P.line(img, ox + 9, 14, ox + 4, 10, P.c(170, 176, 182))
			P.line(img, ox + 9, 15, ox + 4, 11, P.c(120, 126, 132))
			P.disc(img, ox + 4, 10, 2, col)
		P.px(img, ox + 3, 21, col)                                    # 표시등
		P.px(img, ox + 14, 21, col)
	return img


## 문 칸 시트 (16x16 두 칸): 닫힘(금속판 + 경고줄), 열림(문틀만)
static func door_tiles() -> Image:
	var img := P.new_image(32, 16)
	_box(img, 0, 0, 16, 16, P.c(104, 108, 116))
	for k in range(0, 16, 6):
		P.line(img, k, 15, k + 7, 8, P.c(220, 180, 56))              # 경고 사선
	P.rect(img, 2, 3, 12, 3, P.c(60, 64, 72))
	P.rect(img, 4, 4, 2, 1, P.c(224, 84, 70))
	P.px(img, 11, 4, P.c(224, 84, 70))
	# 열림: 가장자리 틀만, 안쪽은 어둡고 투명하게
	P.rect(img, 16, 0, 2, 16, P.c(88, 92, 100))
	P.rect(img, 30, 0, 2, 16, P.c(88, 92, 100))
	P.rect(img, 18, 0, 12, 16, P.c(20, 24, 30, 90))
	return img


## 승강기 발판 (16x6, 반복해서 쓴다)
static func lift_tile() -> Image:
	var img := P.new_image(16, 6)
	_box(img, 0, 0, 16, 6, P.c(122, 108, 80))
	P.rect(img, 3, 2, 2, 2, P.c(54, 48, 38))
	P.rect(img, 11, 2, 2, 2, P.c(54, 48, 38))
	return img


## 귀환 단말 (20x32): 꺼진 선로 같은 기계, 푸른 화면
static func terminal() -> Image:
	var img := P.new_image(20, 32)
	_box(img, 2, 4, 16, 26, P.c(88, 96, 108))
	P.rect(img, 4, 7, 12, 10, P.c(20, 30, 40))
	P.rect(img, 5, 8, 10, 8, P.c(70, 200, 224))
	P.hline(img, 6, 10, 6, P.c(200, 246, 252))
	P.hline(img, 6, 13, 8, P.c(130, 220, 236))
	P.rect(img, 5, 20, 4, 3, P.c(226, 84, 70))
	P.rect(img, 11, 20, 4, 3, P.c(96, 220, 128))
	P.rect(img, 4, 26, 12, 2, P.c(50, 54, 62))
	P.rect(img, 0, 30, 20, 2, P.c(54, 58, 66))
	return img


## 조사 표시 (두 칸 12x14): 금색 느낌표 / 회색 확인 표시
static func marker_sheet() -> Image:
	var img := P.new_image(24, 14)
	var pal := {"y": P.c(250, 208, 84), "d": P.c(188, 140, 40), "w": P.c(255, 246, 200)}
	var mark := [
		"....yyyy....",
		"...yywwyy...",
		"..yyywwyyy..",
		"..yyywwyyy..",
		"...yywwyy...",
		"...yywwyy...",
		"....yyyy....",
		".....yy.....",
		"....yyyy....",
		"...yyyyyy...",
		"....dddd....",
		".....dd.....",
		"............",
		"............",
	]
	P.blit(img, P.from_rows(mark, pal), 0, 0)
	var gray := {"y": P.c(120, 126, 130), "d": P.c(84, 90, 94), "w": P.c(160, 166, 168)}
	P.blit(img, P.from_rows(mark, gray), 12, 0)
	return img
