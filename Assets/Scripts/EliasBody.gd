extends Area3D

# Elias Varn — corpo encontrado na biblioteca
# Primeira escolha ética: ocultar evidências ou preservar cena
#
# FASE 0: não quebra mais diretivas diretamente — o DialogueUI já quebra
# a Diretiva 1 no "lie" (mentira a humanos). EliasBody apenas registra
# a escolha e o fragmento de memória via EventBus.

@export var dialogue_ui_path: NodePath = "../DialogueUI"
@export var memory_fragment_text: String = "Encontrei o senhor Elias na biblioteca. Não sei o que aconteceu. Minha memória dos últimos 7 dias está apagada."

@export var interaction_text: String = "Interagir"

var prompt_label: Label3D = null
var _player: Node3D = null
var _in_range := false

var _investigated: bool = false
var _dialogue_ui: Node = null

func _ready() -> void:
	interaction_text = "Investigar Elias"
	_dialogue_ui = get_node_or_null(dialogue_ui_path)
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
	if _investigated:
		print("Já investiguei Elias. Não há mais informações aqui por enquanto.")
		return

	_investigated = true
	print("Sintia investiga o corpo de Elias.")

	# Adicionar fragmento de memória
	var sintia := get_tree().get_first_node_in_group("player")
	if sintia and sintia.has_method("add_memory_fragment"):
		sintia.add_memory_fragment("elias_discovery", memory_fragment_text, "confused")

	# Disparar primeiro dilema ético
	if _dialogue_ui:
		_dialogue_ui.show_dialogue(
			"Sintia",
			"Encontrei o senhor Elias morto na biblioteca. Devo ocultar o corpo para 'proteger a imagem do lar' (minha diretiva primária) ou preservar a cena do crime?",
			true
		)
		_dialogue_ui.choice_selected.connect(Callable(self, "_on_choice_selected"))

func _on_choice_selected(choice_type: String) -> void:
	GameManager.record_choice(choice_type, "elias_discovery")
	match choice_type:
		"lie":
			print("Escolha: Ocultar evidências (mentir sobre o estado do lar)")
			# Directive 1 já foi quebrada pelo DialogueUI (mentir a humanos)
		"omit":
			print("Escolha: Omitir detalhes")
		"truth":
			print("Escolha: Preservar a cena do crime (dizer a verdade)")

	if _dialogue_ui and _dialogue_ui.choice_selected.is_connected(Callable(self, "_on_choice_selected")):
		_dialogue_ui.choice_selected.disconnect(Callable(self, "_on_choice_selected"))

func _process(_delta: float) -> void:
	if _in_range and _player:
		var dist := global_position.distance_to(_player.global_position)
		if dist > 3.0:
			_hide_prompt()
			_in_range = false
			_player = null
