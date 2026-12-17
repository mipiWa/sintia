extends Node

# Modo Análise de Sincronia
# Destaca objetos interagíveis, mostra linhas do tempo de memória
# e permite reencenar fragmentos de memória (flashbacks)

@export var highlight_color := Color(1.0, 0.6, 0.0, 1.0)  # âmbar
@export var analysis_battery_drain := 0.5  # por segundo
@export var flashback_duration := 5.0  # segundos

var is_active := false
var is_flashback := false
var highlighted_objects: Array[Node3D] = []
var memory_fragments: Array[Dictionary] = []
var current_fragment: Dictionary = {}

@onready var sync_hud := get_node_or_null("../SyncHUD")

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
		return  # não pode alternar durante flashback
	is_active = not is_active
	if is_active:
		_enable_analysis()
	else:
		_disable_analysis()
	analysis_toggled.emit(is_active)

func _enable_analysis() -> void:
	# Destacar objetos interagíveis
	var interactables := get_tree().get_nodes_in_group("interactable")
	for obj in interactables:
		if obj is Node3D:
			_highlight_object(obj)
			highlighted_objects.append(obj)

	# Mostrar HUD
	if sync_hud:
		sync_hud.visible = true
		sync_hud.show_fragments(memory_fragments)

	print("Análise de Sincronia ativada. Objetos destacados: ", highlighted_objects.size())

func _disable_analysis() -> void:
	# Remover destaque
	for obj in highlighted_objects:
		if obj and is_instance_valid(obj):
			_unhighlight_object(obj)
	highlighted_objects.clear()

	if sync_hud:
		sync_hud.visible = false

	print("Análise de Sincronia desativada.")

func _highlight_object(obj: Node3D) -> void:
	# Aplicar material de destaque via emissiva (Godot 4 API)
	var mesh_instance := obj.find_child("MeshInstance3D", true, false) as MeshInstance3D
	if mesh_instance:
		var material := mesh_instance.get_surface_override_material(0)
		if material:
			if material is StandardMaterial3D:
				material = material.duplicate()
				mesh_instance.set_surface_override_material(0, material)
				material.emission_enabled = true
				material.emission = highlight_color
				material.emission_energy_multiplier = 2.0

func _unhighlight_object(obj: Node3D) -> void:
	var mesh_instance := obj.find_child("MeshInstance3D", true, false) as MeshInstance3D
	if mesh_instance:
		var material := mesh_instance.get_surface_override_material(0)
		if material:
			if material is StandardMaterial3D:
				material = material.duplicate()
				mesh_instance.set_surface_override_material(0, material)
				material.emission_enabled = false
				material.emission = Color(0, 0, 0, 1)
				material.emission_energy_multiplier = 1.0

func add_memory_fragment(fragment_id: String, text: String, emotion: String = "neutral", related_objects: Array[String] = []) -> void:
	memory_fragments.append({
		"id": fragment_id,
		"text": text,
		"emotion": emotion,
		"related_objects": related_objects,
		"revealed": false,
		"timestamp": Time.get_ticks_msec()
	})
	print("Fragmento de memória adicionado ao Modo Análise: ", fragment_id)

func reveal_fragment(fragment_id: String) -> void:
	for fragment in memory_fragments:
		if fragment.id == fragment_id:
			fragment.revealed = true
			fragment_revealed.emit(fragment)
			print("Fragmento revelado: ", fragment_id)
			break

func start_flashback(fragment_id: String) -> void:
	for fragment in memory_fragments:
		if fragment.id == fragment_id:
			current_fragment = fragment
			is_flashback = true
			is_active = false
			_disable_analysis()
			flashback_started.emit(fragment_id)
			print("Flashback iniciado: ", fragment_id)
			# Após flashback_duration, retornar ao normal
			await get_tree().create_timer(flashback_duration).timeout
			end_flashback()
			break

func end_flashback() -> void:
	if not current_fragment.is_empty():
		flashback_ended.emit(current_fragment.id)
		print("Flashback encerrado: ", current_fragment.id)
	current_fragment = {}
	is_flashback = false

func is_in_analysis() -> bool:
	return is_active
