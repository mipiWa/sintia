extends Node

# Smoke test — fluxo central da Biblioteca sem troca de cena.
# Cobertura: interação com Elias, fragmento de memória, escolha ética
# (verdade), ACESSO NEGADO na 1ª tentativa, quebra deliberada da Diretiva 3
# (1ª fissura), reparo dos dois fios danificados (azul, verde) em qualquer
# ordem e resolução do puzzle.

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	GameManager.save_path = "user://smoke_savegame.json"
	var save_file := ProjectSettings.globalize_path(GameManager.save_path)
	GameManager.smoke_test_mode = true
	GameManager.reset_game()
	var library: Node = load("res://Assets/Scenes/Library.tscn").instantiate()
	add_child(library)
	await get_tree().process_frame

	var elias := library.get_node("Elias")
	elias.interact()
	assert(GameManager.memory_fragments_collected.has("elias_discovery"))

	library.get_node("DialogueUI")._on_truth_pressed()
	assert(GameManager.get_choice_count("truth") == 1)

	var panel := library.get_node("CircuitBreakerPanel")
	panel.interact()  # 1ª tentativa: ACESSO NEGADO, diretiva intacta
	assert(GameManager.ethics_cracks == 0)
	panel.interact()  # 2ª tentativa: quebra deliberada da Diretiva 3
	assert(GameManager.ethics_cracks == 1)

	var puzzle := library.get_node("CircuitPuzzleUI")
	puzzle._select_wire("azul")
	puzzle._on_repair_pressed()
	puzzle._select_wire("verde")
	puzzle._on_repair_pressed()
	assert(puzzle.is_completed())

	DirAccess.remove_absolute(save_file)
	print("SMOKE_OK: biblioteca, escolha, diretiva deliberada, circuito")
	get_tree().quit(0)
