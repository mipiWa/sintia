extends Node3D

# Lógica da cena da Biblioteca.
# Em modo de teste (smoke_test_mode), a transição para o metrô é suprimida
# para que o smoke test possa inspecionar o estado sem trocar de cena.

func _ready() -> void:
	$CircuitPuzzleUI.puzzle_solved.connect(_on_puzzle_solved)

func _on_puzzle_solved() -> void:
	$CircuitPuzzleUI.deactivate()
	if GameManager.smoke_test_mode:
		print("SMOKE: transição para o metrô suprimida em modo de teste.")
		return
	await get_tree().create_timer(1.0).timeout
	GameManager.load_metro()
