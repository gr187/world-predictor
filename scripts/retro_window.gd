extends Control
## 구형 컴퓨터 창 모양 상자: 그림자, 입체 테두리, 제목 줄(남청색 띠), 오른쪽 세 개의 작은 버튼.
## 안쪽 내용은 이 노드의 자식으로 놓는다. 내용 영역은 content_rect()로 얻는다.

const TITLE_H := 14

var title := ""
var show_buttons := true
var _title_label: Label


static func make(parent: Node, rect: Rect2, window_title: String = "", buttons: bool = true) -> Control:
	var w: Control = load("res://scripts/retro_window.gd").new()
	w.position = rect.position
	w.size = rect.size
	w.title = window_title
	w.show_buttons = buttons
	parent.add_child(w)
	return w


func set_title(text: String) -> void:
	title = text
	if _title_label != null:
		_title_label.text = text


## 창 안쪽(제목 줄 아래)의 영역. 이 노드 기준 좌표.
func content_rect() -> Rect2:
	return Rect2(4, TITLE_H + 4, size.x - 8, size.y - TITLE_H - 8)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_label = Label.new()
	_title_label.text = title
	_title_label.position = Vector2(8, 3)
	_title_label.size = Vector2(size.x - 60, 12)
	_title_label.add_theme_font_size_override("font_size", 10)
	_title_label.add_theme_color_override("font_color", Color(0.95, 0.97, 1.0))
	_title_label.add_theme_color_override("font_outline_color", Color(0.05, 0.1, 0.25))
	_title_label.add_theme_constant_override("outline_size", 2)
	add_child(_title_label)
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	# 그림자
	draw_rect(Rect2(3, 3, w, h), Color(0, 0, 0, 0.45))
	# 바깥 검은 테두리 + 입체 테두리
	draw_rect(Rect2(0, 0, w, h), Color(0.04, 0.05, 0.09))
	draw_rect(Rect2(1, 1, w - 2, h - 2), Color(0.78, 0.84, 0.92))          # 밝은 쪽(위·왼)
	draw_rect(Rect2(2, 2, w - 3, h - 3), Color(0.28, 0.34, 0.46))          # 어두운 쪽(아래·오른)
	draw_rect(Rect2(2, 2, w - 4, h - 4), Color(0.58, 0.66, 0.78))          # 창 테두리 면
	# 안쪽 바탕(움푹)
	var c := content_rect()
	draw_rect(Rect2(c.position - Vector2(1, 1), c.size + Vector2(2, 2)), Color(0.28, 0.34, 0.46))
	draw_rect(c, Color(0.05, 0.07, 0.12, 0.97))
	# 제목 줄: 왼쪽에서 오른쪽으로 밝아지는 띠(계단식)
	var steps := 12
	for i in steps:
		var t := float(i) / float(steps - 1)
		var col := Color(0.14, 0.24, 0.52).lerp(Color(0.36, 0.56, 0.86), t)
		var x0 := 3.0 + (w - 6.0) * float(i) / float(steps)
		draw_rect(Rect2(x0, 3, (w - 6.0) / float(steps) + 1.0, TITLE_H - 1), col)
	# 제목 줄 아래 가는 줄
	draw_rect(Rect2(3, TITLE_H + 2, w - 6, 1), Color(0.04, 0.05, 0.09))
	if show_buttons:
		for i in 3:
			var bx := w - 14.0 - 12.0 * float(2 - i)
			_small_button(Vector2(bx, 5), i)


func _small_button(at: Vector2, kind: int) -> void:
	draw_rect(Rect2(at, Vector2(10, 9)), Color(0.04, 0.05, 0.09))
	draw_rect(Rect2(at + Vector2(1, 1), Vector2(8, 7)), Color(0.82, 0.87, 0.94))
	draw_rect(Rect2(at + Vector2(2, 2), Vector2(7, 6)), Color(0.38, 0.44, 0.56))
	draw_rect(Rect2(at + Vector2(2, 2), Vector2(6, 5)), Color(0.66, 0.73, 0.84))
	var ink := Color(0.08, 0.1, 0.18)
	match kind:
		0:
			draw_rect(Rect2(at + Vector2(3, 6), Vector2(4, 1)), ink)         # 최소화
		1:
			draw_rect(Rect2(at + Vector2(3, 3), Vector2(4, 3)), ink)         # 최대화
			draw_rect(Rect2(at + Vector2(4, 4), Vector2(2, 1)), Color(0.66, 0.73, 0.84))
		2:
			draw_line(at + Vector2(3.5, 3.5), at + Vector2(7.5, 6.5), ink, 1.0)  # 닫기
			draw_line(at + Vector2(7.5, 3.5), at + Vector2(3.5, 6.5), ink, 1.0)
