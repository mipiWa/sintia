extends Interactable

# Elias Varn — corpo encontrado na biblioteca
# Primeira escolha ética: ocultar evidências ou preservar cena

@export var dialogue_ui_path: NodePath = "../DialogueUI"
@export var memory_fragment_text: String = "Encontrei o senhor Elias na biblioteca. Não sei o que aconteceu. Minha memória dos últimos 7 dias está apagada."

var _investigated: bool = false
var _dialogue_ui: Node = null

func _ready() -> void:
	super._ready()
	interaction_text = "E - Investigar Elias"
	_dialogue_ui = get_node_or_null(dialogue_ui_path)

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
			# Quebra Diretiva 5 (preservar memória) - ocultar é manipular a verdade
			var ethics := get_node_or_null("../EthicsSystem")
			if ethics:
				ethics.break_directive(4)  # Não preservar memória além do backup
		"omit":
			print("Escolha: Omitir detalhes")
		"truth":
			print("Escolha: Preservar a cena do crime (dizer a verdade)")
			# Mantém diretivas intactas

	if _dialogue_ui and _dialogue_ui.choice_selected.is_connected(Callable(self, "_on_choice_selected")):
		_dialogue_ui.choice_selected.disconnect(Callable(self, "_on_choice_selected"))
