extends CanvasLayer
## 대화 화면(플레이스홀더). 옛 컴퓨터 창 모양의 대화 상자: 제목 줄에 말하는 사람, 아래에 대사와 선택지.
## 진행 로직은 dialogue_runner.gd가 맡고, 이 화면은 보여 주고 입력을 받는다.
##
## 조작: Enter/Space 다음(글자가 나오는 중이면 한 번에 모두 표시)   ↑↓ 선택   1~9 바로 선택
##       선택지에 '수첩의 단서를 보여 준다'가 있으면 단서를 골라 상대에게 보여 줄 수 있다   Esc 대화 나가기(증거 고르는 중이면 뒤로)

signal finished

const DialogueRunner := preload("res://scripts/dialogue_runner.gd")
const UiKit := preload("res://scripts/ui_kit.gd")
const GameState := preload("res://scripts/game_state.gd")

enum State { TYPING, WAIT, CHOICE, EVIDENCE, ENDED }

const CHARS_PER_SECOND := 45.0
const PRESENT_LABEL := "[수첩의 단서를 보여 준다]"

var runner
var bridge
var state: int = State.ENDED
var speaker_name := ""         ## 말하는 사람이 없는 줄(상황 설명)일 때 보여 줄 기본 이름(대화 상대)

var _title: Label
var _text: Label
var _list: ItemList
var _hint: Label
var _typed := 0.0
var _busy := false             ## 다음 줄을 가져오는 중(입력 무시)
var _ended := false            ## finished 신호를 이미 보냈는가
var _evidence_ids: Array = []


func setup() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 25

	# 창 모양 상자: 바깥 테두리, 제목 줄, 안쪽 바탕
	var frame := ColorRect.new()
	frame.color = Color(0.82, 0.86, 0.95)
	frame.position = Vector2(10, 134)
	frame.size = Vector2(460, 128)
	add_child(frame)
	var body := ColorRect.new()
	body.color = Color(0.04, 0.05, 0.09, 0.97)
	body.position = Vector2(12, 136)
	body.size = Vector2(456, 124)
	add_child(body)
	var bar := ColorRect.new()
	bar.color = Color(0.16, 0.27, 0.58)
	bar.position = Vector2(12, 136)
	bar.size = Vector2(456, 14)
	add_child(bar)
	_title = UiKit.label(self, "", Vector2(18, 135), Vector2(380, 14), 10)
	UiKit.label(self, "X", Vector2(456, 135), Vector2(10, 14), 10)

	_text = UiKit.label(self, "", Vector2(20, 156), Vector2(440, 40), 11)
	_list = ItemList.new()
	_list.position = Vector2(20, 196)
	_list.size = Vector2(440, 50)
	_list.allow_search = false
	_list.add_theme_font_size_override("font_size", 10)
	_list.visible = false
	_list.item_activated.connect(func(i): _confirm(i))
	add_child(_list)
	_hint = UiKit.label(self, "", Vector2(20, 246), Vector2(440, 12), 8, HORIZONTAL_ALIGNMENT_RIGHT)
	_hint.modulate = Color(0.55, 0.58, 0.68)


## 대화를 시작한다. (코루틴 아님: 첫 줄을 가져온 뒤 화면을 갱신한다)
func start(the_speaker: String, resource: Resource, game_bridge: RefCounted, cue: String = "start") -> void:
	speaker_name = the_speaker
	bridge = game_bridge
	runner = DialogueRunner.new(resource, game_bridge)
	_busy = true
	await runner.start(cue)
	_busy = false
	_show_line()


# ---------------------------------------------------------------- 화면 갱신

func _show_line() -> void:
	if runner.finished:
		_end()
		return
	var line = runner.line
	_title.text = line.character if line.character != "" else speaker_name
	_text.text = line.text
	_text.visible_characters = 0
	_typed = 0.0
	_list.visible = false
	state = State.TYPING
	_update_hint()


func _process(delta: float) -> void:
	if state != State.TYPING:
		return
	_typed += CHARS_PER_SECOND * delta
	var shown := int(_typed)
	_text.visible_characters = shown
	if shown >= _text.text.length():
		_finish_typing()


func _finish_typing() -> void:
	_text.visible_characters = -1
	# 선택지가 있는 줄(대화 메뉴)에서만 선택지를 보여 준다. 증거 제시 항목도 그 메뉴에 덧붙인다.
	if runner.has_responses():
		_show_choices()
	else:
		state = State.WAIT
	_update_hint()


func _show_choices() -> void:
	_list.clear()
	for r in runner.allowed_responses():
		_list.add_item(r.text)
	if runner.can_present():
		_list.add_item(PRESENT_LABEL)
	_list.visible = true
	_list.select(0)
	_list.grab_focus()
	state = State.CHOICE


func _show_evidence_list() -> void:
	_list.clear()
	_evidence_ids.clear()
	for c in GameState.get_book().collected():
		_evidence_ids.append(c["id"])
		_list.add_item("[%s] %s" % [c["type"], c["source"]])
	_list.visible = true
	_list.select(0)
	_list.grab_focus()
	state = State.EVIDENCE
	_update_hint()


func _update_hint() -> void:
	match state:
		State.TYPING:
			_hint.text = "Enter 모두 보기     Esc 나가기"
		State.WAIT:
			_hint.text = "Enter 다음     Esc 나가기"
		State.CHOICE:
			_hint.text = "↑↓ 선택     Enter 결정     Esc 나가기"
		State.EVIDENCE:
			_hint.text = "보여 줄 단서를 고르세요     Enter 보여 주기     Esc 뒤로"
		_:
			_hint.text = ""


# ---------------------------------------------------------------- 입력

func _input(event: InputEvent) -> void:
	if state == State.ENDED or not (event is InputEventKey) or not event.pressed or event.echo:
		return
	if handle_key(event.keycode):
		get_viewport().set_input_as_handled()


## 키 입력을 처리한다. 처리했으면 true. (테스트에서도 직접 호출한다)
func handle_key(code: int) -> bool:
	if _busy or state == State.ENDED:
		return false
	var is_enter := code == KEY_ENTER or code == KEY_KP_ENTER or code == KEY_SPACE
	match state:
		State.TYPING:
			if is_enter:
				_finish_typing()
				return true
		State.WAIT:
			if is_enter:
				_advance()
				return true
		State.CHOICE, State.EVIDENCE:
			if is_enter:
				var sel := _list.get_selected_items()
				if not sel.is_empty():
					_confirm(sel[0])
				return true
			if code >= KEY_1 and code <= KEY_9:
				var index := code - KEY_1
				if index < _list.item_count:
					_list.select(index)
					_confirm(index)
				return true
	if code == KEY_ESCAPE:
		if state == State.EVIDENCE:
			_show_choices()
			_update_hint()
		else:
			_end()
		return true
	return false


func _advance() -> void:
	_busy = true
	await runner.advance()
	_busy = false
	_show_line()


## 선택지/증거 목록에서 index번째를 고른다.
func _confirm(index: int) -> void:
	if _busy:
		return
	if state == State.CHOICE:
		var responses: Array = runner.allowed_responses()
		if index < responses.size():
			_busy = true
			await runner.choose(index)
			_busy = false
			_show_line()
		else:
			_show_evidence_list()   # 마지막 항목: 수첩의 단서를 보여 준다
	elif state == State.EVIDENCE:
		if index >= 0 and index < _evidence_ids.size():
			_busy = true
			await runner.present(_evidence_ids[index])
			_busy = false
			_show_line()


func _end() -> void:
	if _ended:
		return
	_ended = true
	state = State.ENDED
	_list.visible = false
	finished.emit()
