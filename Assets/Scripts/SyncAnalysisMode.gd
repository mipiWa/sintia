extends Node

# Modo Análise de Sincronia
# Destaca objetos interagíveis (emissiva âmbar, com restauração do material
# original), mostra fragmentos no HUD e reencena memórias (flashback).
# Consumo de bateria sintética enquanto ativo.

@export var highlight_color := Color(1.0, 0.6, 0.0, 1.0)  # âmbar
@export var analysis_battery_drain := 0.5  # por segundo
@export var flashback_duration := 5.0  # segundos

var is_active := false
var is_flashback := false
var highlighted_objects: Array[Dictionary] = []
var memory_fragments: Array[Dictionary] = []
var current_fragment: Dictionary = {}
var _battery_timer := 0.0

@onready var sync_hud: Node = get_node_or_null("../SyncHUD")

signal analysis_toggled(active: bool)
signal fragment_revealed(fragment: Dictionary)
signal flashback_started(fragment_id: String)
signal flashback_ended(fragment_id: String)

func _ready() -> void:
	if sync_hud:
		sync_hud.visible = false
	print("Modo Análise de Sincronia inicializado.")

func toggle_analysis() -> void:
	if is_flashback:
		return
	is_active = not is_active
	if is_active:
		_enable_analysis()
	else:
		_disable_analysis()
	analysis_toggled.emit(is_active)
	var bus := get_node_or_null("/root/EventBus")
	if bus:
		bus.emit_analysis_toggled(is_active)

func _enable_analysis() -> void:
	for obj in get_tree().get_nodes_in_group("interactable"):
		var node := obj as Node3D
		if node:
			_highlight_object(node)
	if sync_hud:
		sync_hud.show_fragments(memory_fragments)
		sync_hud.visible = true

func _disable_analysis() -> void:
	for entry in highlighted_objects:
		var mesh: MeshInstance3D = entry.get("node")
		if is_instance_valid(mesh):
			mesh.set_surface_override_material(0, entry.get("original_material"))
	highlighted_objects.clear()
	if sync_hud:
		sync_hud.visible = false

func _highlight_object(obj: Node3D) -> void:
	var mesh: MeshInstance3D = null
	var child := obj.get_node_or_null("MeshInstance3D")
	if child is MeshInstance3D:
		mesh = child as MeshInstance3D
	elif obj is MeshInstance3D:
		mesh = obj as MeshInstance3D
	if not mesh:
		return
	var original: Material = mesh.get_surface_override_material(0)
	if not original and mesh.mesh:
		original = mesh.mesh.surface_get_material(0)
	var source: Material = original if original else StandardMaterial3D.new()
	var emissive := source.duplicate() as StandardMaterial3D
	if emissive:
		emissive.emission_enabled = true
		emissive.emission = highlight_color
		emissive.emission_energy_multiplier = 2.0
		mesh.set_surface_override_material(0, emissive)
		highlighted_objects.append({"node": mesh, "original_material": original})

func add_memory_fragment(fragment_id: String, text: String, emotion: String) -> void:
	for fragment in memory_fragments:
		if fragment.id == fragment_id:
			return
	memory_fragments.append({"id": fragment_id, "text": text, "emotion": emotion, "revealed": false})
	var bus := get_node_or_null("/root/EventBus")
	if bus:
		bus.emit_fragment_added(fragment_id)

func reveal_fragment(fragment_id: String) -> void:
	var idx := memory_fragments.find(func(f): return f.id == fragment_id)
	if idx < 0:
		return
	memory_fragments[idx]["revealed"] = true
	fragment_revealed.emit(memory_fragments[idx])
	if sync_hud:
		sync_hud.show_fragments(memory_fragments)
	var bus := get_node_or_null("/root/EventBus")
	if bus:
		bus.emit_fragment_revealed(fragment_id)
	print("Fragmento revelado: ", fragment_id)

func start_flashback(fragment_id: String) -> void:
	if is_flashback:
		return
	var idx := memory_fragments.find(func(f): return f.id == fragment_id)
	if idx < 0 or not memory_fragments[idx]["revealed"]:
		print("Flashback não disponível para: ", fragment_id)
		return
	current_fragment = memory_fragments[idx]
	is_flashback = true
	if is_active:
		is_active = false
		_disable_analysis()
		analysis_toggled.emit(false)
	flashback_started.emit(fragment_id)
	print("Flashback iniciado: ", fragment_id)
	if sync_hud and sync_hud.has_method("set_fragment_text"):
		sync_hud.set_fragment_text(current_fragment.get("text", ""))
	await get_tree().create_timer(flashback_duration).timeout
	end_flashback()

func end_flashback() -> void:
	if not current_fragment.is_empty():
		flashback_ended.emit(current_fragment.get("id", ""))
		print("Flashback encerrado: ", current_fragment.get("id", ""))
	current_fragment = {}
	is_flashback = false

func is_in_analysis() -> bool:
	return is_active

func _process(delta: float) -> void:
	if not is_active:
		return
	_battery_timer += delta
	if _battery_timer >= 1.0:
		_battery_timer = 0.0
		var bus := get_node_or_null("/root/EventBus")
		if bus:
			bus.emit_analysis_instability(_crack_count())

func _crack_count() -> int:
	var ethics := get_node_or_null("/root/Ethics")
	if ethics and ethics.has_method("get_crack_count"):
		return ethics.get_crack_count()
	return 0
