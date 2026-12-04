extends RefCounted
## 대화 파일(.dialogue)이 우리 게임 상태를 읽고 바꾸는 통로.
## 대화 안에서 `[if has_clue("s1_f") /]`, `$> give_clue("s1_c")`처럼 이 객체의 함수를 부른다.
## 대화 중 일어난 일(얻은 단서, 열린 지름길)은 기록해 두었다가 대화가 끝나면 화면에 알려 준다.

const GameState := preload("res://scripts/game_state.gd")

## 대화로 얻는 상태에 대한 안내 문구 (없는 이름은 안내하지 않는다)
const FLAG_MESSAGES := {
	"elder_key": "노인에게 열쇠를 받았다. (배전소 쪽 지하 창고 열쇠)",
	"nurse_trust": "간호사가 당신을 믿기 시작했다.",
}

var gained_clues: Array = []     ## 이번 대화에서 새로 얻은 단서 id
var gained_flags: Array = []     ## 이번 대화에서 새로 생긴 상태 이름


func has_clue(id: String) -> bool:
	return GameState.get_book().has(id)


func clue_count() -> int:
	return GameState.get_book().count()


func give_clue(id: String) -> void:
	if GameState.get_book().collect(id):
		gained_clues.append(id)


func has_flag(flag: String) -> bool:
	return GameState.has_flag(flag)


## 죽어도 유지되는 상태(열쇠로 연 지름길 등)를 켠다.
func set_permanent_flag(flag: String) -> void:
	if not GameState.has_flag(flag):
		gained_flags.append(flag)
	GameState.set_flag(flag, true)


## 이번 판에서만 유지되는 상태를 켠다.
func set_run_flag(flag: String) -> void:
	GameState.set_flag(flag, false)


## 대화가 끝난 뒤 화면에 보여 줄 안내 문구 목록
func summary_lines() -> Array:
	var lines: Array = []
	var book = GameState.get_book()
	if not gained_clues.is_empty():
		var names: Array = []
		for id in gained_clues:
			names.append(book.all[id]["source"])
		lines.append("단서 획득: %s   (%d/%d)" % [", ".join(names), book.count(), book.total()])
	for flag in gained_flags:
		if FLAG_MESSAGES.has(flag):
			lines.append(FLAG_MESSAGES[flag])
	return lines
