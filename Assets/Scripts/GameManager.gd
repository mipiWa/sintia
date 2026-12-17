extends Node

# Gerenciador global do jogo — controla transições de cenas, estado do jogador
# e persistência de escolhas entre atos

var current_act: int = 1
var player_choices: Array[Dictionary] = []
var ethics_cracks: int = 0
var directives: Array[bool] = [true, true, true, true, true]
var memory_fragments_collected: Array[String] = []
var save_path := "user://savegame.json"

@export var library_scene: PackedScene
@export var metro_scene: PackedScene

var _current_scene: Node = null

signal act_changed(act_number: int)
signal scene_changed(scene_name: String)

func _ready() -> void:
	_load_game()
	print("GameManager inicializado. Ato atual: ", current_act)

func load_scene(scene: PackedScene) -> void:
	if _current_scene:
		_current_scene.queue_free()
	_current_scene = scene.instantiate()
	add_child(_current_scene)
	scene_changed.emit(_current_scene.name)
	print("Cena carregada: ", _current_scene.name)

func load_library() -> void:
	load_scene(library_scene)
	current_act = 1
	act_changed.emit(1)

func load_metro() -> void:
	load_scene(metro_scene)
	current_act = 2
	act_changed.emit(2)
	_save_game()

func record_choice(choice_type: String, context: String) -> void:
	player_choices.append({
		"type": choice_type,
		"context": context,
		"act": current_act,
		"timestamp": Time.get_ticks_msec()
	})
	print("Escolha registrada: ", choice_type, " em ", context)
	_save_game()

func record_crack(count: int) -> void:
	ethics_cracks = count
	print("Fissuras totais: ", count)
	_save_game()

func record_directive(index: int, intact: bool) -> void:
	if index >= 0 and index < directives.size():
		directives[index] = intact
		_save_game()

func add_memory_fragment(fragment_id: String) -> void:
	if not fragment_id in memory_fragments_collected:
		memory_fragments_collected.append(fragment_id)
		print("Fragmento coletado: ", fragment_id)
		_save_game()

func _save_game() -> void:
	var file := FileAccess.open(save_path, FileAccess.WRITE)
	if file == null:
		push_error("Falha ao salvar jogo: " + str(FileAccess.get_open_error()))
		return
	file.store_string(JSON.stringify({
		"version": 1,
		"current_act": current_act,
		"player_choices": player_choices,
		"ethics_cracks": ethics_cracks,
		"directives": directives,
		"memory_fragments_collected": memory_fragments_collected
	}))

func _load_game() -> void:
	if not FileAccess.file_exists(save_path):
		return
	var file := FileAccess.open(save_path, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary or parsed.get("version", 0) != 1:
		push_warning("Save incompatível ou corrompido; iniciando novo jogo.")
		return
	current_act = int(parsed.get("current_act", 1))
	ethics_cracks = int(parsed.get("ethics_cracks", 0))
	player_choices.assign(parsed.get("player_choices", []))
	memory_fragments_collected.assign(parsed.get("memory_fragments_collected", []))
	var saved_directives: Array = parsed.get("directives", [])
	if saved_directives.size() == directives.size():
		for i in directives.size():
			directives[i] = bool(saved_directives[i])

func get_choice_count(choice_type: String) -> int:
	var count := 0
	for choice in player_choices:
		if choice.get("type") == choice_type:
			count += 1
	return count
