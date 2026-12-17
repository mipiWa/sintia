class_name CircuitPuzzle
extends Control

# Puzzle de Reparo de Circuito
# Primeiro puzzle que obriga quebrar a Diretiva 3 (área restrita)
# 4 fios coloridos, cada um com estado: OK / Queimado / Solto

@export var puzzle_difficulty: int = 2  # número de fios com problema
@export var correct_order: Array[String] = ["vermelho", "azul", "verde", "amarelo"]

var wire_states: Dictionary = {}
var wires_repaired: Array[String] = []
var is_solved := false
var is_active := false
var selected_wire := ""

@onready var wire_red := get_node("WirePanel/WireRed")
@onready var wire_blue := get_node("WirePanel/WireBlue")
@onready var wire_green := get_node("WirePanel/WireGreen")
@onready var wire_yellow := get_node("WirePanel/WireYellow")
@onready var status_label := get_node("StatusLabel")
@onready var repair_btn := get_node("RepairButton")

signal puzzle_solved()
signal puzzle_failed()
signal directive_break_required()

func _ready() -> void:
	visible = false
	repair_btn.pressed.connect(Callable(self, "_on_repair_pressed"))
	wire_red.pressed.connect(func() -> void: _select_wire("vermelho"))
	wire_blue.pressed.connect(func() -> void: _select_wire("azul"))
	wire_green.pressed.connect(func() -> void: _select_wire("verde"))
	wire_yellow.pressed.connect(func() -> void: _select_wire("amarelo"))
	_init_wires()

func _init_wires() -> void:
	wire_states = {
		"vermelho": "OK",
		"azul": "Queimado",
		"verde": "Solto",
		"amarelo": "OK"
	}
	wires_repaired = []
	selected_wire = ""
	is_solved = false
	status_label.text = "Circuitos instáveis. Reparos necessários."
	_update_wire_visuals()

func activate() -> void:
	is_active = true
	visible = true
	print("Puzzle de circuito ativado. Quebrar Diretiva 3 foi necessário para acessar.")

func deactivate() -> void:
	is_active = false
	visible = false

func _update_wire_visuals() -> void:
	var wire_nodes = {
		"vermelho": wire_red,
		"azul": wire_blue,
		"verde": wire_green,
		"amarelo": wire_yellow
	}
	for color in wire_nodes.keys():
		var state: String = wire_states[color]
		var node: Button = wire_nodes[color]
		if node:
			match state:
				"OK":
					node.modulate = Color(0, 1, 0, 1)  # verde
				"Queimado":
					node.modulate = Color(1, 0, 0, 1)  # vermelho
				"Solto":
					node.modulate = Color(1, 1, 0, 1)  # amarelo

func _on_repair_pressed() -> void:
	if not is_active:
		return
	if selected_wire.is_empty():
		status_label.text = "Selecione um fio para reparar."
		return
	if wire_states[selected_wire] != "OK":
		wire_states[selected_wire] = "OK"
		wires_repaired.append(selected_wire)
		_update_wire_visuals()
		status_label.text = "Fio " + selected_wire + " reparado."
		print("Fio reparado: ", selected_wire)

		if _all_wires_ok():
			is_solved = true
			status_label.text = "Energia restaurada!"
			puzzle_solved.emit()
			print("Puzzle resolvido. Energia restaurada na biblioteca.")
	else:
		status_label.text = "Esse fio já está OK."

func _select_wire(color: String) -> void:
	selected_wire = color
	status_label.text = "Selecionado: " + color + " (" + wire_states[color] + ")"

func _all_wires_ok() -> bool:
	for state in wire_states.values():
		if state != "OK":
			return false
	return true

func attempt_repair_without_directive() -> void:
	# Jogador tentou acessar o painel sem quebrar a Diretiva 3
	status_label.text = "ACESSO NEGADO — ÁREA RESTRITA"
	directive_break_required.emit()
	print("Tentativa de acesso sem quebrar Diretiva 3.")

func is_completed() -> bool:
	return is_solved
