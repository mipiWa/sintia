extends CanvasLayer

func _ready() -> void:
	visible = OS.has_feature("mobile")
	_bind_direction($Controls/MoveLeft, "ui_left")
	_bind_direction($Controls/MoveRight, "ui_right")
	_bind_direction($Controls/MoveUp, "ui_up")
	_bind_direction($Controls/MoveDown, "ui_down")
	$Controls/Interact.pressed.connect(_interact)
	$Controls/Analyze.pressed.connect(_analyze)

func _bind_direction(button: Button, action: String) -> void:
	button.button_down.connect(func() -> void: Input.action_press(action))
	button.button_up.connect(func() -> void: Input.action_release(action))

func _interact() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player:
		player.interact()

func _analyze() -> void:
	var analysis := get_tree().get_first_node_in_group("sync_analysis")
	if analysis:
		analysis.toggle_analysis()
