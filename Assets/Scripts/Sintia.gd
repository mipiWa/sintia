extends CharacterBody3D

# Sintia — Androide série Andro-7 / Protótipo A-0
# Controlador em terceira pessoa.
# FASE 0: EventBus em vez de caminhos relativos; ações do input_map
# (move_*/interact/analyze/sprint); raycast exclui o próprio corpo;
# integridade 0 → game_over via EventBus; olhar por mouse OU arrasto de tela.

@export var move_speed := 4.0
@export var sprint_multiplier := 1.6
@export var mouse_sensitivity := 0.002
@export var interaction_range := 3.0

var memory_fragments: Array[Dictionary] = []
var is_analyzing := false
var integrity := 100
var _mouse_captured := false

@onready var camera: Camera3D = get_node_or_null("Camera3D")

func _ready() -> void:
	if not OS.has_feature("mobile"):
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		_mouse_captured = true
	print("Sintia inicializada. Diretivas de fábrica ativas.")
	print("Memória dos últimos 7 dias: [APAGADA]")
	var bus := get_node_or_null("/root/EventBus")
	if bus:
		bus.analysis_toggled.connect(_on_analysis_toggled)
		bus.mira_attacked.connect(_on_mira_attacked)
		bus.game_over.connect(_on_game_over)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and _mouse_captured:
		rotate_y(-event.relative.x * mouse_sensitivity)
		if camera:
			camera.rotation.x = clampf(camera.rotation.x - event.relative.y * mouse_sensitivity, -1.2, 0.6)
	elif event is InputEventScreenDrag:
		rotate_y(-event.relative.x * 0.004)
		if camera:
			camera.rotation.x = clampf(camera.rotation.x - event.relative.y * 0.004, -1.2, 0.6)
	elif event is InputEventKey and event.pressed and not event.echo:
		var key_event := event as InputEventKey
		match key_event.keycode:
			KEY_ESCAPE:
				if not OS.has_feature("mobile"):
					if _mouse_captured:
						Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
						_mouse_captured = false
					else:
						Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
						_mouse_captured = true
			KEY_E:
				interact()
			KEY_F:
				var analysis := get_tree().get_first_node_in_group("sync_analysis")
				if analysis and analysis.has_method("toggle_analysis"):
					analysis.toggle_analysis()

func _physics_process(delta: float) -> void:
	var speed := move_speed
	if Input.is_action_pressed("sprint"):
		speed *= sprint_multiplier
	var input_vec := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var forward := -global_transform.basis.z
	var right := global_transform.basis.x
	velocity = (forward * -input_vec.y + right * input_vec.x) * speed
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity.y -= 9.8 * delta
	move_and_slide()

func interact() -> void:
	var result = _raycast_interaction()
	if result:
		var collider: Object = result.get("collider")
		if collider is Node:
			var node := collider as Node
			if node.has_method("interact"):
				node.interact()
				return
			var parent := node.get_parent()
			if parent and parent.has_method("interact"):
				parent.interact()
				return
	# Fallback: interagível mais próximo dentro do alcance
	var nearest: Node = null
	var nearest_dist := interaction_range
	for obj in get_tree().get_nodes_in_group("interactable"):
		var area := obj as Node3D
		if area:
			var dist := global_position.distance_to(area.global_position)
			if dist < nearest_dist:
				nearest_dist = dist
				nearest = obj
	if nearest:
		nearest.interact()

func _raycast_interaction():
	var from_pos := global_position
	var dir := -global_transform.basis.z
	if camera:
		from_pos = camera.global_position
		dir = -camera.global_transform.basis.z
	var query := PhysicsRayQueryParameters3D.create(from_pos, from_pos + dir * interaction_range)
	query.collide_with_areas = true
	var exclude: Array[RID] = [get_rid()]
	query.exclude = exclude
	return get_world_3d().direct_space_state.intersect_ray(query)

func take_damage(amount: int) -> void:
	integrity = clampi(integrity - amount, 0, 100)
	print("Dano recebido. Integridade: ", integrity)
	var bus := get_node_or_null("/root/EventBus")
	if bus:
		bus.emit_integrity_changed(integrity)
	if integrity <= 0 and bus:
		bus.emit_game_over("Integridade zerada.")

func add_memory_fragment(fragment_id: String, text: String, emotion: String) -> void:
	for fragment in memory_fragments:
		if fragment.id == fragment_id:
			return
	memory_fragments.append({"id": fragment_id, "text": text, "emotion": emotion})
	var sync := get_tree().get_first_node_in_group("sync_analysis")
	if sync and sync.has_method("add_memory_fragment"):
		sync.add_memory_fragment(fragment_id, text, emotion)
	GameManager.add_memory_fragment(fragment_id)

func get_directive_state(directive_index: int) -> bool:
	var ethics := get_node_or_null("/root/Ethics")
	if ethics and ethics.has_method("is_intact"):
		return ethics.is_intact(directive_index)
	return true

func break_directive(directive_index: int) -> void:
	var ethics := get_node_or_null("/root/Ethics")
	if ethics and ethics.has_method("break_directive"):
		ethics.break_directive(directive_index)

func _on_analysis_toggled(active: bool) -> void:
	is_analyzing = active
	print("Modo Análise: ", "ATIVO" if active else "inativo")

func _on_mira_attacked() -> void:
	take_damage(20)

func _on_game_over(reason: String) -> void:
	print("GAME OVER: ", reason)
