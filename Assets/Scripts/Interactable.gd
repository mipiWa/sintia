class_name Interactable
extends Area3D

# Objeto interagível base para o mundo de Sintia
@export var interaction_text: String = "E - Interagir"
@export var require_line_of_sight: bool = true

var prompt_label: Label3D = null

var _player: Node3D = null
var _in_range: bool = false

func _ready() -> void:
	prompt_label = get_node_or_null("InteractionPrompt")
	if prompt_label:
		prompt_label.visible = false
	body_entered.connect(Callable(self, "_on_body_entered"))
	body_exited.connect(Callable(self, "_on_body_exited"))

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
		prompt_label.text = interaction_text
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
