class_name Interactable
extends Area3D

# Objeto interagível base para o mundo de Sintia.
# O texto do prompt lê a tecla da ação "interact" do input_map.

@export var interaction_text: String = "Interagir"

var prompt_label: Label3D = null

var _player: Node3D = null
var _in_range := false

func _ready() -> void:
	prompt_label = get_node_or_null("InteractionPrompt")
	if prompt_label:
		prompt_label.visible = false
		prompt_label.text = _prompt_text()
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _prompt_text() -> String:
	var key := "E"
	if InputMap.has_action("interact"):
		for ev in InputMap.get_action_list("interact"):
			var key_event := ev as InputEventKey
			if key_event and key_event.keycode != KEY_NONE:
				key = OS.get_keycode_string(key_event.keycode)
				break
	return key + " - " + interaction_text

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		_player = body
		_in_range = true
		_show_prompt()

func _on_body_exited(body: Node3D) -> void:
	if body == _player:
		_player = null
		_in_range = false
		_hide_prompt()

func _show_prompt() -> void:
	if prompt_label:
		prompt_label.text = _prompt_text()
		prompt_label.visible = true

func _hide_prompt() -> void:
	if prompt_label:
		prompt_label.visible = false

func interact() -> void:
	# Sobrescrever em subclasses
	print("Interagido com: ", name)

func _process(_delta: float) -> void:
	if _in_range and _player:
		var dist := global_position.distance_to(_player.global_position)
		if dist > 3.0:
			_hide_prompt()
			_in_range = false
			_player = null
