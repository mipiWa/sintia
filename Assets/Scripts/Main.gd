extends Node

func _ready() -> void:
	if GameManager.current_act >= 2:
		GameManager.load_metro()
	else:
		GameManager.load_library()
