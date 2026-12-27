extends CanvasLayer

# Controles de toque (Android): direcionais mapeiam para as ações
# move_left/right/forward/back; botões de ação chamam o player/análise.

func _ready() -> void:
	visible = OS.has_feature("mobile")
	_bind_direction($Controls/MoveLeft, "move_left")
	_bind_direction($Controls/MoveRight, "move_right")
	_bind_direction($Controls/MoveUp, "move_forward")
	_bind_direction($Controls/MoveDown, "move_back")
	$Controls/Interact.pressed.connect(_interact)
	$Controls/Analyze.pressed.connect(_analyze)

func _bind_direction(button: Button, action: String) -> void:
	button.button_down.connect(func() -> void: Input.action_press(action))
	button.button_up.connect(func() -> void: Input.action_release(action))

func _interact() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player and player.has_method("interact"):
		player.interact()

func _analyze() -> void:
	var analysis := get_tree().get_first_node_in_group("sync_analysis")
	if analysis and analysis.has_method("toggle_analysis"):
		analysis.toggle_analysis()
