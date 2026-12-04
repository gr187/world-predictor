extends Node2D
## 맵의 바닥·벽 칸에 타일 그림을 그린다. (world_art.gd가 만든다)

var cells: Dictionary = {}
var street: Texture2D
var hospital: Texture2D
var hospital_col := 56
var rooms: Array = []     ## 병원 안쪽 벽을 그릴 영역(Rect2i, 칸 단위)
var covered: Array = []   ## 소품이 덮는 칸 영역(Rect2i): 타일을 그리지 않는다


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	queue_redraw()


func _is_solid(pos: Vector2i) -> bool:
	for r in covered:
		if (r as Rect2i).has_point(pos):
			return false
	var ch: String = cells.get(pos, "")
	return ch == "#" or ch == "w"


func _draw_rooms() -> void:
	for room in rooms:
		var r: Rect2i = room
		for y in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				var pos := Vector2i(x, y)
				if cells.get(pos, ".") != ".":
					continue
				var at := Vector2(pos) * 16.0
				var col := Color(0.40, 0.47, 0.46)
				if y >= r.end.y - 2:
					col = Color(0.32, 0.38, 0.37)      # 아랫부분 벽(허리 높이)
				elif y == r.position.y:
					col = Color(0.30, 0.36, 0.36)      # 천장 그늘
				draw_rect(Rect2(at, Vector2(16, 16)), col)
				if x % 4 == 0:
					draw_rect(Rect2(at, Vector2(1, 16)), col.darkened(0.12))   # 벽 패널 이음
				if y == r.end.y - 3:
					draw_rect(Rect2(at, Vector2(16, 1)), col.lightened(0.18))  # 허리선


func _draw() -> void:
	_draw_rooms()
	for pos in cells:
		var ch: String = cells[pos]
		var skip := false
		for r in covered:
			if (r as Rect2i).has_point(pos):
				skip = true
				break
		if skip:
			continue
		var tex: Texture2D = hospital if pos.x >= hospital_col else street
		var at := Vector2(pos) * 16.0
		if ch == "#" or ch == "w":
			var variant: int = (pos.x * 7 + pos.y * 13) % 4
			var up := Vector2i(pos.x, pos.y - 1)
			var src: Rect2
			if not _is_solid(up):
				src = Rect2((4 + pos.x % 2) * 16 if ch == "w" else variant * 16, 0, 16, 16)
			elif not _is_solid(Vector2i(pos.x, pos.y - 2)):
				src = Rect2(variant * 16, 16, 16, 16)
			else:
				src = Rect2(variant * 16, 32, 16, 16)
			draw_texture_rect_region(tex, Rect2(at, Vector2(16, 16)), src)
		elif ch == "-":
			draw_texture_rect_region(tex, Rect2(at, Vector2(16, 6)), Rect2(96, 0, 16, 6))
