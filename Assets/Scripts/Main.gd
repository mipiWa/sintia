extends Node

# Ponto de entrada do jogo — inicia a cena inicial conforme o ato salvo.
#
# FASE 0: ouve game_over do EventBus e transições via GameManager.change_scene_to_packed.

func _ready() -> void:
	# Ouvir game_over para reiniciar ou exibir tela de game over (FASE 2)
	if get_node_or_null("/root/EventBus"):
		get_node("/root/EventBus").game_over.connect(Callable(self, "_on_game_over"))

	if GameManager.current_act >= 2:
		GameManager.load_metro()
	else:
		GameManager.load_library()

func _on_game_over(reason: String) -> void:
	print("Game over no Main.gd: ", reason)
	# FASE 2: exibir tela de game over com opção de reiniciar
	# GameManager.reset_game()  # descomentar quando a tela de game over existir
