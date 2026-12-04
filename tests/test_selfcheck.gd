extends SceneTree
## 자체 점검(self_check.gd) 테스트: godot --headless --path game -s tests/test_selfcheck.gd

const SelfCheck := preload("res://scripts/self_check.gd")

var fails := 0


func check(name: String, ok: bool, detail: String = "") -> void:
	print(("통과 " if ok else "실패 "), name, "  ", detail)
	if not ok:
		fails += 1


func _init() -> void:
	await process_frame
	await process_frame
	var problems: Array = SelfCheck.check_files()
	check("필요한 파일과 장면이 모두 있음", problems.is_empty(), str(problems))
	check("--selfcheck 옵션이 없으면 점검 모드가 아님", not SelfCheck.requested())

	# 점검 목록이 실제 파일 구성과 어긋나지 않는지(새 파일을 추가하고 목록을 안 고친 경우를 잡는다)
	for path in SelfCheck.JSON_FILES:
		check("점검 목록의 파일이 존재: " + path, FileAccess.file_exists(path))
	for path in SelfCheck.SCENES:
		check("점검 목록의 장면이 존재: " + path, ResourceLoader.exists(path))

	var preset := FileAccess.open("res://export_presets.cfg", FileAccess.READ)
	check("내보내기 설정 파일이 있음", preset != null)
	if preset != null:
		var text := preset.get_as_text()
		check("배포용 내보내기에 맵 파일(.txt) 포함 설정이 있음", text.contains("data/world1/*.txt"))
		check("배포용 내보내기에 데이터(.json) 포함 설정이 있음", text.contains("data/*.json"))
		check("배포용 프리셋이 있음", text.contains('name="Windows Release"'))

	print("결과: ", "전체 통과" if fails == 0 else "실패 %d건" % fails)
	quit(fails)
