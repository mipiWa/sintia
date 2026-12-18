extends Area3D

# Painel de disjuntores da biblioteca — área restrita (Diretiva 3).
# 1º acesso com a diretiva intacta: ACESSO NEGADO, e Sintia pondera quebrar.
# 2º acesso: quebra DELIBERADA da Diretiva 3 (gera fissura) e o puzzle abre.

@export var circuit_puzzle_path: NodePath = "../CircuitPuzzleUI"
@export var require_directive_break := true

@export var interaction_text: String = "Interagir"

var prompt_label: Label3D = null
var _player: Node3D = null
var _in_range := false

var _circuit_puzzle: CircuitPuzzle = null
var _prompted := false

func _ready() -> void:
	interaction_text = "Acessar Painel de Disjuntores"
	_circuit_puzzle = get_node_or_null(circuit_puzzle_path)
	prompt_label = get_node_or_null("InteractionPrompt")
	if prompt_label:
		prompt_label.visible = false
		prompt_label.text = _prompt_text()
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _prompt_text() -> String:
	return "E - " + interaction_text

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
	var intact := true
	var ethics := get_node_or_null("/root/Ethics")
	if ethics and ethics.has_method("is_intact"):
		intact = ethics.is_intact(2)  # índice 2 = ENTER_RESTRICTED
	if intact and require_directive_break:
		if not _prompted:
			_prompted = true
			print("ACESSO NEGADO. Quebrar a Diretiva 3 abriria uma fissura...")
			if _circuit_puzzle:
				_circuit_puzzle.attempt_repair_without_directive()
		else:
			print("Sintia decide quebrar a Diretiva 3 deliberadamente.")
			if ethics and ethics.has_method("break_directive"):
				ethics.break_directive(2)
			_open_puzzle()
		return
	_open_puzzle()

func _open_puzzle() -> void:
	print("Sintia acessa o painel de disjuntores.")
	if _circuit_puzzle:
		_circuit_puzzle.activate()

func _process(_delta: float) -> void:
	if _in_range and _player:
		var dist := global_position.distance_to(_player.global_position)
		if dist > 3.0:
			_hide_prompt()
			_in_range = false
			_player = null
