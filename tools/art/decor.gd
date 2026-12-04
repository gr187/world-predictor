extends RefCounted
## 세계 1 거리의 소품: 꺼진 신호등, 전봇대, 정류장, 전기 박스, 쓰레기통, 상가 앞면.

const P := preload("res://tools/art/pixel.gd")


static func traffic_light() -> Image:
	var img := P.new_image(20, 64)
	var pole := P.c(70, 76, 80)
	P.rect(img, 8, 14, 3, 50, pole)
	P.rect(img, 8, 14, 1, 50, P.c(110, 116, 118))
	P.rect(img, 5, 60, 9, 4, P.c(56, 60, 64))
	P.rect(img, 9, 12, 10, 3, pole)                    # 팔
	P.rect(img, 12, 14, 8, 22, P.c(40, 44, 48))        # 신호 상자
	P.rect(img, 12, 14, 8, 1, P.c(90, 96, 100))
	for i in 3:
		P.disc(img, 16, 19 + i * 6, 2, P.c(24, 26, 30))
		P.px(img, 15, 18 + i * 6, P.c(70, 76, 82))
	P.px(img, 17, 31, P.c(110, 50, 44))                # 깨진 하단 등
	return img


static func power_pole() -> Image:
	var img := P.new_image(48, 128)
	var wood := P.c(98, 78, 62)
	var wood_dk := P.c(72, 56, 46)
	P.rect(img, 21, 6, 5, 122, wood)
	P.vline(img, 21, 6, 122, P.c(124, 100, 80))
	P.vline(img, 25, 6, 122, wood_dk)
	P.rect(img, 6, 12, 36, 3, wood)                     # 가로대
	P.rect(img, 10, 26, 28, 3, wood)
	P.hline(img, 6, 12, 36, P.c(124, 100, 80))
	for x in [8, 17, 30, 39]:
		P.rect(img, x, 8, 2, 4, P.c(160, 170, 170))     # 애자
	for x in [12, 35]:
		P.rect(img, x, 22, 2, 4, P.c(160, 170, 170))
	# 늘어진 전선(끊어진 한 가닥)
	P.line(img, 9, 8, 0, 22, P.c(30, 32, 38))
	P.line(img, 40, 8, 47, 20, P.c(30, 32, 38))
	P.rect(img, 14, 60, 13, 14, P.c(84, 90, 92))        # 변압기
	P.rect(img, 14, 60, 13, 2, P.c(120, 126, 128))
	P.rect(img, 12, 128 - 6, 18, 6, P.c(60, 60, 60))
	return img


static func bus_shelter() -> Image:
	var img := P.new_image(72, 56)
	var frame := P.c(78, 90, 94)
	P.rect(img, 2, 4, 68, 4, frame)                     # 지붕
	P.rect(img, 2, 4, 68, 1, P.c(130, 142, 146))
	P.rect(img, 4, 8, 3, 48, frame)
	P.rect(img, 65, 8, 3, 48, frame)
	P.rect(img, 7, 10, 58, 38, P.c(120, 160, 172, 90))  # 깨진 유리
	P.line(img, 14, 12, 30, 34, P.c(190, 214, 220, 160))
	P.line(img, 30, 34, 26, 44, P.c(190, 214, 220, 160))
	P.line(img, 50, 12, 44, 30, P.c(190, 214, 220, 160))
	P.rect(img, 10, 38, 44, 3, P.c(128, 94, 62))        # 벤치
	P.rect(img, 12, 41, 3, 15, P.c(60, 60, 64))
	P.rect(img, 49, 41, 3, 15, P.c(60, 60, 64))
	P.rect(img, 52, 14, 10, 18, P.c(70, 110, 140))      # 안내판
	P.rect(img, 54, 17, 6, 2, P.c(220, 220, 200))
	P.rect(img, 54, 22, 6, 2, P.c(220, 220, 200))
	return img


static func electric_box() -> Image:
	var img := P.new_image(24, 32)
	P.rect(img, 2, 4, 20, 28, P.c(96, 108, 100))
	P.rect(img, 2, 4, 20, 2, P.c(136, 148, 140))
	P.rect(img, 2, 6, 1, 26, P.c(120, 132, 124))
	P.rect(img, 4, 9, 7, 20, P.c(78, 90, 84))           # 문
	P.rect(img, 13, 9, 7, 20, P.c(78, 90, 84))
	P.rect(img, 10, 18, 2, 4, P.c(190, 170, 70))
	P.rect(img, 6, 11, 3, 2, P.c(190, 60, 50))          # 위험 표시
	P.stain(img, 2, 4, 20, 28, P.c(70, 60, 44), 0.4, 4.0, 150)
	return img


static func trash() -> Image:
	var img := P.new_image(20, 22)
	P.rect(img, 3, 6, 14, 16, P.c(70, 92, 84))
	P.rect(img, 2, 4, 16, 3, P.c(90, 114, 104))
	for x in [6, 10, 14]:
		P.vline(img, x, 8, 12, P.c(52, 70, 64))
	P.rect(img, 8, 1, 6, 4, P.c(150, 150, 140))         # 삐져나온 봉투
	P.px(img, 14, 2, P.c(190, 190, 180))
	return img


## 상가: 유리가 깨진 가게 앞(112x96). 빛바랜 주황 차양.
static func shop() -> Image:
	var img := P.new_image(112, 96)
	var wall := P.c(176, 160, 132)
	var wall_dk := P.c(148, 132, 108)
	P.rect(img, 0, 0, 112, 96, wall)
	P.rect(img, 0, 0, 112, 3, P.c(204, 190, 160))
	P.rect(img, 104, 3, 8, 93, wall_dk)
	P.stain(img, 0, 0, 112, 96, wall_dk, 0.4, 9.0, 160)
	# 간판
	P.rect(img, 8, 10, 88, 16, P.c(58, 62, 66))
	P.rect(img, 10, 12, 84, 12, P.c(86, 92, 96))
	for i in 5:
		P.rect(img, 16 + i * 16, 15, 10, 6, P.c(130, 136, 134))
	# 차양
	for i in 11:
		var col := P.c(206, 120, 58) if i % 2 == 0 else P.c(226, 206, 170)
		P.rect(img, 4 + i * 9, 32, 9, 12, col)
	P.hline(img, 4, 44, 99, P.c(150, 84, 40))
	# 가게 유리와 문
	P.rect(img, 8, 48, 60, 40, P.c(38, 48, 56))
	P.rect(img, 8, 48, 60, 2, P.c(110, 130, 140))
	P.line(img, 14, 52, 40, 84, P.c(110, 130, 140))
	P.line(img, 40, 84, 30, 86, P.c(110, 130, 140))
	P.line(img, 60, 50, 50, 70, P.c(110, 130, 140))
	P.rect(img, 74, 48, 24, 48, P.c(50, 40, 34))
	P.rect(img, 76, 50, 20, 44, P.c(34, 40, 46))
	P.rect(img, 92, 70, 2, 5, P.c(190, 170, 70))
	# 진열대 속 물건 실루엣
	P.rect(img, 14, 72, 12, 16, P.c(64, 74, 78))
	P.rect(img, 30, 78, 16, 10, P.c(58, 66, 70))
	P.rect(img, 0, 90, 112, 6, P.c(110, 108, 104))      # 하단 받침
	return img


# ------------------------------------------------------------ 병원

static func hospital_window() -> Image:
	var img := P.new_image(28, 36)
	P.rect(img, 0, 0, 28, 36, P.c(150, 160, 156))
	P.rect(img, 3, 3, 22, 30, P.c(170, 206, 218))              # 바깥 빛
	P.rect(img, 3, 3, 22, 12, P.c(196, 222, 230))
	P.rect(img, 13, 3, 2, 30, P.c(150, 160, 156))              # 창틀
	P.rect(img, 3, 17, 22, 2, P.c(150, 160, 156))
	P.line(img, 5, 5, 11, 15, P.c(250, 252, 252))              # 금
	P.line(img, 18, 20, 23, 31, P.c(250, 252, 252))
	P.rect(img, 0, 33, 28, 3, P.c(120, 128, 124))
	return img


static func hospital_lamp() -> Image:
	var img := P.new_image(28, 14)
	P.rect(img, 12, 0, 4, 4, P.c(70, 74, 78))
	P.rect(img, 2, 4, 24, 6, P.c(176, 182, 178))
	P.rect(img, 2, 4, 24, 1, P.c(224, 228, 224))
	P.rect(img, 4, 6, 20, 3, P.c(88, 94, 96))                   # 꺼진 등
	P.line(img, 14, 6, 20, 9, P.c(40, 44, 46))                  # 금
	return img


static func hospital_bed() -> Image:
	var img := P.new_image(56, 28)
	P.rect(img, 2, 22, 3, 6, P.c(70, 74, 80))
	P.rect(img, 51, 22, 3, 6, P.c(70, 74, 80))
	P.rect(img, 0, 14, 56, 8, P.c(84, 90, 96))                  # 틀
	P.rect(img, 2, 8, 52, 7, P.c(218, 224, 216))                # 매트리스·시트
	P.rect(img, 2, 8, 52, 1, P.c(244, 246, 240))
	P.rect(img, 4, 4, 14, 5, P.c(238, 240, 234))                # 베개
	P.rect(img, 26, 8, 28, 7, P.c(122, 154, 168))               # 담요
	P.rect(img, 26, 8, 28, 1, P.c(150, 180, 192))
	P.stain(img, 26, 8, 28, 7, P.c(90, 70, 60), 0.3, 4.0, 170)
	P.rect(img, 0, 0, 3, 22, P.c(90, 96, 102))                  # 머리판
	return img


static func iv_stand() -> Image:
	var img := P.new_image(20, 48)
	P.rect(img, 9, 6, 2, 40, P.c(130, 138, 140))
	P.rect(img, 3, 44, 14, 3, P.c(96, 102, 106))
	P.rect(img, 3, 4, 14, 2, P.c(130, 138, 140))
	P.rect(img, 5, 6, 5, 11, P.c(190, 214, 224, 200))            # 수액 팩
	P.rect(img, 5, 12, 5, 5, P.c(140, 178, 196))
	P.vline(img, 9, 17, 14, P.c(200, 220, 224))
	return img


static func generator() -> Image:
	var img := P.new_image(64, 40)
	P.rect(img, 0, 8, 64, 30, P.c(196, 160, 48))                # 노란 본체
	P.rect(img, 0, 8, 64, 2, P.c(232, 200, 90))
	P.rect(img, 0, 34, 64, 4, P.c(120, 96, 30))
	for x in range(4, 36, 4):
		P.rect(img, x, 16, 2, 14, P.c(120, 96, 30))              # 환기구
	P.rect(img, 40, 14, 20, 14, P.c(56, 62, 66))                # 계기판
	P.rect(img, 42, 16, 8, 6, P.c(70, 120, 80))
	P.rect(img, 52, 16, 6, 2, P.c(190, 60, 50))
	P.rect(img, 6, 0, 6, 8, P.c(70, 74, 78))                    # 배기구
	P.rect(img, 2, 38, 8, 2, P.c(40, 42, 44))
	P.rect(img, 54, 38, 8, 2, P.c(40, 42, 44))
	P.stain(img, 0, 8, 64, 30, P.c(90, 70, 40), 0.4, 6.0, 171)
	return img


static func wheelchair() -> Image:
	var img := P.new_image(32, 36)
	P.disc(img, 11, 25, 9, P.c(40, 44, 48))
	P.disc(img, 11, 25, 7, P.c(150, 156, 156))
	P.disc(img, 11, 25, 6, P.c(0, 0, 0, 0))
	P.disc(img, 11, 25, 1, P.c(60, 64, 68))
	P.disc(img, 26, 31, 3, P.c(50, 54, 58))
	P.rect(img, 6, 4, 4, 22, P.c(70, 100, 130))                 # 등받이
	P.rect(img, 6, 20, 20, 4, P.c(70, 100, 130))                # 좌석
	P.rect(img, 22, 22, 2, 9, P.c(110, 116, 118))
	return img


static func cabinet() -> Image:
	var img := P.new_image(32, 32)
	P.rect(img, 0, 0, 32, 32, P.c(138, 150, 146))
	P.rect(img, 0, 0, 32, 2, P.c(182, 192, 188))
	P.rect(img, 15, 2, 2, 30, P.c(96, 106, 104))
	P.rect(img, 0, 30, 32, 2, P.c(96, 106, 104))
	for r in 3:
		P.rect(img, 3, 6 + r * 9, 10, 2, P.c(100, 110, 108))
		P.rect(img, 19, 6 + r * 9, 10, 2, P.c(100, 110, 108))
	P.rect(img, 12, 14, 2, 4, P.c(210, 190, 80))
	P.rect(img, 18, 14, 2, 4, P.c(210, 190, 80))
	P.rect(img, 6, 11, 5, 4, P.c(236, 236, 226))                # 붙은 쪽지
	P.stain(img, 0, 0, 32, 32, P.c(100, 90, 74), 0.3, 6.0, 172)
	return img


static func cross_sign() -> Image:
	var img := P.new_image(32, 32)
	P.rect(img, 0, 0, 32, 32, P.c(226, 228, 220))
	P.rect(img, 0, 0, 32, 2, P.c(180, 184, 176))
	P.rect(img, 11, 6, 10, 20, P.c(176, 52, 48))
	P.rect(img, 6, 11, 20, 10, P.c(176, 52, 48))
	P.stain(img, 0, 0, 32, 32, P.c(150, 144, 130), 0.4, 6.0, 173)
	return img
