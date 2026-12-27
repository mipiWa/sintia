class_name CircuitPuzzle
extends Control

# Puzzle de Reparo de Circuito.
# Selecione um fio com defeito (Queimado/Solto) e repare-o, em qualquer ordem.
# Reparar um fio já OK consome uma tentativa; esgotar as tentativas causa
# curto-circuito: puzzle_failed + dano de 5 à integridade de Sintia.

@export var max_repair_attempts := 3

var wire_states := {}
var repair_attempts := 0
var is_solved := false
var is_active := false
var selected_wire := ""

@onready var wire_red: Button = get_node("WirePanel/WireRed")
@onready var wire_blue: Button = get_node("WirePanel/WireBlue")
@onready var wire_green: Button = get_node("WirePanel/WireGreen")
@onready var wire_yellow: Button = get_node("WirePanel/WireYellow")
@onready var status_label: Label = get_node("StatusLabel")
@onready var repair_btn: Button = get_node("RepairButton")

signal puzzle_solved()
signal puzzle_failed()

func _ready() -> void:
	visible = false
	repair_btn.pressed.connect(_on_repair_pressed)
	wire_red.pressed.connect(func() -> void: _select_wire("vermelho"))
	wire_blue.pressed.connect(func() -> void: _select_wire("azul"))
	wire_green.pressed.connect(func() -> void: _select_wire("verde"))
	wire_yellow.pressed.connect(func() -> void: _select_wire("amarelo"))
	_init_wires()

func _init_wires() -> void:
	wire_states = {"vermelho": "OK", "azul": "Queimado", "verde": "Solto", "amarelo": "OK"}
	repair_attempts = 0
	selected_wire = ""
	is_solved = false
	status_label.text = "Circuitos instáveis. Repare os fios com defeito."
	_update_wire_visuals()

func activate() -> void:
	is_active = true
	visible = true

func deactivate() -> void:
	is_active = false
	visible = false

func _update_wire_visuals() -> void:
	var nodes := {"vermelho": wire_red, "azul": wire_blue, "verde": wire_green, "amarelo": wire_yellow}
	for color in nodes:
		var button := nodes[color] as Button
		match wire_states[color]:
			"OK":
				button.modulate = Color(0.4, 1.0, 0.4)
			"Queimado":
				button.modulate = Color(1.0, 0.35, 0.35)
			"Solto":
				button.modulate = Color(1.0, 1.0, 0.4)

func _on_repair_pressed() -> void:
	if not is_active or is_solved:
		return
	if selected_wire.is_empty():
		status_label.text = "Selecione um fio primeiro."
		return
	if wire_states[selected_wire] == "OK":
		_consume_attempt("Esse fio já está OK.")
		return
	wire_states[selected_wire] = "OK"
	_update_wire_visuals()
	status_label.text = "Fio %s reparado." % selected_wire
	print("Fio reparado: ", selected_wire)
	if _all_ok():
		is_solved = true
		status_label.text = "Energia restaurada!"
		puzzle_solved.emit()
		print("Puzzle resolvido. Energia restaurada na biblioteca.")

func _consume_attempt(message: String) -> void:
	repair_attempts += 1
	status_label.text = "%s Tentativa %d/%d." % [message, repair_attempts, max_repair_attempts]
	print("Tentativa de reparo: ", repair_attempts)
	if repair_attempts >= max_repair_attempts:
		status_label.text = "FALHA — curto-circuito!"
		puzzle_failed.emit()
		print("Puzzle falhou: curto-circuito.")
		var player := get_tree().get_first_node_in_group("player")
		if player and player.has_method("take_damage"):
			player.take_damage(5)
		_init_wires()

func _select_wire(color: String) -> void:
	selected_wire = color
	status_label.text = "Selecionado: %s (%s)" % [color, wire_states[color]]

func _all_ok() -> bool:
	for state in wire_states.values():
		if state != "OK":
			return false
	return true

func attempt_repair_without_directive() -> void:
	status_label.text = "ACESSO NEGADO — ÁREA RESTRITA"

func is_completed() -> bool:
	return is_solved
