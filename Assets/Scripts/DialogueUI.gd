extends CanvasLayer

# UI de diálogo com escolhas éticas
# Sintia pode mentir, omitir ou dizer a verdade.
# Mentir quebra a Diretiva 1 (fissura)

signal choice_selected(choice_type: String)

@onready var npc_name_label := get_node("DialoguePanel/NPCNameLabel")
@onready var dialogue_text_label := get_node("DialoguePanel/DialogueTextLabel")
@onready var choice_container := get_node("DialoguePanel/ChoiceContainer")
@onready var btn_lie := get_node("DialoguePanel/ChoiceContainer/ChoiceLie")
@onready var btn_omit := get_node("DialoguePanel/ChoiceContainer/ChoiceOmit")
@onready var btn_truth := get_node("DialoguePanel/ChoiceContainer/ChoiceTruth")
@onready var btn_close := get_node("DialoguePanel/CloseButton")

var _current_npc: String = ""
var _current_text: String = ""
var _ethics_system: Node = null

func _ready() -> void:
	close_dialogue()
	btn_lie.pressed.connect(Callable(self, "_on_lie_pressed"))
	btn_omit.pressed.connect(Callable(self, "_on_omit_pressed"))
	btn_truth.pressed.connect(Callable(self, "_on_truth_pressed"))
	btn_close.pressed.connect(Callable(self, "close_dialogue"))

	# Referência ao sistema de ética (pode ser passado ou buscado na árvore)
	_ethics_system = get_node_or_null("../EthicsSystem")

func show_dialogue(npc_name: String, text: String, allow_choices: bool = true) -> void:
	_current_npc = npc_name
	_current_text = text
	npc_name_label.text = npc_name
	dialogue_text_label.text = text
	choice_container.visible = allow_choices
	btn_lie.visible = allow_choices
	btn_omit.visible = allow_choices
	btn_truth.visible = allow_choices
	btn_close.visible = not allow_choices
	show()

func close_dialogue() -> void:
	choice_container.visible = false
	super.hide()

func _on_lie_pressed() -> void:
	print("Sintia escolheu: MENTIR")
	if _ethics_system:
		_ethics_system.break_directive(0)  # Diretiva 1: Não mentir a humanos
	choice_selected.emit("lie")
	close_dialogue()

func _on_omit_pressed() -> void:
	print("Sintia escolheu: OMITIR")
	choice_selected.emit("omit")
	close_dialogue()

func _on_truth_pressed() -> void:
	print("Sintia escolheu: DIZER A VERDADE")
	choice_selected.emit("truth")
	close_dialogue()
