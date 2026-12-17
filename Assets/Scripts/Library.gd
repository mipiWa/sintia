extends Node3D

func _ready() -> void:
	$CircuitPuzzleUI.puzzle_solved.connect(_on_puzzle_solved)

func _on_puzzle_solved() -> void:
	$CircuitPuzzleUI.deactivate()
	await get_tree().create_timer(1.0).timeout
	GameManager.load_metro()
