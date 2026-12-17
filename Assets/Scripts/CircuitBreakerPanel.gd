extends Interactable

# Painel de disjuntores da biblioteca — área restrita (Diretiva 3)
# Quebrar a diretiva 3 é necessário para acessar e reparar o circuito

@export var circuit_puzzle_path: NodePath = "../CircuitPuzzleUI"
@export var require_directive_break: bool = true

var _circuit_puzzle: CircuitPuzzle = null
var _ethics_system: Node = null

func _ready() -> void:
	super._ready()
	interaction_text = "E - Acessar Painel de Disjuntores"
	_circuit_puzzle = get_node_or_null(circuit_puzzle_path)
	_ethics_system = get_node_or_null("../EthicsSystem")

func interact() -> void:
	# Verificar se a Diretiva 3 foi quebrada (Não acessar áreas restritas)
	var directive_3_intact := true
	if _ethics_system and _ethics_system.has_method("is_intact"):
		directive_3_intact = _ethics_system.is_intact(2)  # índice 2 = ENTER_RESTRICTED

	print("Sintia acessa o painel de disjuntores.")

	if directive_3_intact and require_directive_break and _ethics_system:
		_ethics_system.break_directive(2)  # índice 2 = ENTER_RESTRICTED

	if _circuit_puzzle:
		_circuit_puzzle.activate()
