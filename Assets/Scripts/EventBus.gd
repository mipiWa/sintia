extends Node

# Barramento de eventos global para desacoplar sistemas do jogo.
# Qualquer nó pode emitir ou ouvir eventos sem saber quem está do outro lado,
# eliminando acoplamento por caminhos relativos (../EthicsSystem, ../SyncHUD, etc.).

# --- Ética ---
signal directive_broken(directive_index: int, directive_name: String)
signal crack_added(crack_count: int)
signal ethics_state_changed()

# --- Escolhas do jogador ---
signal choice_made(choice_type: String, context: String)

# --- Memória ---
signal fragment_revealed(fragment_id: String)
signal fragment_added(fragment_id: String)

# --- Antagonista (Mira) ---
signal mira_spotted()
signal mira_lost()
signal mira_attacked()

# --- Análise de Sincronia ---
signal analysis_toggled(active: bool)
signal flashback_started(fragment_id: String)
signal flashback_ended(fragment_id: String)

# --- Transições ---
signal scene_transitioning(from: String, to: String)
signal scene_loaded(scene_name: String)

# --- UI / HUD ---
signal objective_updated(objective: String)
signal integrity_changed(amount: int)
signal analysis_instability(level: int)

# --- Jogo ---
signal game_over(reason: String)
signal pause_toggled(paused: bool)

func emit_directive_broken(index: int, name: String) -> void:
	directive_broken.emit(index, name)

func emit_crack_added(count: int) -> void:
	crack_added.emit(count)

func emit_ethics_state_changed() -> void:
	ethics_state_changed.emit()

func emit_choice_made(choice_type: String, context: String) -> void:
	choice_made.emit(choice_type, context)

func emit_fragment_revealed(fragment_id: String) -> void:
	fragment_revealed.emit(fragment_id)

func emit_fragment_added(fragment_id: String) -> void:
	fragment_added.emit(fragment_id)

func emit_mira_spotted() -> void:
	mira_spotted.emit()

func emit_mira_lost() -> void:
	mira_lost.emit()

func emit_mira_attacked() -> void:
	mira_attacked.emit()

func emit_analysis_toggled(active: bool) -> void:
	analysis_toggled.emit(active)

func emit_flashback_started(fragment_id: String) -> void:
	flashback_started.emit(fragment_id)

func emit_flashback_ended(fragment_id: String) -> void:
	flashback_ended.emit(fragment_id)

func emit_scene_transitioning(from: String, to: String) -> void:
	scene_transitioning.emit(from, to)

func emit_scene_loaded(scene_name: String) -> void:
	scene_loaded.emit(scene_name)

func emit_objective_updated(objective: String) -> void:
	objective_updated.emit(objective)

func emit_integrity_changed(amount: int) -> void:
	integrity_changed.emit(amount)

func emit_analysis_instability(level: int) -> void:
	analysis_instability.emit(level)

func emit_game_over(reason: String) -> void:
	game_over.emit(reason)

func emit_pause_toggled(paused: bool) -> void:
	pause_toggled.emit(paused)
