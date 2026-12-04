extends RefCounted
## 대화 진행 로직(화면과 분리). Dialogue Manager로 한 줄씩 가져오고, 선택과 증거 제시를 처리한다.
##
## 대화 파일 규칙
##   ~ start            대화를 시작하는 분기 (필수)
##   ~ show_default     수첩의 단서를 보여 줬을 때 기본 반응 (있으면 '증거 제시'를 쓸 수 있다)
##   ~ show_<단서 id>   그 단서를 보여 줬을 때의 반응 (예: ~ show_s1_i). 없으면 show_default
## 각 분기는 끝에 `=> talk` 같은 점프나 `=> END`로 이어진다.
##
## 모든 진행 함수는 `await`로 부른다.

const EVIDENCE_PREFIX := "show_"
const EVIDENCE_DEFAULT := "show_default"

var resource: Resource
var bridge: RefCounted
var line = null              ## 지금 보여 줄 DialogueLine. 대화가 끝났으면 null
var finished := false

var _manager: Object


func _init(dialogue_resource: Resource, game_bridge: RefCounted) -> void:
	resource = dialogue_resource
	bridge = game_bridge
	_manager = Engine.get_singleton("DialogueManager")


func start(cue: String = "start") -> void:
	await _go(cue)


func _go(cue: String) -> void:
	line = await _manager.get_next_dialogue_line(resource, cue, [bridge])
	finished = line == null


## 지금 고를 수 있는 선택지 (조건이 맞지 않는 것은 뺀다)
func allowed_responses() -> Array:
	var out: Array = []
	if line == null:
		return out
	for r in line.responses:
		if r.is_allowed:
			out.append(r)
	return out


func has_responses() -> bool:
	return not allowed_responses().is_empty()


## 선택지가 없는 줄에서 다음 줄로 넘어간다. 선택지가 있으면 아무것도 하지 않는다.
func advance() -> void:
	if line == null or has_responses():
		return
	await _go(line.next_id)


func choose(index: int) -> void:
	var options := allowed_responses()
	if index < 0 or index >= options.size():
		return
	await _go(options[index].next_id)


## 수첩의 단서를 보여 줄 수 있는가 (대화에 증거 제시 분기가 있고, 보여 줄 단서가 하나 이상)
func can_present() -> bool:
	return resource.cues.has(EVIDENCE_DEFAULT) and bridge.clue_count() > 0


func present(clue_id: String) -> void:
	var cue := EVIDENCE_PREFIX + clue_id
	if not resource.cues.has(cue):
		cue = EVIDENCE_DEFAULT
	await _go(cue)
