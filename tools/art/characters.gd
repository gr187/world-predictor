extends RefCounted
## 주인공 도트 그림(16x24, 오른쪽을 본다): 서 있기 1장 + 걷기 2장.
## 회사 방호복 비슷한 어두운 코트에 주황 목도리. 성별을 알 수 없는 실루엣.

const P := preload("res://tools/art/pixel.gd")

const BODY := [
	"................",
	".....hhhhhh.....",
	"....hhhhhhhh....",
	"....hhssssh.....",
	"....hssvsvs.....",
	"....hsssssh.....",
	".....ssss.......",
	"....oooooo......",
	"...oooooooo.....",
	"..cccccccccc....",
	"..ccccccccccc...",
	"..ccbcccccbcc...",
	"..cckccccckcc...",
	"..cccccccccc....",
	"..cccbbbbccc....",
	"...ccccccccc....",
	"...ccccccccc....",
	"....pppppp......",
	"....pppppp......",
]

const LEGS := {
	"stand": [
		"....pp..pp......",
		"....pp..pp......",
		"....pp..pp......",
		"...bbb..bbb.....",
		"...bbb..bbb.....",
	],
	"walk1": [
		"...pp....pp.....",
		"...pp.....pp....",
		"..pp......pp....",
		"..bbb.....bbb...",
		"..bbb.....bbb...",
	],
	"walk2": [
		".....pppp.......",
		".....pppp.......",
		".....pppp.......",
		"....bbbbb.......",
		"....bbbbb.......",
	],
}


static func palette() -> Dictionary:
	return {
		"h": P.c(26, 24, 34), "s": P.c(232, 236, 230), "v": P.c(26, 24, 34),
		"o": P.c(236, 238, 234), "c": P.c(40, 42, 56), "b": P.c(26, 28, 38),
		"k": P.c(92, 94, 110), "p": P.c(34, 36, 48),
	}


static func frame(which: String) -> Image:
	var rows: Array = BODY.duplicate()
	rows.append_array(LEGS[which])
	return P.from_rows(rows, palette())


## 세 장을 가로로 이어 붙인 시트(48x24)
static func player_sheet() -> Image:
	var img := P.new_image(48, 24)
	var i := 0
	for n in ["stand", "walk1", "walk2"]:
		P.blit(img, P.outline(frame(n), P.c(18, 20, 28)).get_region(Rect2i(1, 1, 16, 24)), i * 16, 0)
		i += 1
	return img
