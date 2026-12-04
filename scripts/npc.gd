extends Area2D
## 맵의 인물(플레이스홀더). 가까이 가서 E를 누르면 대화를 시작한다.
## 인물 정보(이름, 대화 파일, 색)는 data/npcs.json에서 온다.

const Art := preload("res://scripts/art_util.gd")

signal talk_requested(npc: Area2D)

var npc_id := ""
var display_name := ""
var dialogue_path := ""
var body_color := Color(0.6, 0.6, 0.6)

var _inside := false
var _prompt: Label


func setup(info: Dictionary) -> void:
	npc_id = String(info["id"])
	display_name = String(info["name"])
	dialogue_path = String(info["dialogue"])
	var c: Array = info.get("color", [0.6, 0.6, 0.6])
	body_color = Color(float(c[0]), float(c[1]), float(c[2]))


func _ready() -> void:
	add_to_group("npc")
	collision_layer = 0
	collision_mask = 2

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(44, 34)
	shape.shape = rect
	add_child(shape)

	# 몸과 머리(임시 그림)
	var body := ColorRect.new()
	body.size = Vector2(10, 14)
	body.position = Vector2(-5, -3)
	body.color = body_color
	add_child(body)
	var head := ColorRect.new()
	head.size = Vector2(8, 8)
	head.position = Vector2(-4, -11)
	head.color = body_color.lightened(0.25)
	add_child(head)

	var art := Art.sprite("npc_" + npc_id, Vector2(0, -2))
	if art != null:
		body.visible = false
		head.visible = false
		add_child(art)

	_prompt = Label.new()
	_prompt.text = "[E] %s" % display_name
	_prompt.position = Vector2(-34, -30)
	_prompt.add_theme_font_size_override("font_size", 9)
	_prompt.visible = false
	add_child(_prompt)

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		_inside = true
		_prompt.visible = true


func _on_body_exited(body: Node) -> void:
	if body.is_in_group("player"):
		_inside = false
		_prompt.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if _inside and event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		talk_requested.emit(self)
