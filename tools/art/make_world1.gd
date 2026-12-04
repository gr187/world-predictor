extends SceneTree
## 세계 1 그림 만들기(개발용): 그림 파일(PNG)을 art/world1/ 에 저장한다.
## 실행: godot --headless --path game -s tools/art/make_world1.gd -- [배경|타일|캐릭터|소품|전부]
## 만든 PNG는 저장소에 올리고, 게임은 이 PNG를 불러 쓴다. (그림을 고치려면 이 도구를 고쳐 다시 실행)

const P := preload("res://tools/art/pixel.gd")
const Bg := preload("res://tools/art/backgrounds.gd")
const Tiles := preload("res://tools/art/tiles.gd")
const Decor := preload("res://tools/art/decor.gd")
const Hero := preload("res://tools/art/hero_concepts.gd")
const Hero2 := preload("res://tools/art/hero2.gd")
const Portrait := preload("res://tools/art/portrait.gd")
const Props := preload("res://tools/art/props.gd")
const Chars := preload("res://tools/art/characters.gd")

const OUT := "res://art/world1/"


func _init() -> void:
	var what := "전부"
	var a := OS.get_cmdline_user_args()
	if a.size() > 0:
		what = String(a[0])
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	if what == "전부" or what == "배경":
		_backgrounds()
	if what == "전부" or what == "타일":
		_tiles()
	if what == "전부" or what == "캐릭터":
		_save(Chars.player_sheet(), "player.png")
	if what == "전부" or what == "소품":
		_save(Decor.traffic_light(), "traffic_light.png")
		_save(Decor.power_pole(), "power_pole.png")
		_save(Decor.bus_shelter(), "bus_shelter.png")
		_save(Decor.electric_box(), "electric_box.png")
		_save(Decor.trash(), "trash.png")
		_save(Decor.shop(), "shop.png")
		_save(Decor.hospital_window(), "hospital_window.png")
		_save(Decor.hospital_lamp(), "hospital_lamp.png")
		_save(Decor.hospital_bed(), "hospital_bed.png")
		_save(Decor.iv_stand(), "iv_stand.png")
		_save(Decor.generator(), "generator.png")
		_save(Decor.wheelchair(), "wheelchair.png")
		_save(Decor.cabinet(), "cabinet.png")
		_save(Decor.cross_sign(), "cross_sign.png")
	if what == "소품미리보기":
		_preview_sheet(["traffic_light.png", "power_pole.png", "bus_shelter.png", "electric_box.png", "trash.png", "shop.png"], "prev_decor.png", 3)
	if what == "주인공시안":
		var out := "C:/Users/Sunny/Desktop/인공지능프로그래밍실습/_shots/hero_concepts.png"
		Hero.sheet(6).save_png(out)
		print("시안: ", out)
	if what == "주인공시안2":
		Hero2.sheet(6).save_png("C:/Users/Sunny/Desktop/인공지능프로그래밍실습/_shots/hero_concepts2.png")
	if what == "초상":
		Portrait.sheet(3).save_png("C:/Users/Sunny/Desktop/인공지능프로그래밍실습/_shots/portrait_a.png")
	if what == "전부" or what == "장치":
		_save(Props.elder(), "npc_elder.png")
		_save(Props.nurse(), "npc_nurse.png")
		_save(Props.robot(), "robot.png")
		_save(Props.lever_sheet(), "lever.png")
		_save(Props.door_tiles(), "door.png")
		_save(Props.lift_tile(), "lift.png")
		_save(Props.terminal(), "terminal.png")
		_save(Props.marker_sheet(), "marker.png")
	if what == "장치미리보기":
		_preview_sheet(["npc_elder.png", "npc_nurse.png", "robot.png", "lever.png", "door.png", "lift.png", "terminal.png", "marker.png"], "prev_props.png", 6)
	if what == "미리보기":
		_preview_backgrounds()
	if what == "타일미리보기" or what == "전부":
		_preview_sheet(["tiles_street.png", "tiles_hospital.png", "car_0.png", "car_1.png", "container.png"], "prev_tiles.png", 3)
	print("완료: ", what)
	quit(0)


## 배경 세 층을 겹치고 바닥 띠를 얹어, 게임 화면에서 어떻게 보일지 확인하는 그림(2배 확대).
func _preview_backgrounds() -> void:
	for night in [false, true]:
		var tag := "night" if night else "day"
		var img := P.new_image(480, 270)
		P.blit(img, Image.load_from_file(ProjectSettings.globalize_path(OUT + "sky_%s.png" % tag)), 0, 0)
		var far := Image.load_from_file(ProjectSettings.globalize_path(OUT + "far_%s.png" % tag))
		var mid := Image.load_from_file(ProjectSettings.globalize_path(OUT + "mid_%s.png" % tag))
		P.blit(img, far, -80, -30)
		P.blit(img, mid, -200, -30)
		P.rect(img, 0, 170, 480, 100, P.c(60, 62, 66) if not night else P.c(14, 22, 32))
		P.rect(img, 0, 170, 480, 3, P.c(118, 118, 114) if not night else P.c(40, 62, 80))
		img.resize(960, 540, Image.INTERPOLATE_NEAREST)
		var out := "C:/Users/Sunny/Desktop/인공지능프로그래밍실습/_shots/prev_bg_%s.png" % tag
		DirAccess.make_dir_recursive_absolute(out.get_base_dir())
		img.save_png(out)
		print("미리보기: ", out)


func _save(img: Image, name: String) -> void:
	var path := ProjectSettings.globalize_path(OUT + name)
	var err := img.save_png(path)
	print("  ", name, "  ", img.get_size(), "  ", "OK" if err == OK else "오류 %d" % err)


func _tiles() -> void:
	_save(Tiles.street_sheet(), "tiles_street.png")
	_save(Tiles.hospital_sheet(), "tiles_hospital.png")
	_save(Tiles.car(0), "car_0.png")
	_save(Tiles.car(1), "car_1.png")
	_save(Tiles.container(), "container.png")


## 여러 그림을 한 장에 세로로 이어 붙여(확대해서) 확인용 그림을 만든다.
func _preview_sheet(names: Array, out_name: String, scale: int) -> void:
	var imgs: Array = []
	var w := 0
	var h := 0
	for n in names:
		var im := Image.load_from_file(ProjectSettings.globalize_path(OUT + String(n)))
		if im == null:
			continue
		imgs.append(im)
		w = maxi(w, im.get_width())
		h += im.get_height() + 4
	var sheet := P.new_image(w, h, P.c(40, 90, 70))
	var y := 0
	for im in imgs:
		P.blit(sheet, im, 0, y)
		y += im.get_height() + 4
	sheet.resize(w * scale, h * scale, Image.INTERPOLATE_NEAREST)
	var out := "C:/Users/Sunny/Desktop/인공지능프로그래밍실습/_shots/" + out_name
	DirAccess.make_dir_recursive_absolute(out.get_base_dir())
	sheet.save_png(out)
	print("미리보기: ", out)


func _backgrounds() -> void:
	for night in [false, true]:
		var tag := "night" if night else "day"
		_save(Bg.sky(night), "sky_%s.png" % tag)
		_save(Bg.skyline(820, 40, 118, 22, 48, Bg.far_tone(night), 101), "far_%s.png" % tag)
		_save(Bg.skyline(1060, 36, 112, 26, 56, Bg.mid_tone(night), 202), "mid_%s.png" % tag)
