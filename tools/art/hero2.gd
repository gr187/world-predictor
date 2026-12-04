extends RefCounted
## 주인공 시안 2차(개발용): 28x44, 오른쪽을 본다. 얼굴(눈·눈썹·코·입·귀)과 옷 주름·명암을 또렷하게.
## 스타일 B(사무직 재킷), A(조사원 후드). 자세 stand/walk1/walk2.

const P := preload("res://tools/art/pixel.gd")
const W := 28
const H := 44
const OUTLINE := Color8(18, 20, 28)


## 명암이 있는 사각형: 왼쪽·위는 밝게, 오른쪽·아래는 어둡게
static func _box(img: Image, x: int, y: int, w: int, h: int, base: Color, light: float = 1.18, dark: float = 0.76) -> void:
	P.rect(img, x, y, w, h, base)
	if w >= 3:
		P.vline(img, x, y, h, P.shade(base, light))
		P.vline(img, x + w - 1, y, h, P.shade(base, dark))
	if h >= 3:
		P.hline(img, x, y + h - 1, w, P.shade(base, dark))
		P.hline(img, x + 1, y, w - 2, P.shade(base, light))


static func _head(img: Image, bob: int, hair: Color, skin: Color) -> void:
	var sk_dk := P.shade(skin, 0.82)
	var sk_hi := P.shade(skin, 1.1)
	var y := bob
	# 목
	P.rect(img, 13, 15 + y, 5, 4, sk_dk)
	# 머리 바탕(둥글게: 모서리를 깎는다)
	P.rect(img, 11, 3 + y, 11, 13, skin)
	P.rect(img, 12, 2 + y, 9, 1, skin)
	P.rect(img, 12, 16 + y, 8, 1, skin)               # 턱
	P.rect(img, 20, 15 + y, 2, 1, sk_dk)
	P.rect(img, 21, 5 + y, 1, 9, sk_hi)               # 이마~코 쪽 빛
	# 귀
	P.rect(img, 13, 9 + y, 3, 4, sk_dk)
	P.px(img, 14, 10 + y, P.shade(skin, 0.6))
	P.px(img, 14, 11 + y, P.shade(skin, 0.7))
	# 코
	P.px(img, 22, 9 + y, skin)
	P.px(img, 22, 10 + y, sk_hi)
	P.px(img, 21, 11 + y, sk_dk)
	# 눈썹, 눈
	P.hline(img, 17, 7 + y, 4, hair)
	P.px(img, 21, 8 + y, hair)
	P.px(img, 18, 9 + y, Color8(250, 250, 244))       # 흰자
	P.px(img, 19, 9 + y, Color8(250, 250, 244))
	P.px(img, 20, 9 + y, Color8(36, 34, 44))          # 눈동자
	P.px(img, 19, 8 + y, P.shade(sk_dk, 0.8))         # 윗 속눈썹 그늘
	P.px(img, 20, 8 + y, P.shade(sk_dk, 0.8))
	# 입, 턱선
	P.hline(img, 19, 13 + y, 3, Color8(150, 82, 78))
	P.px(img, 20, 14 + y, sk_dk)
	P.px(img, 18, 12 + y, sk_dk)
	# 머리카락: 윗머리와 뒷머리, 앞머리 한 가닥
	var hair_hi := P.shade(hair, 1.5)
	P.rect(img, 11, 1 + y, 11, 5, hair)
	P.rect(img, 12, 0 + y, 9, 2, hair)
	P.rect(img, 10, 3 + y, 4, 10, hair)               # 뒷머리
	P.rect(img, 9, 6 + y, 2, 6, P.shade(hair, 0.8))
	P.rect(img, 19, 5 + y, 3, 2, hair)                # 앞머리
	P.hline(img, 13, 1 + y, 5, hair_hi)
	P.px(img, 22, 6 + y, hair)


static func _legs(img: Image, pose: String, pants: Color, shoe: Color, top: int) -> void:
	var bx := 10
	var fx := 15
	var lb := 0
	var lf := 0
	if pose == "walk1":
		bx = 6
		fx = 18
		lb = 2
	elif pose == "walk2":
		bx = 12
		fx = 14
		lb = 3
	var bh := H - top - 4 - lb
	var fh := H - top - 4 - lf
	_box(img, bx, top, 6, bh, P.shade(pants, 0.8))
	_box(img, bx - 1, H - 4 - lb, 8, 4, P.shade(shoe, 0.8))
	_box(img, fx, top, 6, fh, pants)
	_box(img, fx, H - 4 - lf, 9, 4, shoe)
	P.hline(img, fx + 1, H - 4 - lf, 5, P.shade(shoe, 1.6))   # 구두 광


static func _arm(img: Image, pose: String, sleeve: Color, hand: Color, y0: int, front: bool, rolled: bool) -> void:
	var swing := 0
	if pose == "walk1":
		swing = -4 if front else 4
	elif pose == "walk2":
		swing = 1 if front else -1
	var x := 11 + swing
	var col := sleeve if front else P.shade(sleeve, 0.78)
	_box(img, x, y0, 6, 11, col)
	P.hline(img, x, y0 + 5, 6, P.shade(col, 0.85))     # 팔꿈치 주름
	var hc := hand if front else P.shade(hand, 0.85)
	_box(img, x, y0 + 11, 6, 5 if rolled else 4, hc)


static func figure(style: String, pose: String) -> Image:
	var img := P.new_image(W, H)
	var skin := Color8(238, 202, 172)
	var bob := 1 if pose == "walk2" else 0
	var t := 17 + bob          # 몸통 윗선
	if style == "B":
		var jacket := Color8(58, 66, 92)
		var shirt := Color8(232, 234, 226)
		var tie := Color8(196, 64, 58)
		var pants := Color8(44, 48, 64)
		_legs(img, pose, pants, Color8(40, 32, 30), 30)
		_arm(img, pose, jacket, skin, t + 1, false, true)
		# 재킷 몸통, 앞섶 사이로 셔츠와 넥타이
		_box(img, 8, t, 14, 15, jacket)
		_box(img, 10, t + 15, 12, 3, P.shade(jacket, 0.9))
		P.rect(img, 15, t, 5, 13, shirt)
		P.vline(img, 15, t, 13, P.shade(shirt, 0.85))
		P.rect(img, 17, t + 1, 2, 9, tie)
		P.rect(img, 16, t + 9, 4, 3, P.shade(tie, 0.82))
		P.rect(img, 16, t, 4, 2, P.shade(shirt, 1.0))
		P.rect(img, 10, t + 6, 3, 4, Color8(236, 236, 228))   # 사원증
		P.rect(img, 10, t + 6, 3, 1, Color8(84, 150, 210))
		P.vline(img, 11, t, 6, Color8(84, 150, 210))          # 목줄
		P.hline(img, 8, t + 14, 14, P.shade(jacket, 0.6))     # 허리선
		_head(img, bob, Color8(60, 44, 44), skin)
		_arm(img, pose, jacket, skin, t + 1, true, true)
		P.rect(img, 22, t + 14, 3, 2, Color8(92, 94, 104))    # 손전등
		P.rect(img, 25, t + 13, 2, 4, Color8(252, 236, 150))
	else:
		var coat := Color8(78, 98, 116)
		var scarf := Color8(230, 134, 54)
		var pants := Color8(50, 56, 68)
		_legs(img, pose, pants, Color8(32, 34, 42), 30)
		_box(img, 4, t, 6, 14, Color8(104, 90, 66))            # 배낭
		_arm(img, pose, coat, Color8(70, 70, 76), t + 1, false, false)
		_box(img, 8, t, 14, 15, coat)
		_box(img, 8, t + 12, 14, 5, P.shade(coat, 0.85))
		P.vline(img, 15, t + 3, 12, P.shade(coat, 0.7))        # 지퍼
		P.rect(img, 9, t - 2, 13, 4, scarf)
		P.rect(img, 3, t - 1, 6, 3, scarf)                     # 날리는 끝
		P.rect(img, 4, t + 2, 3, 2, P.shade(scarf, 0.8))
		_head(img, bob, Color8(46, 40, 50), skin)
		# 이마 위로 올린 고글
		P.rect(img, 11, 3 + bob, 11, 3, Color8(60, 66, 76))
		P.rect(img, 14, 3 + bob, 7, 2, Color8(110, 214, 224))
		P.hline(img, 15, 3 + bob, 4, Color8(220, 250, 252))
		_arm(img, pose, coat, Color8(70, 70, 76), t + 1, true, false)
	return P.outline(img, OUTLINE)


static func sheet(scale: int) -> Image:
	var cw := W + 2 + 6
	var ch := H + 2 + 6
	var img := P.new_image(cw * 3 + 6, ch * 2 + 6, Color8(150, 186, 200))
	var r := 0
	for st in ["B", "A"]:
		var c := 0
		for pose in ["stand", "walk1", "walk2"]:
			P.rect(img, 3 + c * cw, 3 + r * ch + ch - 7, cw - 2, 3, Color8(118, 118, 114))
			P.blit(img, figure(st, pose), 3 + c * cw + 3, 3 + r * ch + 2)
			c += 1
		r += 1
	img.resize(img.get_width() * scale, img.get_height() * scale, Image.INTERPOLATE_NEAREST)
	return img
