extends Node
## 세계 1의 그림 입히기: 먼 풍경(시차), 바닥 타일, 낮·밤 색. 그림 파일이 없으면 아무것도 하지 않아 기존 단색 그림이 그대로 보인다.
## 장면(world1_main.gd)이 build 직후 setup()을 부르고, 낮·밤은 set_night()로 바꾼다.

const ART_DIR := "res://art/world1/"
const T := 16
const HOSPITAL_COL := 56            ## 이 칸 번호부터 병원 타일을 쓴다
const FAR_FACTOR := 0.25
const MID_FACTOR := 0.5
const BASE_SCREEN_Y := 150.0        ## 건물 밑면이 화면에서 놓일 높이(플레이어가 거리 바닥에 선 기준)
const REF_CAM_Y := 308.0
const NIGHT_TINT := Color(0.62, 0.7, 0.92)

var host: Node
var night := false
var enabled := false
var _layer: CanvasLayer
var _sky: Sprite2D
var _far: Sprite2D
var _mid: Sprite2D
var _modulate: CanvasModulate
var _bounds_left := 0.0
var _tiles: Node2D


static func has_art() -> bool:
	return ResourceLoader.exists(ART_DIR + "sky_day.png") and ResourceLoader.exists(ART_DIR + "tiles_street.png")


func setup(p_host: Node, world: Dictionary, p_night: bool) -> void:
	host = p_host
	night = p_night
	if not has_art():
		return
	enabled = true
	host.add_child(self)
	var b: Rect2i = world["bounds"]
	_bounds_left = float(b.position.x * T)

	# 기존 단색 배경을 걷어낸다(시차 배경이 보이도록). 병원 안쪽만 벽 색으로 남긴다.
	for ch in host.get_children():
		if ch is ColorRect and ch.z_index == -20:
			ch.visible = false
	var zi := 0
	for z in world["zones"]:
		for ch in host.get_children():
			if ch is ColorRect and ch.z_index == -19:
				var zr: Rect2i = z["rect"]
				if ch.position == Vector2(zr.position) * float(T):
					if z["id"] == "hospital":
						ch.color = Color(0.2, 0.25, 0.26)
					else:
						ch.visible = false
		zi += 1
	# 바닥·벽 사각형(단색)은 숨기고 타일을 그린다
	for ch in host.get_children():
		if ch is StaticBody2D:
			for c2 in ch.get_children():
				if c2 is ColorRect:
					c2.visible = false

	_layer = CanvasLayer.new()
	_layer.layer = -10
	add_child(_layer)
	_sky = _make_sprite()
	_far = _make_sprite()
	_mid = _make_sprite()
	_modulate = CanvasModulate.new()
	host.add_child(_modulate)

	_tiles = preload("res://scripts/world_tiles.gd").new()
	_tiles.cells = world["cells"]
	_tiles.street = load(ART_DIR + "tiles_street.png")
	_tiles.hospital = load(ART_DIR + "tiles_hospital.png")
	_tiles.hospital_col = HOSPITAL_COL
	_tiles.z_index = -4
	_add_decor(_tiles)
	host.add_child(_tiles)
	set_night(night)


func _make_sprite() -> Sprite2D:
	var s := Sprite2D.new()
	s.centered = false
	_layer.add_child(s)
	return s


func set_night(value: bool) -> void:
	night = value
	if not enabled:
		return
	var tag := "night" if night else "day"
	_sky.texture = load(ART_DIR + "sky_%s.png" % tag)
	_far.texture = load(ART_DIR + "far_%s.png" % tag)
	_mid.texture = load(ART_DIR + "mid_%s.png" % tag)
	_modulate.color = NIGHT_TINT if night else Color.WHITE
	_update_parallax()


func _process(_delta: float) -> void:
	if enabled:
		_update_parallax()


func _update_parallax() -> void:
	var cam := host.get_viewport().get_camera_2d()
	if cam == null:
		return
	var c := cam.get_screen_center_position()
	var rel_x := c.x - _bounds_left - 240.0
	var dy := c.y - REF_CAM_Y
	_sky.position = Vector2.ZERO
	_far.position = Vector2(roundf(-rel_x * FAR_FACTOR), roundf(BASE_SCREEN_Y - 200.0 - 40.0 - dy * 0.12))
	_mid.position = Vector2(roundf(-rel_x * MID_FACTOR), roundf(BASE_SCREEN_Y - 200.0 - dy * 0.2))


## data/world1/decor.json: 소품(그림)을 땅 위에 놓고, 그림이 덮는 바닥 칸은 타일을 그리지 않는다.
func _add_decor(tiles: Node2D) -> void:
	var path := "res://data/world1/decor.json"
	if not FileAccess.file_exists(path):
		return
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not (data is Dictionary):
		return
	var ground_y := float(int(data.get("ground_row", 20)) * T)
	var hidden: Array = []
	for item in data.get("items", []):
		var file: String = ART_DIR + String(item["img"]) + ".png"
		if not ResourceLoader.exists(file):
			continue
		var s := Sprite2D.new()
		s.texture = load(file)
		s.centered = false
		s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var bottom := float(int(item["row"]) * T) if item.has("row") else ground_y
		s.position = Vector2(float(item["col"]) * T, bottom - float(s.texture.get_height()))
		s.z_index = int(item.get("z", -2))
		host.add_child(s)
		if item.has("hide"):
			var h: Array = item["hide"]
			hidden.append(Rect2i(int(h[0]), int(h[1]), int(h[2]), int(h[3])))
	tiles.set("covered", hidden)
	var rooms: Array = []
	for r in data.get("rooms", []):
		rooms.append(Rect2i(int(r[0]), int(r[1]), int(r[2]), int(r[3])))
	tiles.set("rooms", rooms)
