extends Node

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	GameManager.save_path = "user://smoke_savegame.json"
	var save_file := ProjectSettings.globalize_path(GameManager.save_path)
	GameManager.current_act = 1
	GameManager.player_choices.clear()
	GameManager.memory_fragments_collected.clear()
	GameManager.directives = [true, true, true, true, true]
	GameManager.ethics_cracks = 0
	var main: Node = load("res://Assets/Scenes/Main.tscn").instantiate()
	get_tree().root.add_child(main)
	await get_tree().process_frame
	var library := GameManager.get_node("Library")
	var elias := library.get_node("Elias")
	elias.interact()
	assert(GameManager.memory_fragments_collected.has("elias_discovery"))
	library.get_node("DialogueUI")._on_truth_pressed()
	assert(GameManager.get_choice_count("truth") == 1)
	library.get_node("CircuitBreakerPanel").interact()
	assert(GameManager.ethics_cracks == 1)
	var puzzle := library.get_node("CircuitPuzzleUI")
	puzzle._select_wire("azul")
	puzzle._on_repair_pressed()
	puzzle._select_wire("verde")
	puzzle._on_repair_pressed()
	assert(puzzle.is_completed())
	await get_tree().create_timer(1.2).timeout
	assert(GameManager.current_act == 2)
	assert(GameManager.has_node("MetroStation"))
	DirAccess.remove_absolute(save_file)
	print("SMOKE_OK: biblioteca, escolha, circuito, persistência e metrô")
	get_tree().quit(0)
