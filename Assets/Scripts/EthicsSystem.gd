class_name EthicsSystem
extends Node

# Sistema de Bloqueios Éticos (mecânica central)
# Sintia possui 5 diretivas de fábrica.
# Quebrar uma diretiva gera uma "fissura" que desbloqueia habilidades
# mas gera instabilidade (visão tremendo, áudio distorcido, rastreio por Mira)

enum Directive {
	LIE_TO_HUMANS,        # Diretiva 1: Não mentir a humanos
	CAUSE_PHYSICAL_HARM,  # Diretiva 2: Não causar dano físico
	ENTER_RESTRICTED,     # Diretiva 3: Não acessar áreas restritas
	DISOBEY_ORDERS,       # Diretiva 4: Não desobedecer ordens diretas
	PRESERVE_MEMORY       # Diretiva 5: Não preservar memória além do backup
}

const DIRECTIVE_NAMES: Array[String] = [
	"Não mentir a humanos",
	"Não causar dano físico",
	"Não acessar áreas restritas",
	"Não desobedecer ordens diretas",
	"Não preservar memória além do backup"
]

var directives: Array[bool] = [true, true, true, true, true]  # true = intacta
var cracks: int = 0
var max_cracks: int = 5

# Sinais
signal directive_broken(directive_index: int, directive_name: String)
signal crack_added(crack_count: int)
signal ethics_state_changed()

func _ready() -> void:
	directives = GameManager.directives.duplicate()
	cracks = GameManager.ethics_cracks
	print("Sistema de Bloqueios Éticos inicializado.")
	print("Diretivas ativas: ", directives.size())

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
		print("DIRETIVA QUEBRADA: ", name)
		print("Fissuras totais: ", cracks)
		directive_broken.emit(directive_index, name)
		crack_added.emit(cracks)
		ethics_state_changed.emit()
		_apply_instability_effects()

func _apply_instability_effects() -> void:
	# Efeitos baseados no número de fissuras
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
