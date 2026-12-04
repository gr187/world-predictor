extends RefCounted
## 대화·전투에 나오는 얼굴 초상(96x96, 애니메이션풍 도트). 주인공: 검은 머리, 창백한 피부, 검은 정장과 넥타이.
## 표정: neutral / surprised / serious / smile

const P := preload("res://tools/art/pixel.gd")
const S := 96

const SKIN := Color8(232, 240, 234)
const SKIN_SH := Color8(206, 190, 208)
const SKIN_PINK := Color8(238, 176, 196)
const HAIR := Color8(18, 16, 24)
const HAIR_HI := Color8(58, 52, 74)
const SUIT := Color8(22, 22, 30)
const SUIT_HI := Color8(54, 54, 70)
const SHIRT := Color8(236, 238, 234)
const SHIRT_SH := Color8(184, 188, 190)
const TIE := Color8(34, 32, 42)
const TIE_HI := Color8(90, 88, 104)


static func poly(img: Image, pts: Array, col: Color) -> void:
	var minx := 9999
	var maxx := -9999
	var miny := 9999
	var maxy := -9999
	for p in pts:
		minx = mini(minx, int(p.x))
		maxx = maxi(maxx, int(p.x))
		miny = mini(miny, int(p.y))
		maxy = maxi(maxy, int(p.y))
	for y in range(miny, maxy + 1):
		for x in range(minx, maxx + 1):
			if _inside(pts, float(x) + 0.5, float(y) + 0.5):
				P.px(img, x, y, col)


static func _inside(pts: Array, x: float, y: float) -> bool:
	var c := false
	var j := pts.size() - 1
	for i in pts.size():
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[j]
		if (a.y > y) != (b.y > y) and x < (b.x - a.x) * (y - a.y) / (b.y - a.y) + a.x:
			c = not c
		j = i
	return c


static func ellipse(img: Image, cx: float, cy: float, rx: float, ry: float, col: Color) -> void:
	for y in range(int(cy - ry) - 1, int(cy + ry) + 2):
		for x in range(int(cx - rx) - 1, int(cx + rx) + 2):
			var dx := (float(x) + 0.5 - cx) / rx
			var dy := (float(y) + 0.5 - cy) / ry
			if dx * dx + dy * dy <= 1.0:
				P.px(img, x, y, col)


static func _v(arr: Array) -> Array:
	var out: Array = []
	for i in range(0, arr.size(), 2):
		out.append(Vector2(arr[i], arr[i + 1]))
	return out


static func _eye(img: Image, cx: int, cy: int, mirror: bool, expr: String) -> void:
	var m := -1 if mirror else 1
	var open := 1.0
	if expr == "surprised":
		open = 1.25
	elif expr == "serious":
		open = 0.8
	var ry := 4.2 * open
	ellipse(img, cx, cy, 7.5, ry + 1.4, Color8(244, 244, 248))
	ellipse(img, cx, cy + 0.5, 4.2, ry + 0.6, Color8(44, 34, 58))
	ellipse(img, cx, cy + 2.0, 3.2, 2.0, Color8(112, 86, 140))
	P.rect(img, cx - 1, cy - 1, 2, 2, Color8(14, 10, 20))
	P.rect(img, cx + 1 * m - 1, cy - 2, 2, 2, Color8(250, 250, 255))
	P.px(img, cx - 2 * m, cy + 2, Color8(226, 210, 244))
	# 윗 속눈썹(두껍게, 바깥으로 삐침)
	for dx in range(-8, 8):
		var yy := cy - int(ry) - 1 - (1 if absi(dx) < 4 else 0)
		P.px(img, cx + dx, yy, HAIR)
		P.px(img, cx + dx, yy + 1, HAIR)
	P.px(img, cx + 8 * m, cy - int(ry), HAIR)
	P.px(img, cx + 9 * m, cy - int(ry) - 1, HAIR)
	for dx in range(-5, 6):
		P.px(img, cx + dx, cy + int(ry) + 2, SKIN_PINK)
	if expr == "serious":
		for dx in range(-8, 8):
			P.px(img, cx + dx, cy - int(ry) - 2, HAIR)


static func _is_skin(img: Image, x: int, y: int) -> bool:
	var c := img.get_pixel(x, y)
	return c.a > 0.0 and c.r > 0.85 and c.g > 0.88


static func figure(expr: String = "neutral") -> Image:
	var img := P.new_image(S, S)

	# --- 몸: 정장 어깨
	poly(img, _v([2, 96, 4, 80, 20, 72, 36, 66, 60, 66, 76, 72, 92, 80, 94, 96]), SUIT)
	P.line(img, 4, 80, 20, 72, SUIT_HI)
	P.line(img, 20, 72, 36, 66, SUIT_HI)
	P.line(img, 92, 80, 76, 72, SUIT_HI)
	P.line(img, 76, 72, 60, 66, SUIT_HI)
	P.line(img, 14, 80, 18, 95, SUIT_HI)
	P.line(img, 82, 80, 78, 95, SUIT_HI)
	# --- 셔츠, 깃, 넥타이
	poly(img, _v([36, 66, 48, 80, 60, 66, 62, 96, 34, 96]), SHIRT)
	poly(img, _v([36, 66, 46, 74, 41, 82, 33, 72]), SHIRT_SH)
	poly(img, _v([60, 66, 50, 74, 55, 82, 63, 72]), SHIRT_SH)
	P.line(img, 36, 66, 41, 82, SUIT_HI)
	P.line(img, 60, 66, 55, 82, SUIT_HI)
	poly(img, _v([45, 74, 51, 74, 52, 80, 44, 80]), TIE)
	poly(img, _v([44, 80, 52, 80, 54, 96, 42, 96]), TIE)
	P.line(img, 48, 81, 48, 95, TIE_HI)
	# --- 목
	var neck := _v([41, 54, 55, 54, 56, 70, 48, 78, 40, 70])
	poly(img, neck, SKIN)
	for y in range(58, 72):
		for x in range(40, 57):
			if P.bayer(x, y) < 0.55 and _inside(neck, float(x), float(y)):
				P.px(img, x, y, SKIN_SH if (y + x) % 3 != 0 else SKIN_PINK)

	# --- 뒷머리
	poly(img, _v([21, 44, 22, 24, 30, 11, 44, 5, 58, 5, 70, 11, 76, 24, 76, 44, 72, 58, 66, 52, 30, 52, 24, 58]), HAIR)
	# --- 얼굴
	poly(img, _v([27, 28, 69, 28, 70, 42, 67, 54, 60, 62, 48, 66, 36, 62, 29, 54, 26, 42]), SKIN)
	# --- 눈, 코, 입, 볼
	_eye(img, 37, 46, false, expr)
	_eye(img, 59, 46, true, expr)
	P.px(img, 48, 54, SKIN_SH)
	P.px(img, 47, 55, SKIN_SH)
	var mouth_col := Color8(214, 112, 130)
	match expr:
		"surprised":
			ellipse(img, 48, 60, 2.2, 2.4, Color8(160, 70, 90))
		"smile":
			P.hline(img, 44, 59, 8, mouth_col)
			P.px(img, 43, 58, mouth_col)
			P.px(img, 52, 58, mouth_col)
		"serious":
			P.hline(img, 45, 60, 6, Color8(176, 110, 130))
		_:
			P.hline(img, 45, 59, 6, mouth_col)
			P.hline(img, 46, 60, 4, Color8(240, 190, 200))
	for dy in range(-3, 4):
		for dx in range(-6, 7):
			if absf(float(dx)) / 6.0 + absf(float(dy)) / 3.0 < 1.0 and P.bayer(dx + 20, dy + 20) < 0.7:
				P.px(img, 32 + dx, 53 + dy, SKIN_PINK)
				P.px(img, 64 + dx, 53 + dy, SKIN_PINK)
	for x in range(34, 63):
		var y := 62 - int(absf(float(x) - 48.0) * 0.45)
		if P.bayer(x, y) < 0.8:
			P.px(img, x, y, SKIN_SH)

	# --- 앞머리: 가운데를 갈라 양옆으로 쓸어 내린다
	poly(img, _v([24, 24, 34, 12, 46, 8, 47, 22, 45, 33, 40, 36, 35, 34, 31, 38, 28, 36, 26, 38]), HAIR)
	poly(img, _v([72, 24, 62, 12, 50, 8, 49, 22, 52, 31, 57, 33, 62, 36, 66, 34, 69, 37, 71, 38]), HAIR)
	poly(img, _v([46, 8, 50, 8, 51, 18, 48, 28, 45, 18]), HAIR)
	# 앞머리 아래 이마의 분홍 그림자(디더링)
	var shadow := _v([34, 38, 46, 24, 50, 24, 62, 38])
	for y in range(26, 42):
		for x in range(38, 59):
			if _inside(shadow, float(x), float(y)) and _is_skin(img, x, y) and P.bayer(x, y) < 0.6:
				P.px(img, x, y, SKIN_PINK)
	# 옆머리
	poly(img, _v([24, 38, 28, 40, 28, 54, 29, 66, 26, 60, 23, 50]), HAIR)
	poly(img, _v([72, 38, 68, 40, 68, 54, 67, 66, 70, 60, 73, 50]), HAIR)
	# 삐친 머리카락
	P.line(img, 60, 8, 66, 3, HAIR)
	P.line(img, 61, 9, 67, 4, HAIR)
	P.line(img, 40, 7, 36, 3, HAIR)
	for x in range(32, 44):
		P.px(img, x, 18 - (x - 32) / 4, HAIR_HI)
	for x in range(54, 66):
		P.px(img, x, 17 + (x - 54) / 4, HAIR_HI)
	return img


static func sheet(scale: int) -> Image:
	var names := ["neutral", "surprised", "serious", "smile"]
	var img := P.new_image((S + 4) * 4 + 4, S + 8, Color8(172, 164, 168))
	for i in 4:
		P.blit(img, figure(names[i]), 4 + i * (S + 4), 4)
	img.resize(img.get_width() * scale, img.get_height() * scale, Image.INTERPOLATE_NEAREST)
	return img
