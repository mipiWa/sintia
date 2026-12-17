extends CharacterBody3D

# Sintia — Androide série Andro-7 / Protótipo A-0
# Controlador em terceira pessoa para exploração e interação

@export var move_speed := 4.0
@export var mouse_sensitivity := 0.002
@export var interaction_range := 3.0
@export var interaction_key := KEY_E

# Estado do androide
var current_directive_state: Dictionary = {}
var memory_fragments: Array[Dictionary] = []
var is_analyzing := false
var integrity := 100

# Referências
@onready var ethics_system: Node = get_node_or_null("../EthicsSystem")
@onready var camera := get_node_or_null("Camera3D")

# Input de mouse (apenas em desktop; Android usa toque)
var _mouse_captured := false

func _ready() -> void:
	if not OS.has_feature("mobile"):
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		_mouse_captured = true
	print("Sintia inicializada. Diretivas de fábrica ativas.")
	print("Memória dos últimos 7 dias: [APAGADA]")

	# Buscar sistema de análise de sincronia
	var sync := get_node_or_null("../SyncAnalysisMode")
	if sync and sync.has_signal("analysis_toggled"):
		sync.analysis_toggled.connect(Callable(self, "_on_analysis_toggled"))

func _input(event: InputEvent) -> void:
	if _mouse_captured and event is InputEventMouseMotion:
		# Rotacionar jogador com mouse (desktop)
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotate_x(-event.relative.y * mouse_sensitivity)
		camera.rotation.x = clamp(camera.rotation.x, -PI / 2.2, PI / 2.2)
	if event is InputEventScreenDrag and event.position.x > get_viewport().get_visible_rect().size.x * 0.45:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotate_x(-event.relative.y * mouse_sensitivity)
		camera.rotation.x = clamp(camera.rotation.x, -PI / 2.2, PI / 2.2)

	if event is InputEventKey and event.pressed and event.keycode == interaction_key:
		_check_interaction()

	if event is InputEventKey and event.pressed and event.keycode == KEY_F:
		var sync := get_node_or_null("../SyncAnalysisMode")
		if sync:
			sync.toggle_analysis()

func _physics_process(delta: float) -> void:
	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	if direction:
		velocity.x = direction.x * move_speed
		velocity.z = direction.z * move_speed
	else:
		velocity.x = move_toward(velocity.x, 0, move_speed)
		velocity.z = move_toward(velocity.z, 0, move_speed)

	if not is_on_floor():
		velocity.y -= 9.8 * delta
	else:
		velocity.y = 0.0
	move_and_slide()

func interact() -> void:
	_check_interaction()

func take_damage(amount: int) -> void:
	integrity = maxi(0, integrity - amount)
	print("Integridade de Sintia: ", integrity)
	if integrity == 0:
		GameManager.load_metro()

func _check_interaction() -> void:
	var from_position := global_position
	var to_position := from_position + (-transform.basis.z * interaction_range)

	var space_state := get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(from_position, to_position)
	query.collide_with_areas = true
	var result := space_state.intersect_ray(query)

	if result.has("collider"):
		var collider: Object = result["collider"]
		if collider.has_method("interact"):
			collider.interact()
		elif collider.get_parent().has_method("interact"):
			collider.get_parent().interact()

func add_memory_fragment(fragment_id: String, text: String, emotion: String = "neutral") -> void:
	memory_fragments.append({
		"id": fragment_id,
		"text": text,
		"emotion": emotion,
		"timestamp": Time.get_ticks_msec()
	})
	print("Fragmento de memória adicionado: ", fragment_id)

	# Notificar o Modo Análise de Sincronia
	var sync := get_node_or_null("../SyncAnalysisMode")
	if sync and sync.has_method("add_memory_fragment"):
		sync.add_memory_fragment(fragment_id, text, emotion)
		sync.reveal_fragment(fragment_id)
	GameManager.add_memory_fragment(fragment_id)

func _on_analysis_toggled(active: bool) -> void:
	if active:
		print("Sintia entrou no Modo Análise de Sincronia.")
	else:
		print("Sintia saiu do Modo Análise de Sincronia.")

func get_directive_state(directive_index: int) -> bool:
	if ethics_system and ethics_system.has_method("is_intact"):
		return ethics_system.is_intact(directive_index)
	return true

func break_directive(directive_index: int) -> void:
	if ethics_system and ethics_system.has_method("break_directive"):
		ethics_system.break_directive(directive_index)
