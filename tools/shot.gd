extends SceneTree
## 화면 캡처 도구(개발용): 장면을 띄워 몇 프레임 뒤의 화면을 PNG로 저장하고 종료한다.
## 창이 잠깐 열린다(헤드리스에서는 그림이 안 그려지므로 일반 실행으로).
##
## 사용 예:
##   godot --path game -s tools/shot.gd -- out=C:/경로/a.png scene=res://scenes/world1.tscn tx=20 ty=19 night=1
## 인자: out(저장 경로, 필수), scene(기본 세계 1), frames(기다릴 프레임, 기본 40),
##       tx, ty(플레이어를 놓을 칸 좌표. 카메라가 따라가서 그 주변이 찍힌다), night(1이면 밤)

var args := {}


func _init() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := String(a).split("=", true, 1)
		if kv.size() == 2:
			args[kv[0]] = kv[1]
	_run()


func _run() -> void:
	var scene_path: String = args.get("scene", "res://scenes/world1.tscn")
	var scene: Node = load(scene_path).instantiate()
	if args.has("night") and scene.has_method("set_time_of_day"):
		scene.set_time_of_day("night" if args["night"] == "1" else "day")
	root.add_child(scene)
	current_scene = scene
	for i in 3:
		await process_frame

	if args.has("tx") and scene.get("player") != null:
		var p: Node2D = scene.player
		p.global_position = Vector2(float(args["tx"]) * 16.0 + 8.0, (float(args.get("ty", "19")) + 1.0) * 16.0 - 12.0)
		p.velocity = Vector2.ZERO
		for cam in p.get_children():
			if cam is Camera2D:
				cam.position_smoothing_enabled = false
				cam.reset_smoothing()
	# 안내 창이 떠 있으면 닫는다
	if scene.get("_guide") != null and not args.has("ui"):
		scene._close_guide()

	match String(args.get("ui", "")):
		"pause":
			scene._open_pause()
		"guide":
			scene._show_guide()
		"notebook":
			scene._open_notebook()
		"title":
			pass
		"talk":
			for npc in get_nodes_in_group("npc"):
				scene._on_npc_talk(npc)
				break
	var n := int(args.get("frames", "40"))
	for i in n:
		await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var out: String = args.get("out", "")
	if out == "":
		push_error("out=경로 를 지정하세요")
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute(out.get_base_dir())
	var err := img.save_png(out)
	print("저장: ", out, "  크기 ", img.get_size(), "  결과 ", err)
	quit(0 if err == OK else 1)
