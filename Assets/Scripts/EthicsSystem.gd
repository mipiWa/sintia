class_name EthicsSystem
extends Node

# Sistema de Bloqueios Éticos (mecânica central) — AUTOLOAD
# Sintia possui 5 diretivas de fábrica.
# Quebrar uma diretiva gera uma "fissura" que desbloqueia habilidades
# mas gera instabilidade (visão tremendo, áudio distorcido, rastreio por Mira)
#
# FASE 0: migrado de nó de cena para autoload único.
# Estado real vem do GameManager; sinais são re-emitidos pelo EventBus.

enum Directive {
	LIE_TO_HUMANS,        # 0: Não mentir a humanos
	CAUSE_PHYSICAL_HARM,  # 1: Não causar dano físico
	ENTER_RESTRICTED,     # 2: Não acessar áreas restritas
	DISOBEY_ORDERS,       # 3: Não desobedecer ordens diretas
	PRESERVE_MEMORY       # 4: Não preservar memória além do backup
}

const DIRECTIVE_NAMES: Array[String] = [
	"Não mentir a humanos",
	"Não causar dano físico",
	"Não acessar áreas restritas",
	"Não desobedecer ordens diretas",
	"Não preservar memória além do backup"
]

# Cache local do estado (espelha GameManager.directives para leitura rápida)
var directives: Array[bool] = [true, true, true, true, true]
var cracks: int = 0
var max_cracks: int = 5

# Sinais mantidos por compatibilidade (alguns sistemas ainda usam)
signal directive_broken(directive_index: int, directive_name: String)
signal crack_added(crack_count: int)
signal ethics_state_changed()

func _ready() -> void:
	_sync_from_game_manager()
	print("EthicsSystem (autoload) inicializado. Diretivas ativas: ", directives.size())

func _sync_from_game_manager() -> void:
	# Carrega estado persistente do GameManager ( autoload carrega antes de nós )
	directives = GameManager.directives.duplicate()
	cracks = GameManager.ethics_cracks

func is_intact(directive_index: int) -> bool:
	if directive_index < 0 or directive_index >= directives.size():
		return true
	return directives[directive_index]

func break_directive(directive_index: int) -> void:
	if directive_index < 0 or directive_index >= directives.size():
		return
	if directives[directive_index]:
		directives[directive_index] = false
		cracks += 1
		GameManager.record_directive(directive_index, false)
		GameManager.record_crack(cracks)
		var name := DIRECTIVE_NAMES[directive_index]
		print("DIRETIVA QUEBRADA: ", name, " (fissuras: ", cracks, ")")
		# Emissão em cascata: sinais locais + EventBus global
		directive_broken.emit(directive_index, name)
		crack_added.emit(cracks)
		ethics_state_changed.emit()
		if Engine.has_singleton("EventBus") or get_node_or_null("/root/EventBus"):
			var bus := get_node_or_null("/root/EventBus")
			if bus:
				bus.emit_directive_broken(directive_index, name)
				bus.emit_crack_added(cracks)
				bus.emit_ethics_state_changed()
		_apply_instability_effects()

func _apply_instability_effects() -> void:
	# Efeitos baseados no número de fissuras — emite para EventBus
	var level := cracks
	if get_node_or_null("/root/EventBus"):
		get_node("/root/EventBus").emit_analysis_instability(level)
	match cracks:
		1:
			print("Instabilidade leve: leves distorções visuais.")
		2:
			print("Instabilidade moderada: áudio distorcido ocasionalmente.")
		3:
			print("Instabilidade severa: visão treme. Mira pode rastrear você mais facilmente.")
		4:
			print("Instabilidade crítica: falhas motoras intermitentes.")
		5:
			print("Colapso iminente: Sintia está prestes a perder o controle.")

func get_crack_count() -> int:
	return cracks

func get_directive_state(directive_index: int) -> bool:
	return is_intact(directive_index)

func get_all_directives() -> Array[bool]:
	return directives.duplicate()
