extends RefCounted
## 세계 1의 배경 그림(하늘, 먼 건물, 가까운 건물)을 낮·밤으로 그린다.
## 분위기: 뿌연 청회색 하늘과 안개 낀 건물(낮), 남색·청록 하늘과 오로라(밤). 태양 폭풍으로 정전된 도시.

const P := preload("res://tools/art/pixel.gd")

const W := 480
const H := 270
const BASE_Y := 200   ## 건물 밑면 높이(그림 안). 게임에서는 이 선이 지평선 근처에 오게 놓는다.


# ---------------------------------------------------------------- 하늘

static func sky(night: bool) -> Image:
	var img := P.new_image(W, H)
	if not night:
		var ramp := [P.c(120, 164, 184), P.c(146, 186, 200), P.c(172, 206, 214), P.c(196, 220, 224), P.c(214, 230, 228)]
		P.vertical_ramp(img, ramp, 0, 215)
		P.vertical_ramp(img, [ramp[4], ramp[4]], 215, H)
		# 태양 폭풍 때문에 하얗게 번진 해
		_halo(img, 352, 58, 52, P.c(236, 234, 204), 0.55)
		P.disc(img, 352, 58, 11, P.c(246, 244, 220))
		P.disc(img, 352, 58, 8, P.c(252, 250, 234))
		# 구름(납작한 도트 구름)
		_cloud(img, 22, 36, 74, 16, false)
		_cloud(img, 150, 66, 56, 11, false)
		_cloud(img, 262, 22, 62, 12, false)
		_cloud(img, 398, 92, 70, 13, false)
		_cloud(img, 60, 112, 48, 9, false)
	else:
		var ramp_n := [P.c(5, 8, 26), P.c(9, 18, 46), P.c(13, 30, 62), P.c(19, 46, 82), P.c(26, 62, 96)]
		P.vertical_ramp(img, ramp_n, 0, 215)
		P.vertical_ramp(img, [ramp_n[4], ramp_n[4]], 215, H)
		# 별(드문드문)
		for i in 70:
			var sx := int(P.noise(i, 3, 11) * W)
			var sy := int(P.noise(i, 7, 12) * 110)
			var bright := P.noise(i, 9, 13)
			P.px(img, sx, sy, P.c(150, 186, 210) if bright < 0.8 else P.c(214, 232, 240))
		# 오로라: 태양 폭풍의 흔적
		_aurora(img, 34, 16, 20, 1.3, P.c(132, 80, 178), P.c(40, 184, 160), 1.0)
		_aurora(img, 66, 12, 14, 3.1, P.c(48, 128, 180), P.c(48, 200, 150), 0.7)
	return img


static func _halo(img: Image, cx: int, cy: int, r: int, col: Color, strength: float) -> void:
	for y in range(cy - r, cy + r + 1):
		for x in range(cx - r, cx + r + 1):
			var d := sqrt(float((x - cx) * (x - cx) + (y - cy) * (y - cy)))
			if d < r:
				var a := pow(1.0 - d / float(r), 2.0) * strength
				if a > P.bayer(x, y):
					P.blend_px(img, x, y, col, 0.65)


## 납작한 도트 구름: 평평한 밑면, 위로 둥글게 솟음. 위쪽은 밝고 아래쪽은 살짝 어둡게.
static func _cloud(img: Image, x: int, y: int, w: int, h: int, _unused: bool) -> void:
	var light := P.c(238, 244, 242)
	var mid := P.c(220, 232, 232)
	var dark := P.c(192, 212, 216)
	for row in h:
		var t := float(row + 1) / float(h)
		var half := int(float(w) * 0.5 * pow(sin(t * PI * 0.5), 0.55))
		var ox := x + w / 2 - half
		var wob := int((P.noise(row, x, 5) - 0.5) * 6.0)
		var col := light if row < h / 3 else (mid if row < h * 2 / 3 else dark)
		P.rect(img, ox + wob, y + row, half * 2, 1, col)
	# 밑면은 평평하게 한 줄 더
	P.rect(img, x + 2, y + h, w - 4, 1, dark)


static func _aurora(img: Image, base_y: int, amp: int, thick: int, phase: float, col_top: Color, col_bottom: Color, strength: float) -> void:
	for x in W:
		var yc := base_y + int(sin(float(x) * 0.016 + phase) * float(amp) + sin(float(x) * 0.0057 + phase * 2.0) * float(amp) * 0.7)
		for dy in range(-thick, thick + 1):
			var t := absf(float(dy)) / float(thick)
			var a := (1.0 - t)
			a = a * a * strength
			var col := col_top.lerp(col_bottom, float(dy + thick) / float(2 * thick))
			if a > P.bayer(x, yc + dy):
				P.blend_px(img, x, yc + dy, col, 0.62)


# ---------------------------------------------------------------- 건물 실루엣 층

## 건물이 줄지어 선 층. 투명한 바탕에 그리며, 건물은 맨 아래(그림 끝)까지 이어진다.
## tone: face(앞면), shade(옆면), win(꺼진 창), lit(켜진 창), haze(안개색), haze_amount(0~1)
static func skyline(width: int, hmin: int, hmax: int, wmin: int, wmax: int, tone: Dictionary, seed_value: int) -> Image:
	var img := P.new_image(width, H)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var x := -rng.randi_range(0, 12)
	while x < width:
		var bw := rng.randi_range(wmin, wmax)
		# 낮은 건물이 더 많게(하늘이 보이도록) 높이를 한쪽으로 치우치게 뽑는다
		var bh := hmin + int(float(hmax - hmin) * pow(rng.randf(), 1.7))
		var top := BASE_Y - bh
		var vary := 0.94 + rng.randf() * 0.12
		var face: Color = P.shade(tone["face"], vary)
		var shade: Color = P.shade(tone["shade"], vary)
		# 몸통과 오른쪽 옆면
		P.rect(img, x, top, bw, H - top, face)
		P.rect(img, x + bw - maxi(bw / 7, 2), top, maxi(bw / 7, 2), H - top, shade)
		P.hline(img, x, top, bw, P.shade(face, 1.12))
		# 무너진 윗부분(모서리가 떨어져 나감)
		if rng.randf() < 0.45:
			var nw := rng.randi_range(bw / 5, bw / 3)
			var nh := rng.randi_range(5, 14)
			var nx := x + (0 if rng.randf() < 0.5 else bw - nw)
			P.rect(img, nx, top, nw, nh, Color(0, 0, 0, 0))
		# 옥상 설비: 실외기, 물탱크, 안테나
		var roll := rng.randf()
		if roll < 0.35:
			var ax := x + rng.randi_range(2, maxi(bw - 12, 3))
			P.rect(img, ax, top - 5, 9, 5, shade)
			P.rect(img, ax + 1, top - 4, 7, 1, P.shade(shade, 0.8))
		elif roll < 0.55:
			var tx := x + rng.randi_range(3, maxi(bw - 12, 4))
			P.rect(img, tx, top - 9, 8, 9, shade)
			P.rect(img, tx - 1, top - 10, 10, 2, P.shade(shade, 0.85))
			P.vline(img, tx + 1, top - 3, 3, P.shade(shade, 0.7))
			P.vline(img, tx + 6, top - 3, 3, P.shade(shade, 0.7))
		elif roll < 0.72:
			var ax2 := x + rng.randi_range(2, maxi(bw - 3, 3))
			P.vline(img, ax2, top - rng.randi_range(8, 18), 18, shade)
		# 창: 건물마다 모양이 다르다(격자 / 가로 띠 / 거의 없음). 크고 성기게 해서 잡음처럼 보이지 않게 한다.
		var win: Color = tone["win"]
		var pattern := rng.randf()
		var lit_prob: float = tone.get("lit_prob", 0.0)
		if pattern < 0.5:
			var row_y := top + 8
			while row_y < BASE_Y - 8:
				var col_x := x + 4
				while col_x < x + bw - 8:
					var is_lit := lit_prob > 0.0 and rng.randf() < lit_prob
					P.rect(img, col_x, row_y, 4, 5, tone["lit"] if is_lit else win)
					col_x += 9
				row_y += 12
		elif pattern < 0.75:
			var row_y2 := top + 9
			while row_y2 < BASE_Y - 8:
				P.rect(img, x + 3, row_y2, bw - 8, 3, win)
				row_y2 += 13
		else:
			for k in 3:
				P.rect(img, x + 4 + rng.randi_range(0, maxi(bw - 12, 1)), top + 8 + rng.randi_range(0, maxi(bh - 24, 1)), 4, 5, win)
		# 얼룩과 그을음(크고 옅게)
		P.stain(img, x, top, bw, BASE_Y - top, P.shade(face, 0.9), 0.3, 16.0, seed_value + x)
		x += bw + rng.randi_range(-2, 9)

	# 아래쪽으로 갈수록 안개에 잠기게: 색을 단계(5단)로 나눠 깨끗한 띠로 깐다(점 잡음 없음)
	var haze: Color = tone["haze"]
	var amount: float = tone["haze_amount"]
	var steps := 5
	var span := 90
	for y in range(BASE_Y - span, H):
		var t := clampf(float(y - (BASE_Y - span)) / float(span), 0.0, 1.0)
		var level := floorf(t * float(steps)) / float(steps)
		var a := level * amount
		if a <= 0.0:
			continue
		for xx in width:
			var cur := img.get_pixel(xx, y)
			if cur.a > 0.0:
				img.set_pixel(xx, y, cur.lerp(haze, a))
	return img


static func far_tone(night: bool) -> Dictionary:
	if not night:
		return {"face": P.c(152, 182, 190), "shade": P.c(138, 168, 178), "win": P.c(140, 170, 180), "lit": P.c(140, 170, 180), "lit_prob": 0.0, "haze": P.c(200, 220, 222), "haze_amount": 0.7}
	return {"face": P.c(24, 56, 72), "shade": P.c(18, 46, 60), "win": P.c(20, 48, 63), "lit": P.c(20, 48, 63), "lit_prob": 0.0, "haze": P.c(32, 76, 94), "haze_amount": 0.6}


static func mid_tone(night: bool) -> Dictionary:
	if not night:
		return {"face": P.c(118, 150, 162), "shade": P.c(104, 136, 150), "win": P.c(96, 124, 138), "lit": P.c(96, 124, 138), "lit_prob": 0.0, "haze": P.c(170, 198, 204), "haze_amount": 0.45}
	return {"face": P.c(14, 40, 56), "shade": P.c(10, 31, 45), "win": P.c(8, 26, 38), "lit": P.c(214, 160, 72), "lit_prob": 0.012, "haze": P.c(24, 62, 82), "haze_amount": 0.45}
