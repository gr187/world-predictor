extends "res://scripts/main.gd"
## 세계 1 장면: 글자 격자 맵(data/world1/)을 읽어 하나의 큰 연속 맵으로 만든다.
## 전투·수첩·보고서·귀환 등 나머지는 main.gd와 같다.
## 실행: godot --path game scenes/world1.tscn

const WorldData := preload("res://scripts/world_data.gd")
const WorldBuilder := preload("res://scripts/world_builder.gd")

const WorldArt := preload("res://scripts/world_art.gd")

const WORLD_PATH := "res://data/world1/world.json"

var world: Dictionary = {}
var built: Dictionary = {}
var current_zone := ""
var art: Node
var time_of_day := "day"   ## "day" 또는 "night"


func _build_level() -> void:
	world = WorldData.load_world(WORLD_PATH)
	if world.is_empty():
		return
	built = WorldBuilder.build(world, self)
	player = built["player"]
	art = WorldArt.new()
	art.setup(self, world, time_of_day == "night")


func _build_hud() -> void:
	super._build_hud()
	_check_zone()
	# 타이틀에서 막 들어왔고 아직 조작 안내를 보지 않았다면 한 번 보여 준다.
	if GameState.pending_guide:
		GameState.pending_guide = false
		_show_guide.call_deferred()


func _physics_process(_delta: float) -> void:
	_check_out_of_bounds()
	_check_zone()


## 만에 하나 맵 밖으로 나가면(경계 벽 틈 등) 시작 위치로 되돌린다.
func _check_out_of_bounds() -> void:
	if built.is_empty() or player == null:
		return
	var area: Rect2 = (built["bounds"] as Rect2).grow(48.0)
	if not area.has_point(player.global_position):
		player.global_position = built["start"]
		player.velocity = Vector2.ZERO
		player.last_safe_pos = built["start"]
		if toast != null:
			_show_toast("맵 밖으로 나가서 시작 위치로 돌아왔다.")


## 다른 구역에 들어가면 구역 이름을 잠깐 보여 준다.
func _check_zone() -> void:
	if world.is_empty() or player == null or toast == null:
		return
	var zone_id := WorldData.zone_at(world, player.global_position)
	if zone_id != "" and zone_id != current_zone:
		current_zone = zone_id
		_show_toast(WorldData.zone_name(world, zone_id))


## 낮·밤을 정한다. 장면을 띄우기 전에 부르면 처음부터 적용되고, 띄운 뒤에 부르면 바로 바뀐다.
func set_time_of_day(tag: String) -> void:
	time_of_day = tag
	if art != null:
		art.set_night(tag == "night")


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F2:
		set_time_of_day("day" if time_of_day == "night" else "night")
