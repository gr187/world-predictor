extends SceneTree
## 대화 시스템 테스트: 진행 로직(runner), 대화 내용 검증, 화면 흐름.
## 대화 파일을 추가·수정했다면 먼저 `godot --headless --import --path game`를 한 번 실행해야 한다.
## godot --headless --path game -s tests/test_dialogue.gd

const GameState := preload("res://scripts/game_state.gd")
const DialogueBridge := preload("res://scripts/dialogue_bridge.gd")
const DialogueRunner := preload("res://scripts/dialogue_runner.gd")

const ELDER := "res://data/dialogue/elder.dialogue"
const NURSE := "res://data/dialogue/nurse.dialogue"

var fails := 0
var done := false


func check(name: String, ok: bool, detail: String = "") -> void:
	print(("통과 " if ok else "실패 "), name, "  ", detail)
	if not ok:
		fails += 1


func _init() -> void:
	await process_frame
	await process_frame
	await _run()
	check("끝까지 실행됨", done)
	print("결과: ", "전체 통과" if fails == 0 else "실패 %d건" % fails)
	quit(fails)


func frames(n: int) -> void:
	for i in n:
		await physics_frame


## 대사를 모두 읽으며(선택지가 나올 때까지) 진행한다. 읽은 대사 목록을 돌려준다.
func read_until_choice(runner) -> Array:
	var said: Array = []
	var guard := 0
	while not runner.finished and not runner.has_responses() and guard < 40:
		said.append(runner.line.text)
		await runner.advance()
		guard += 1
	if not runner.finished:
		said.append(runner.line.text)   # 선택지가 달린 줄의 대사
	return said


## 텍스트로 대화 리소스를 만든다(분기 구성이 다른 대화를 시험하려고)
func DialogueManager_create(text: String) -> Resource:
	return root.get_node("DialogueManager").create_resource_from_text(text)


func response_texts(runner) -> Array:
	var t: Array = []
	for r in runner.allowed_responses():
		t.append(r.text)
	return t


func index_of(runner, begins: String) -> int:
	var texts := response_texts(runner)
	for i in texts.size():
		if String(texts[i]).begins_with(begins):
			return i
	return -1


func fresh_runner(path: String):
	GameState.reset()
	var bridge = DialogueBridge.new()
	var runner = DialogueRunner.new(load(path), bridge)
	await runner.start("start")
	return runner


func _run() -> void:
	# ---------------------------------------------------------------- 대화 파일 내용 검증
	for path in [ELDER, NURSE]:
		var res = load(path)
		check("대화 파일을 불러옴: " + path.get_file(), res != null)
		check("'start'와 'talk' 분기가 있음", res.cues.has("start") and res.cues.has("talk"))
		check("증거 제시 기본 반응(show_default)이 있음", res.cues.has("show_default"))

	# 대화 파일이 부르는 단서·보여 줄 단서 id가 실제 단서인가 (오타를 잡는다)
	var book := preload("res://scripts/clue_book.gd").new()
	var typo: Array = []
	for path in [ELDER, NURSE]:
		var text := FileAccess.get_file_as_string(path)
		var rx := RegEx.new()
		rx.compile('(?:give_clue|has_clue)\\("([^"]+)"\\)')
		for m in rx.search_all(text):
			if not book.all.has(m.get_string(1)):
				typo.append(path.get_file() + ":" + m.get_string(1))
		var rx2 := RegEx.new()
		rx2.compile("~ show_(s1_[a-p])")
		for m in rx2.search_all(text):
			if not book.all.has(m.get_string(1)):
				typo.append(path.get_file() + ":show_" + m.get_string(1))
	check("대화 파일의 단서 id가 모두 실제 단서", typo.is_empty(), str(typo))

	# ---------------------------------------------------------------- 노인
	var runner = await fresh_runner(ELDER)
	check("노인: 첫 대사에 인물 이름과 내용", runner.line != null and runner.line.character == "노인" and runner.line.text.begins_with("누, 누구야"))
	var said: Array = await read_until_choice(runner)
	check("노인: 처음 만나면 몇 줄 이야기한 뒤 대화 메뉴가 나옴", said.size() >= 4 and runner.has_responses(), "%d줄" % said.size())
	check("노인: 이야기를 듣는 동안 증언 단서(c)를 얻음", GameState.get_book().has("s1_c"))
	check("노인: 대화 메뉴 선택지 3개", response_texts(runner).size() == 3, str(response_texts(runner)))
	check("노인: 단서가 하나(c)뿐이어도 증거 제시를 할 수 있음", runner.can_present())
	check("노인: 처음에는 열쇠가 없음", not GameState.has_flag("elder_key"))

	# 엉뚱한 증거: 기본 반응, 열쇠 없음
	await runner.present("s1_c")
	check("노인: 관련 없는 증거는 기본 반응", runner.line.text.begins_with("그게 뭔데"))
	var after_wrong: Array = await read_until_choice(runner)
	check("노인: 기본 반응 뒤 대화 메뉴로 돌아옴", runner.has_responses())
	check("노인: 엉뚱한 증거로는 열쇠를 못 받음", not GameState.has_flag("elder_key"))

	# 맞는 증거: 멈춘 차량(i)
	GameState.get_book().collect("s1_i")
	await runner.present("s1_i")
	check("노인: 멈춘 차량(i)을 보여 주면 반응", runner.line.character == "노인" and runner.line.text.contains("차량"))
	await read_until_choice(runner)
	check("노인: 맞는 증거로 열쇠(영구 지름길)를 받음", GameState.permanent_flags.has("elder_key") and not GameState.run_flags.has("elder_key"))
	check("노인: 열쇠를 받은 뒤 대화 메뉴로 돌아옴", runner.has_responses())

	# 다시 보여 주면 중복으로 주지 않음
	await runner.present("s1_i")
	check("노인: 같은 증거를 또 보여 주면 이미 봤다는 반응", runner.line.text.contains("이미"))

	# 대화 메뉴의 다른 선택지와 종료
	await read_until_choice(runner)
	var ask_index := index_of(runner, "그날 일을")
	check("노인: '그날 일을 더 묻는다' 선택지가 있음", ask_index >= 0)
	await runner.choose(ask_index)
	check("노인: 선택하면 해당 대답이 나옴", runner.line.text.contains("번쩍한 건"))
	await read_until_choice(runner)
	await runner.choose(index_of(runner, "그만 간다"))
	check("노인: '그만 간다'를 고르면 대화가 끝남", runner.finished and runner.line == null)

	# 다시 말을 걸면 상태에 맞는 인사
	var bridge2 = DialogueBridge.new()
	var again = DialogueRunner.new(load(ELDER), bridge2)
	await again.start("start")
	check("노인: 열쇠를 준 뒤 다시 만나면 열쇠 얘기", again.line.text.contains("열쇠"))
	check("노인: 다시 만나도 단서는 중복으로 얻지 않음", bridge2.gained_clues.is_empty())

	# 단서만 얻고 열쇠는 없는 상태에서 다시 만나기
	GameState.reset()
	GameState.get_book().collect("s1_c")
	var again2 = DialogueRunner.new(load(ELDER), DialogueBridge.new())
	await again2.start("start")
	check("노인: 이미 이야기를 들었지만 열쇠는 없으면 그에 맞는 인사", again2.line.text.contains("못 미더운"))

	# ---------------------------------------------------------------- 간호사
	runner = await fresh_runner(NURSE)
	check("간호사: 첫 대사", runner.line.character == "간호사" and runner.line.text.begins_with("거기 서요"))
	await read_until_choice(runner)
	check("간호사: 대화하면 증언 단서(g)를 얻음", GameState.get_book().has("s1_g"))
	check("간호사: 대화 메뉴 선택지 3개", response_texts(runner).size() == 3)
	await runner.present("s1_g")
	check("간호사: 관련 없는 증거는 기본 반응", runner.line.text.contains("잘 아는 물건은 아니"))
	await read_until_choice(runner)
	GameState.get_book().collect("s1_h")
	await runner.present("s1_h")
	check("간호사: 점검표(h)를 보여 주면 반응", runner.line.text.contains("점검표"))
	await read_until_choice(runner)
	check("간호사: 점검표를 보여 주면 신뢰 상태가 켜짐", GameState.permanent_flags.has("nurse_trust"))

	# ---------------------------------------------------------------- 증거 제시 가능 조건
	# (대화를 시작하면 증언 단서를 얻으므로, 아직 시작하지 않은 상태로 확인한다)
	GameState.reset()
	var empty_runner = DialogueRunner.new(load(NURSE), DialogueBridge.new())
	check("단서가 하나도 없으면 증거 제시를 할 수 없음", not empty_runner.can_present())
	GameState.get_book().collect("s1_i")
	check("단서가 하나라도 있으면 증거 제시를 할 수 있음", empty_runner.can_present())
	var no_present_res: Resource = DialogueManager_create("~ start\n누군가: 안녕\n=> END")
	var plain_runner = DialogueRunner.new(no_present_res, DialogueBridge.new())
	check("증거 제시 분기(show_default)가 없는 대화는 증거 제시 불가", not plain_runner.can_present())

	# ---------------------------------------------------------------- 안내 문구
	GameState.reset()
	var b4 = DialogueBridge.new()
	b4.give_clue("s1_c")
	b4.give_clue("s1_c")
	b4.set_permanent_flag("elder_key")
	b4.set_permanent_flag("elder_key")
	check("같은 단서·상태는 한 번만 기록", b4.gained_clues == ["s1_c"] and b4.gained_flags == ["elder_key"])
	var lines: Array = b4.summary_lines()
	check("안내 문구: 단서 획득과 열쇠", lines.size() == 2 and lines[0].begins_with("단서 획득: 노인 생존자") and lines[1].contains("열쇠"))
	check("안내 문구가 없는 상태는 알리지 않음", DialogueBridge.new().summary_lines().is_empty())

	await _test_ui_flow()
	done = true


# ---------------------------------------------------------------- 화면 흐름 (맵에서 인물에게 말 걸기)

func _test_ui_flow() -> void:
	GameState.reset()
	var main = load("res://scenes/world1.tscn").instantiate()
	root.add_child(main)
	current_scene = main
	await frames(4)
	var player: CharacterBody2D = main.player

	var elder: Area2D = null
	for n in get_nodes_in_group("npc"):
		if n.npc_id == "elder":
			elder = n
	check("맵에 노인이 있음", elder != null and elder.display_name == "노인 생존자")

	# 말 걸기
	player.global_position = elder.global_position + Vector2(0, 4)
	await frames(6)
	var ev := InputEventAction.new()
	ev.action = "interact"
	ev.pressed = true
	Input.parse_input_event(ev)
	await frames(4)
	var ui = main.get_node_or_null("DialogueUI")
	check("E를 누르면 대화 화면이 열리고 게임이 멈춤", ui != null and paused)
	check("제목 줄에 말하는 사람이 표시됨", ui._title.text == "노인")
	check("처음에는 글자가 하나씩 나오는 중", ui.state == ui.State.TYPING)

	ui.handle_key(KEY_ENTER)
	check("Enter로 한 줄을 한 번에 표시", ui.state == ui.State.WAIT and ui._text.visible_characters == -1)
	ui.handle_key(KEY_ENTER)
	await frames(4)
	check("다음 줄로 넘어감", ui._text.text.contains("아, 사람이군"))

	# 대화 메뉴가 나올 때까지 읽기
	var guard := 0
	while ui.state != ui.State.CHOICE and guard < 20:
		ui.handle_key(KEY_ENTER)
		await frames(3)
		guard += 1
	check("대화 메뉴(선택지)가 나옴", ui.state == ui.State.CHOICE)
	check("선택지: 3개 + 증거 제시", ui._list.item_count == 4 and ui._list.get_item_text(3) == ui.PRESENT_LABEL, str(ui._list.item_count))

	# 증거 제시: 수첩의 단서를 고르기
	GameState.get_book().collect("s1_i")
	ui.handle_key(KEY_4)
	await frames(3)
	check("증거 제시를 고르면 수첩의 단서 목록이 나옴", ui.state == ui.State.EVIDENCE and ui._list.item_count == GameState.get_book().count())
	ui.handle_key(KEY_ESCAPE)
	check("증거 목록에서 Esc는 대화 메뉴로 돌아감(대화를 끝내지 않음)", ui.state == ui.State.CHOICE and paused)
	ui.handle_key(KEY_4)
	await frames(2)
	var idx := -1
	for i in ui._evidence_ids.size():
		if ui._evidence_ids[i] == "s1_i":
			idx = i
	ui._list.select(idx)
	ui.handle_key(KEY_ENTER)
	await frames(4)
	check("맞는 증거를 보여 주면 노인이 차량을 보고 반응", ui._title.text == "노인" and ui._text.text.contains("차량"), ui._text.text)

	# 끝까지 읽고 대화 메뉴에서 나가기
	guard = 0
	while ui.state != ui.State.CHOICE and guard < 20:
		ui.handle_key(KEY_ENTER)
		await frames(3)
		guard += 1
	check("증거 제시 후 열쇠(영구 지름길)를 받음", GameState.permanent_flags.has("elder_key"))
	ui.handle_key(KEY_3)   # 그만 간다
	await frames(4)
	check("'그만 간다'로 대화가 끝나고 게임이 다시 움직임", main.get_node_or_null("DialogueUI") == null or main.get_node("DialogueUI").is_queued_for_deletion())
	check("대화 후 게임 재개", not paused)
	check("얻은 단서와 열쇠 안내가 화면에 나옴", main.toast.text.contains("단서 획득: 노인 생존자") and main.toast.text.contains("열쇠"), main.toast.text)
	check("대화로 얻은 단서가 수첩에 들어옴", GameState.get_book().has("s1_c"))

	# Esc로 도중에 나가기
	await frames(2)
	player.global_position = elder.global_position + Vector2(0, 4)
	await frames(6)
	Input.parse_input_event(ev)
	await frames(4)
	var ui2 = main.get_node_or_null("DialogueUI")
	check("다시 말을 걸 수 있음", ui2 != null and paused)
	ui2.handle_key(KEY_ESCAPE)
	await frames(4)
	check("Esc로 대화를 도중에 끝낼 수 있음", not paused)

	check("대화가 끝나면 대화 상태가 정리됨", main._dialogue == null)

	# 대화 중에 Esc를 눌러도 일시정지 메뉴가 겹쳐 열리지 않는다
	player.global_position = elder.global_position + Vector2(0, 4)
	await frames(6)
	Input.parse_input_event(ev)
	await frames(4)
	var esc := InputEventKey.new()
	esc.keycode = KEY_ESCAPE
	esc.physical_keycode = KEY_ESCAPE
	esc.pressed = true
	Input.parse_input_event(esc)
	await frames(4)
	check("대화 중 Esc는 일시정지 메뉴가 아니라 대화만 끝냄", main._pause == null and main._dialogue == null and not paused)
