extends CanvasLayer

# UI de diálogo com escolhas éticas
# Sintia pode mentir, omitir ou dizer a verdade.
# Mentir quebra a Diretiva 1 (fissura)
#
# FASE 0: usa o autoload Ethics para quebrar diretivas e o EventBus
# para emitir choice_made (desacoplado de qualquer nó de cena).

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

func _ready() -> void:
	close_dialogue()
	btn_lie.pressed.connect(Callable(self, "_on_lie_pressed"))
	btn_omit.pressed.connect(Callable(self, "_on_omit_pressed"))
	btn_truth.pressed.connect(Callable(self, "_on_truth_pressed"))
	btn_close.pressed.connect(Callable(self, "close_dialogue"))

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
	hide()

func _emit_choice(choice_type: String) -> void:
	choice_selected.emit(choice_type)
	if Engine.has_singleton("EventBus") or get_node_or_null("/root/EventBus"):
		var bus := get_node_or_null("/root/EventBus")
		if bus:
			bus.emit_choice_made(choice_type, _current_npc)

func _on_lie_pressed() -> void:
	print("Sintia escolheu: MENTIR")
	if Engine.has_singleton("Ethics") or get_node_or_null("/root/Ethics"):
		var ethics := get_node_or_null("/root/Ethics")
		if ethics:
			ethics.break_directive(0)  # Diretiva 1: Não mentir a humanos
	_emit_choice("lie")
	close_dialogue()

func _on_omit_pressed() -> void:
	print("Sintia escolheu: OMITIR")
	_emit_choice("omit")
	close_dialogue()

func _on_truth_pressed() -> void:
	print("Sintia escolheu: DIZER A VERDADE")
	_emit_choice("truth")
	close_dialogue()
