extends RefCounted
## 자체 점검: 필요한 데이터·맵·장면이 실행 파일 안에 모두 들어 있고 불러와지는지 확인한다.
## 실행: 세계 예측기.exe --headless -- --selfcheck   (끝나면 스스로 종료. 마지막 줄이 "SELFCHECK OK"면 정상)
## 내보내기(exe) 설정에서 데이터 파일이 빠졌는지 확인하려고 만들었다.

const WorldData := preload("res://scripts/world_data.gd")
const ClueBook := preload("res://scripts/clue_book.gd")
const ReportLogic := preload("res://scripts/report_logic.gd")

const JSON_FILES := {
	"res://data/clues.json": 16,
	"res://data/enemies.json": 1,
	"res://data/inferences.json": 8,
	"res://data/report.json": 5,
	"res://data/world1/world.json": 1,
	"res://data/npcs.json": 2,
}
const ART_FILES := [
	"res://art/world1/sky_day.png",
	"res://art/world1/sky_night.png",
	"res://art/world1/far_day.png",
	"res://art/world1/mid_night.png",
	"res://art/world1/tiles_street.png",
	"res://art/world1/tiles_hospital.png",
	"res://assets/fonts/Galmuri11.ttf",
]
const SCENES := [
	"res://scenes/title.tscn",
	"res://scenes/world1.tscn",
	"res://scenes/gym.tscn",
	"res://scenes/main.tscn",
]


static func requested() -> bool:
	return OS.get_cmdline_user_args().has("--selfcheck")


## 문제 목록을 돌려준다(비어 있으면 정상). 장면 실행 점검은 호출한 쪽(title_ui)이 이어서 한다.
static func check_files() -> Array:
	var problems: Array = []
	for path in JSON_FILES:
		var f := FileAccess.open(path, FileAccess.READ)
		if f == null:
			problems.append("파일을 열 수 없음: " + path)
			continue
		var parsed: Variant = JSON.parse_string(f.get_as_text())
		if not (parsed is Dictionary) or (parsed as Dictionary).size() < int(JSON_FILES[path]):
			problems.append("내용이 올바르지 않음: " + path)

	var world := WorldData.load_world("res://data/world1/world.json")
	if world.is_empty() or world["zones"].size() < 2 or (world["cells"] as Dictionary).size() < 100:
		problems.append("세계 1 맵을 읽을 수 없음 (data/world1/*.txt)")

	if ClueBook.new().total() != 16:
		problems.append("단서 데이터가 16개가 아님")
	if ReportLogic.new().causes().size() != 4:
		problems.append("보고서 원인 후보가 4개가 아님")

	for path in ART_FILES:
		if not ResourceLoader.exists(path):
			problems.append("그림 파일 없음: " + path)

	for path in SCENES:
		if not ResourceLoader.exists(path):
			problems.append("장면 없음: " + path)
		elif load(path) == null:
			problems.append("장면을 불러올 수 없음: " + path)

	if not Engine.has_singleton("DialogueManager"):
		problems.append("DialogueManager가 로드되지 않음")

	# 인물마다 대화 파일이 있고 'start' 분기가 있는지
	var nf := FileAccess.open("res://data/npcs.json", FileAccess.READ)
	if nf != null:
		var npcs: Variant = JSON.parse_string(nf.get_as_text())
		if npcs is Dictionary:
			for ch in npcs:
				var path := String(npcs[ch].get("dialogue", ""))
				var res: Resource = load(path) if ResourceLoader.exists(path) else null
				if res == null:
					problems.append("대화 파일을 불러올 수 없음: " + path)
				elif not res.get("cues").has("start"):
					problems.append("대화 파일에 start 분기가 없음: " + path)
	return problems
