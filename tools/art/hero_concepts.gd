extends RefCounted
## 주인공 시안(개발용): 24x34, 오른쪽을 본다. 스타일 A/B/C, 자세 stand/walk1/walk2.

const P := preload("res://tools/art/pixel.gd")
const W := 24
const H := 34


static func _legs(img: Image, pose: String, pants: Color, shoe: Color, top: int) -> void:
	var back_x := 8
	var front_x := 12
	var lift_back := 0
	var lift_front := 0
	if pose == "walk1":
		back_x = 5
		front_x = 14
		lift_front = 0
		lift_back = 1
	elif pose == "walk2":
		back_x = 10
		front_x = 11
		lift_back = 2
	var pants_dk := P.shade(pants, 0.78)
	# 뒤쪽 다리(어둡게)
	P.rect(img, back_x, top, 4, H - top - 3 - lift_back, pants_dk)
	P.rect(img, back_x - 1, H - 3 - lift_back, 6, 3, P.shade(shoe, 0.8))
	# 앞쪽 다리
	P.rect(img, front_x, top, 4, H - top - 3 - lift_front, pants)
	P.rect(img, front_x, H - 3 - lift_front, 6, 3, shoe)
	P.hline(img, front_x + 1, H - 3 - lift_front, 4, P.shade(shoe, 1.25))


static func _arm(img: Image, pose: String, sleeve: Color, hand: Color, y0: int, front: bool) -> void:
	var swing := 0
	if pose == "walk1":
		swing = -3 if front else 3
	elif pose == "walk2":
		swing = 1 if front else -1
	var x := 10 + swing
	var col := sleeve if front else P.shade(sleeve, 0.78)
	P.rect(img, x, y0, 4, 9, col)
	P.rect(img, x, y0 + 9, 4, 3, hand if front else P.shade(hand, 0.85))


static func figure(style: String, pose: String) -> Image:
	var img := P.new_image(W, H)
	var skin := P.c(232, 196, 166)
	var bob := 1 if pose == "walk2" else 0
	match style:
		"A":  # 방호복 후드 + 고글 + 배낭
			var coat := P.c(74, 92, 108)
			var coat_dk := P.c(52, 66, 80)
			var scarf := P.c(228, 132, 52)
			_legs(img, pose, P.c(48, 54, 66), P.c(30, 32, 40), 24)
			P.rect(img, 3, 12 + bob, 5, 12, P.c(92, 80, 60))            # 배낭
			P.rect(img, 3, 12 + bob, 5, 2, P.c(120, 104, 78))
			P.rect(img, 7, 12 + bob, 10, 13, coat)                      # 몸통
			P.rect(img, 7, 22 + bob, 10, 3, coat_dk)                    # 코트 아랫단
			P.vline(img, 12, 14 + bob, 10, coat_dk)
			_arm(img, pose, coat, P.c(60, 60, 64), 13 + bob, false)
			P.rect(img, 7, 10 + bob, 11, 4, scarf)                      # 목도리
			P.rect(img, 4, 12 + bob, 4, 3, scarf)                       # 뒤로 날리는 끝
			P.rect(img, 6, 1 + bob, 12, 11, coat_dk)                    # 후드
			P.rect(img, 7, 0 + bob, 10, 2, coat_dk)
			P.rect(img, 11, 4 + bob, 7, 7, skin)                        # 얼굴
			P.rect(img, 11, 4 + bob, 7, 3, P.c(96, 200, 212))           # 고글
			P.rect(img, 13, 5 + bob, 4, 1, P.c(200, 240, 244))
			P.hline(img, 11, 10 + bob, 5, P.shade(skin, 0.8))
			_arm(img, pose, coat, P.c(60, 60, 64), 13 + bob, true)
		"B":  # 사무직: 셔츠 + 넥타이 + 사원증 + 손전등
			var shirt := P.c(226, 228, 220)
			var shirt_dk := P.c(176, 180, 176)
			var tie := P.c(180, 60, 56)
			_legs(img, pose, P.c(52, 56, 72), P.c(36, 30, 30), 23)
			P.rect(img, 7, 11 + bob, 10, 13, shirt)
			P.rect(img, 7, 11 + bob, 10, 1, shirt_dk)
			P.rect(img, 7, 22 + bob, 10, 2, P.c(60, 50, 40))            # 벨트
			_arm(img, pose, shirt_dk, skin, 12 + bob, false)
			P.rect(img, 13, 12 + bob, 2, 8, tie)                        # 넥타이
			P.rect(img, 12, 20 + bob, 4, 2, P.shade(tie, 0.8))
			P.rect(img, 9, 15 + bob, 3, 4, P.c(240, 240, 232))          # 사원증
			P.rect(img, 9, 15 + bob, 3, 1, P.c(80, 140, 200))
			P.rect(img, 9, 9 + bob, 2, 6, P.c(80, 140, 200))            # 목줄
			P.rect(img, 9, 2 + bob, 8, 9, skin)                         # 얼굴
			P.rect(img, 8, 0 + bob, 10, 4, P.c(52, 40, 40))             # 머리카락
			P.rect(img, 7, 2 + bob, 3, 5, P.c(52, 40, 40))
			P.px(img, 15, 5 + bob, P.c(30, 30, 36))                     # 눈
			P.px(img, 14, 5 + bob, P.c(30, 30, 36))
			P.hline(img, 14, 8 + bob, 2, P.shade(skin, 0.7))
			P.rect(img, 11, 9 + bob, 4, 2, P.shade(skin, 0.9))          # 목
			_arm(img, pose, shirt, skin, 12 + bob, true)
			P.rect(img, 14, 22 + bob, 6, 2, P.c(80, 80, 88))            # 손전등
			P.rect(img, 19, 21 + bob, 2, 4, P.c(250, 232, 140))
		"C":  # 긴 코트 + 방독면 + 길게 늘어진 천
			var coat := P.c(86, 78, 70)
			var coat_dk := P.c(58, 52, 48)
			_legs(img, pose, P.c(40, 42, 48), P.c(26, 26, 30), 27)
			P.rect(img, 6, 11 + bob, 12, 18, coat)                      # 긴 코트
			P.rect(img, 6, 24 + bob, 12, 5, coat_dk)
			P.vline(img, 12, 13 + bob, 16, coat_dk)
			P.rect(img, 5, 14 + bob, 2, 8, P.c(180, 100, 56))           # 허리끈 끝
			_arm(img, pose, coat, P.c(60, 60, 60), 13 + bob, false)
			P.rect(img, 8, 1 + bob, 9, 11, P.c(70, 62, 60))             # 머리(두건)
			P.rect(img, 12, 4 + bob, 7, 6, P.c(130, 138, 130))          # 방독면
			P.rect(img, 17, 6 + bob, 4, 4, P.c(96, 100, 96))            # 필터
			P.rect(img, 13, 4 + bob, 2, 3, P.c(230, 160, 70))           # 렌즈(주황)
			P.rect(img, 6, 10 + bob, 12, 3, P.c(150, 60, 52))           # 붉은 스카프
			P.rect(img, 3, 11 + bob, 4, 3, P.c(150, 60, 52))
			_arm(img, pose, coat, P.c(60, 60, 60), 13 + bob, true)
	return P.outline(img, P.c(16, 18, 26))


## 세 스타일 x 세 자세를 한 장에(스케일 확대, 낮 하늘 배경 위)
static func sheet(scale: int) -> Image:
	var cell_w := W + 2 + 6
	var cell_h := H + 2 + 6
	var img := P.new_image(cell_w * 3 + 6, cell_h * 3 + 6, P.c(150, 186, 200))
	var r := 0
	for st in ["A", "B", "C"]:
		var c := 0
		for pose in ["stand", "walk1", "walk2"]:
			P.rect(img, 3 + c * cell_w, 3 + r * cell_h + cell_h - 8, cell_w - 2, 3, P.c(118, 118, 114))
			P.blit(img, figure(st, pose), 3 + c * cell_w + 3, 3 + r * cell_h + 1)
			c += 1
		r += 1
	img.resize(img.get_width() * scale, img.get_height() * scale, Image.INTERPOLATE_NEAREST)
	return img
