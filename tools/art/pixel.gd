extends RefCounted
## 도트 그림 그리기 도구(개발용). 이미지(Image)에 점·사각형·선·디더링 그라데이션 등을 그린다.
## tools/art/make_world1.gd가 사용한다. 게임 실행 중에는 쓰지 않는다.

const BAYER := [
	0.0 / 16.0, 8.0 / 16.0, 2.0 / 16.0, 10.0 / 16.0,
	12.0 / 16.0, 4.0 / 16.0, 14.0 / 16.0, 6.0 / 16.0,
	3.0 / 16.0, 11.0 / 16.0, 1.0 / 16.0, 9.0 / 16.0,
	15.0 / 16.0, 7.0 / 16.0, 13.0 / 16.0, 5.0 / 16.0,
]


static func new_image(w: int, h: int, fill: Color = Color(0, 0, 0, 0)) -> Image:
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(fill)
	return img


static func c(r: int, g: int, b: int, a: int = 255) -> Color:
	return Color8(r, g, b, a)


static func shade(col: Color, f: float) -> Color:
	## f > 1 이면 밝게, < 1 이면 어둡게
	if f >= 1.0:
		return col.lerp(Color(1, 1, 1, col.a), clampf(f - 1.0, 0.0, 1.0))
	return Color(col.r * f, col.g * f, col.b * f, col.a)


static func bayer(x: int, y: int) -> float:
	return BAYER[(y & 3) * 4 + (x & 3)]


## 정수 좌표에서 0~1 값을 돌려주는 해시 잡음 (같은 좌표·씨앗이면 항상 같은 값)
static func noise(x: int, y: int, seed_value: int = 0) -> float:
	var n := (x * 374761393 + y * 668265263 + seed_value * 2147483647) & 0x7fffffff
	n = ((n ^ (n >> 13)) * 1274126177) & 0x7fffffff
	return float((n ^ (n >> 16)) & 0xffff) / 65535.0


## 부드러운 잡음(값 잡음): 격자 cell 크기마다 잡음을 놓고 사이를 이어 준다.
static func smooth_noise(x: float, y: float, cell: float, seed_value: int = 0) -> float:
	var fx := x / cell
	var fy := y / cell
	var x0 := int(floor(fx))
	var y0 := int(floor(fy))
	var tx := fx - x0
	var ty := fy - y0
	tx = tx * tx * (3.0 - 2.0 * tx)
	ty = ty * ty * (3.0 - 2.0 * ty)
	var a := noise(x0, y0, seed_value)
	var b := noise(x0 + 1, y0, seed_value)
	var cc := noise(x0, y0 + 1, seed_value)
	var d := noise(x0 + 1, y0 + 1, seed_value)
	return lerpf(lerpf(a, b, tx), lerpf(cc, d, tx), ty)


static func px(img: Image, x: int, y: int, col: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, col)


static func rect(img: Image, x: int, y: int, w: int, h: int, col: Color) -> void:
	for yy in range(maxi(y, 0), mini(y + h, img.get_height())):
		for xx in range(maxi(x, 0), mini(x + w, img.get_width())):
			img.set_pixel(xx, yy, col)


## 불투명도 a(0~1)로 섞어 칠한다.
static func blend_px(img: Image, x: int, y: int, col: Color, a: float) -> void:
	if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
		return
	var old := img.get_pixel(x, y)
	img.set_pixel(x, y, Color(lerpf(old.r, col.r, a), lerpf(old.g, col.g, a), lerpf(old.b, col.b, a), maxf(old.a, col.a * a if old.a < 1.0 else 1.0)))


## 디더링으로 섞어 칠한다(도트 느낌): a가 임계값보다 크면 칠함.
static func dither_px(img: Image, x: int, y: int, col: Color, a: float) -> void:
	if a > bayer(x, y):
		px(img, x, y, col)


static func rect_dither(img: Image, x: int, y: int, w: int, h: int, col: Color, a: float) -> void:
	for yy in range(y, y + h):
		for xx in range(x, x + w):
			dither_px(img, xx, yy, col, a)


static func hline(img: Image, x: int, y: int, w: int, col: Color) -> void:
	rect(img, x, y, w, 1, col)


static func vline(img: Image, x: int, y: int, h: int, col: Color) -> void:
	rect(img, x, y, 1, h, col)


static func line(img: Image, x0: int, y0: int, x1: int, y1: int, col: Color) -> void:
	var dx := absi(x1 - x0)
	var dy := -absi(y1 - y0)
	var sx := 1 if x0 < x1 else -1
	var sy := 1 if y0 < y1 else -1
	var err := dx + dy
	while true:
		px(img, x0, y0, col)
		if x0 == x1 and y0 == y1:
			break
		var e2 := 2 * err
		if e2 >= dy:
			err += dy
			x0 += sx
		if e2 <= dx:
			err += dx
			y0 += sy


static func disc(img: Image, cx: int, cy: int, r: int, col: Color) -> void:
	for yy in range(cy - r, cy + r + 1):
		for xx in range(cx - r, cx + r + 1):
			if (xx - cx) * (xx - cx) + (yy - cy) * (yy - cy) <= r * r:
				px(img, xx, yy, col)


## 위에서 아래로 색 띠(ramp)를 디더링하며 칠한다. t는 0(위)~1(아래).
static func vertical_ramp(img: Image, ramp: Array, y0: int, y1: int) -> void:
	for y in range(y0, y1):
		var t := float(y - y0) / float(maxi(y1 - y0 - 1, 1))
		for x in img.get_width():
			img.set_pixel(x, y, ramp_color(ramp, t, x, y))


static func ramp_color(ramp: Array, t: float, x: int, y: int) -> Color:
	t = clampf(t, 0.0, 1.0)
	var p := t * float(ramp.size() - 1)
	var i := mini(int(floor(p)), ramp.size() - 2)
	var f := p - float(i)
	return ramp[i + 1] if f > bayer(x, y) else ramp[i]


## 이미지 src를 dst의 (x, y)에 겹쳐 그린다(투명한 곳은 건너뜀).
static func blit(dst: Image, src: Image, x: int, y: int) -> void:
	for yy in src.get_height():
		for xx in src.get_width():
			var col := src.get_pixel(xx, yy)
			if col.a > 0.0:
				px(dst, x + xx, y + yy, col)


## 이미지 안의 불투명한 부분을 col 색으로 한 겹 둘러싼다(캐릭터 외곽선).
static func outline(img: Image, col: Color) -> Image:
	var out := new_image(img.get_width() + 2, img.get_height() + 2)
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a > 0.0:
				for d in [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]:
					px(out, x + 1 + d.x, y + 1 + d.y, col)
	blit(out, img, 1, 1)
	return out


## 좌우를 뒤집는다.
static func flip_x(img: Image) -> Image:
	var out := img.duplicate()
	out.flip_x()
	return out


## 글자 그림 문자열(행 배열)을 이미지로 만든다. pal: 글자 -> Color. '.'는 투명.
static func from_rows(rows: Array, pal: Dictionary) -> Image:
	var h := rows.size()
	var w := String(rows[0]).length()
	var img := new_image(w, h)
	for y in h:
		var row: String = rows[y]
		assert(row.length() == w, "행 길이가 다릅니다: %d행 (%d != %d)" % [y, row.length(), w])
		for x in w:
			var ch := row[x]
			if ch != "." and pal.has(ch):
				img.set_pixel(x, y, pal[ch])
	return img


## 흠집·얼룩: 영역 안에 잡음으로 어두운(또는 밝은) 얼룩을 디더링으로 얹는다.
static func stain(img: Image, x: int, y: int, w: int, h: int, col: Color, amount: float, cell: float, seed_value: int) -> void:
	for yy in range(y, y + h):
		for xx in range(x, x + w):
			var n := smooth_noise(float(xx), float(yy), cell, seed_value)
			if n > 1.0 - amount:
				var a := (n - (1.0 - amount)) / amount
				dither_px(img, xx, yy, col, a * 0.9)
