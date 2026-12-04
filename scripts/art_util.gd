extends RefCounted
## 그림 파일 불러오기 도우미. 파일이 없으면 null을 돌려줘서 호출한 쪽이 단색 그림을 그대로 쓴다.

const DIR := "res://art/world1/"


static func tex(file_name: String) -> Texture2D:
	var path := DIR + file_name + ".png"
	if ResourceLoader.exists(path):
		return load(path) as Texture2D
	return null


## 그림 스프라이트를 만든다. 없으면 null. 가운데 기준, 위치는 center.
static func sprite(file_name: String, center: Vector2, hframes: int = 1) -> Sprite2D:
	var t := tex(file_name)
	if t == null:
		return null
	var s := Sprite2D.new()
	s.texture = t
	s.hframes = hframes
	s.position = center
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return s
