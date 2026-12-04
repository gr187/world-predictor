extends RefCounted
## 세계 1의 바닥·벽 타일과 큰 구조물(자동차, 컨테이너), 한쪽 방향 발판을 그린다.
## 타일 시트 배치(16x16 칸): 가로 8칸 x 세로 4줄
##   0줄: 표면 0~3, 젖은 표면 0~1, 발판(철망), 빈칸
##   1줄: 속 0~3 (표면 바로 아래), 깊은 속 0~3
##   (타일 선택은 world_art.gd가 한다)

const P := preload("res://tools/art/pixel.gd")

const T := 16


static func _speckle(img: Image, ox: int, oy: int, base: Color, dark: Color, light: Color, seed_value: int, amount: float = 0.1) -> void:
	for y in T:
		for x in T:
			var n := P.noise(ox + x, oy + y, seed_value)
			if n < amount:
				img.set_pixel(ox + x, oy + y, dark)
			elif n > 1.0 - amount * 0.6:
				img.set_pixel(ox + x, oy + y, light)


static func _crack(img: Image, ox: int, oy: int, col: Color, seed_value: int) -> void:
	var x := int(P.noise(1, seed_value, 3) * 12.0) + 2
	var y := 1
	while y < T - 1:
		P.px(img, ox + x, oy + y, col)
		var step := P.noise(x, y, seed_value)
		if step < 0.33:
			x = maxi(x - 1, 1)
		elif step > 0.66:
			x = mini(x + 1, T - 2)
		y += 1
		if P.noise(y, x, seed_value + 9) < 0.18:
			break


## 거리 타일 시트
static func street_sheet() -> Image:
	var img := P.new_image(T * 8, T * 4)
	var slab := P.c(116, 118, 116)
	var slab_hi := P.c(156, 158, 152)
	var slab_mid := P.c(134, 136, 132)
	var slab_dk := P.c(92, 94, 94)
	var conc := P.c(82, 84, 86)
	var conc_dk := P.c(64, 66, 70)
	var conc_lt := P.c(100, 102, 104)
	var deep := P.c(52, 54, 60)
	var deep_dk := P.c(40, 42, 48)
	var deep_lt := P.c(66, 68, 74)
	var moss := P.c(88, 112, 74)

	for i in 4:
		# 표면: 보도 블록(윗면이 밝고 이음매가 있다)
		var ox := i * T
		P.rect(img, ox, 0, T, T, slab)
		P.rect(img, ox, 0, T, 1, slab_hi)
		P.rect(img, ox, 1, T, 1, slab_mid)
		P.vline(img, ox, 2, T - 2, slab_dk)               # 블록 이음매
		P.hline(img, ox, T - 1, T, slab_dk)
		_speckle(img, ox, 2, slab, slab_dk, slab_mid, 20 + i, 0.07)
		if i % 2 == 1:
			_crack(img, ox, 0, slab_dk, 30 + i)
		if i == 2:
			P.px(img, ox + 5, 1, moss)
			P.px(img, ox + 6, 1, moss)
			P.px(img, ox + 6, 0, moss)
		# 속(표면 바로 아래): 연석과 콘크리트
		var oy := T
		P.rect(img, ox, oy, T, T, conc)
		P.hline(img, ox, oy + T - 1, T, conc_dk)
		_speckle(img, ox, oy, conc, conc_dk, conc_lt, 40 + i, 0.12)
		if i == 1:
			_crack(img, ox, oy, conc_dk, 50 + i)
		# 깊은 속: 어두운 아스팔트·흙
		oy = T * 2
		P.rect(img, ox, oy, T, T, deep)
		_speckle(img, ox, oy, deep, deep_dk, deep_lt, 60 + i, 0.16)
		if i == 3:
			_crack(img, ox, oy, deep_dk, 70 + i)

	# 젖은 표면 2종: 웅덩이(푸른 반사)
	for i in 2:
		var ox := (4 + i) * T
		P.rect(img, ox, 0, T, T, P.c(70, 90, 106))
		P.rect(img, ox, 0, T, 1, P.c(150, 188, 208))
		P.rect(img, ox, 1, T, 1, P.c(96, 128, 148))
		P.hline(img, ox + 2 + i * 3, 4, 6, P.c(168, 204, 222))
		P.hline(img, ox + 5 - i * 2, 8, 5, P.c(120, 160, 182))
		P.hline(img, ox + 1, 11, 4, P.c(96, 128, 148))
		P.vline(img, ox, 2, T - 2, P.c(54, 72, 88))
		P.hline(img, ox, T - 1, T, P.c(54, 72, 88))

	# 한쪽 방향 발판(철망): 위쪽 6줄만 쓴다
	var gx := 6 * T
	P.rect(img, gx, 0, T, 6, P.c(66, 70, 78))
	P.rect(img, gx, 0, T, 1, P.c(140, 146, 156))
	P.hline(img, gx, 1, T, P.c(98, 104, 114))
	for k in range(0, T, 4):
		P.rect(img, gx + k + 1, 2, 2, 3, P.c(24, 26, 32))
	P.hline(img, gx, 5, T, P.c(40, 44, 50))
	return img


## 병원 타일 시트: 표면 = 리놀륨 바닥, 속 = 벽·콘크리트
static func hospital_sheet() -> Image:
	var img := P.new_image(T * 8, T * 4)
	var floor_c := P.c(166, 184, 176)
	var floor_hi := P.c(204, 218, 210)
	var floor_line := P.c(146, 164, 158)
	var floor_dirt := P.c(124, 138, 130)
	var wall := P.c(124, 138, 136)
	var wall_line := P.c(108, 122, 120)
	var wall_lt := P.c(140, 154, 150)
	var slab := P.c(92, 98, 100)
	var slab_dk := P.c(72, 78, 82)

	for i in 4:
		var ox := i * T
		# 표면: 바닥 타일(8칸 격자)
		P.rect(img, ox, 0, T, T, floor_c)
		P.rect(img, ox, 0, T, 1, floor_hi)
		P.vline(img, ox + 7, 1, T - 1, floor_line)
		P.hline(img, ox, 8, T, floor_line)
		P.vline(img, ox, 1, T - 1, floor_line)
		_speckle(img, ox, 1, floor_c, floor_dirt, floor_hi, 80 + i, 0.06)
		if i % 2 == 0:
			_crack(img, ox, 0, floor_dirt, 90 + i)
		# 속: 벽 타일(세로 줄무늬 패널, 얼룩)
		var oy := T
		P.rect(img, ox, oy, T, T, wall)
		P.vline(img, ox + 7, oy, T, wall_line)
		P.vline(img, ox + 15, oy, T, wall_line)
		P.hline(img, ox, oy + 15, T, wall_line)
		_speckle(img, ox, oy, wall, wall_line, wall_lt, 100 + i, 0.1)
		if i == 2:
			P.stain(img, ox, oy, T, T, P.c(98, 108, 100), 0.7, 5.0, 111)
		# 깊은 속(바닥 슬래브 아래·바깥벽): 어두운 콘크리트
		oy = T * 2
		P.rect(img, ox, oy, T, T, slab)
		_speckle(img, ox, oy, slab, slab_dk, P.c(110, 116, 118), 120 + i, 0.14)
		P.hline(img, ox, oy + 15, T, slab_dk)
	# 젖은 표면(연료 웅덩이): 기름처럼 어둡고 무지갯빛 반사
	for i in 2:
		var ox := (4 + i) * T
		P.rect(img, ox, 0, T, T, P.c(62, 66, 60))
		P.rect(img, ox, 0, T, 1, P.c(130, 138, 118))
		P.hline(img, ox + 2 + i * 3, 4, 7, P.c(150, 130, 70))
		P.hline(img, ox + 4 - i * 2, 7, 6, P.c(96, 120, 110))
		P.hline(img, ox + 1, 10, 4, P.c(118, 96, 64))
		P.vline(img, ox, 2, T - 2, P.c(44, 48, 44))
		P.hline(img, ox, T - 1, T, P.c(44, 48, 44))
	# 철망 발판
	var gx := 6 * T
	P.rect(img, gx, 0, T, 6, P.c(70, 78, 80))
	P.rect(img, gx, 0, T, 1, P.c(146, 156, 156))
	for k in range(0, T, 4):
		P.rect(img, gx + k + 1, 2, 2, 3, P.c(26, 30, 32))
	return img


## 멈춰 선 자동차 (64x32, 오른쪽을 보고 있다). variant 0: 녹슨 붉은색, 1: 회청색
static func car(variant: int) -> Image:
	var img := P.new_image(64, 32)
	var body: Color = P.c(150, 74, 58) if variant == 0 else P.c(94, 120, 128)
	var body_dk := P.shade(body, 0.72)
	var body_hi := P.shade(body, 1.18)
	var glass := P.c(40, 52, 62)
	var glass_hi := P.c(92, 112, 124)
	var tire := P.c(26, 28, 32)
	# 밑 차체
	P.rect(img, 1, 14, 62, 12, body)
	P.rect(img, 1, 14, 62, 1, body_hi)
	P.rect(img, 1, 24, 62, 2, body_dk)
	# 앞뒤 범퍼
	P.rect(img, 0, 20, 2, 6, body_dk)
	P.rect(img, 62, 20, 2, 6, body_dk)
	# 지붕(둥글린 사다리꼴)
	P.rect(img, 12, 3, 36, 11, body)
	P.rect(img, 11, 5, 1, 9, body)
	P.rect(img, 48, 5, 1, 9, body)
	P.rect(img, 14, 2, 32, 1, body_hi)
	P.rect(img, 12, 3, 36, 1, body_hi)
	# 창문(금이 가고 먼지가 낌)
	P.rect(img, 15, 5, 14, 8, glass)
	P.rect(img, 31, 5, 14, 8, glass)
	P.hline(img, 15, 5, 14, glass_hi)
	P.hline(img, 31, 5, 14, glass_hi)
	P.line(img, 20, 6, 24, 12, P.c(120, 138, 148))
	P.line(img, 24, 12, 26, 9, P.c(120, 138, 148))
	P.vline(img, 29, 5, 8, body_dk)
	# 문 틈, 손잡이
	P.vline(img, 30, 14, 10, body_dk)
	P.rect(img, 27, 17, 3, 1, body_dk)
	# 헤드라이트(꺼져 있다)와 녹
	P.rect(img, 59, 16, 3, 3, P.c(150, 150, 140))
	P.rect(img, 2, 16, 2, 3, P.c(110, 50, 44))
	P.stain(img, 1, 14, 62, 12, P.c(108, 62, 40), 0.35, 5.0, 130 + variant)
	# 바퀴
	for wx in [11, 48]:
		P.disc(img, wx + 4, 26, 6, tire)
		P.disc(img, wx + 4, 26, 3, P.c(80, 82, 88))
		P.disc(img, wx + 4, 26, 1, P.c(40, 42, 48))
	# 가라앉은 차체 아래 그림자
	P.hline(img, 4, 31, 56, P.c(30, 32, 36, 120))
	return img


## 선적 컨테이너 (96x96)
static func container() -> Image:
	var img := P.new_image(96, 96)
	var base := P.c(66, 106, 108)
	var dk := P.shade(base, 0.78)
	var lt := P.shade(base, 1.14)
	P.rect(img, 0, 0, 96, 96, base)
	# 세로 주름 판
	for x in range(2, 94, 4):
		P.vline(img, x, 3, 90, dk)
		P.vline(img, x + 1, 3, 90, lt)
	# 테두리 프레임
	P.rect(img, 0, 0, 96, 3, lt)
	P.rect(img, 0, 93, 96, 3, dk)
	P.rect(img, 0, 0, 3, 96, lt)
	P.rect(img, 93, 0, 3, 96, dk)
	# 문 가운데 이음매와 손잡이
	P.vline(img, 48, 3, 90, P.c(30, 52, 54))
	P.rect(img, 44, 40, 3, 16, P.c(168, 170, 160))
	P.rect(img, 49, 40, 3, 16, P.c(168, 170, 160))
	# 번호 표지판
	P.rect(img, 10, 10, 22, 10, P.c(190, 184, 160))
	P.rect(img, 12, 12, 18, 2, P.c(80, 70, 60))
	P.rect(img, 12, 16, 12, 2, P.c(80, 70, 60))
	# 녹과 긁힘
	P.stain(img, 0, 0, 96, 96, P.c(132, 78, 46), 0.45, 8.0, 140)
	P.stain(img, 0, 0, 96, 96, P.c(40, 70, 72), 0.3, 12.0, 141)
	return img
