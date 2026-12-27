extends CharacterBody3D

# Mira — Androide de segurança série S-9.
# Patrulha por waypoints (nós filhos de PatrolPath), detecção com linha de
# visão (raycast), estados patrol/chase/suspicion, ataque com recarga.

@export var chase_speed := 6.0
@export var patrol_speed := 3.0
@export var detection_range := 8.0
@export var attack_range := 1.5
@export var chase_duration := 10.0  # segundos de perseguição antes de desistir
@export var suspicion_duration := 5.0  # segundos investigando o último local
@export var waypoints_path: NodePath = "PatrolPath"

var state := "patrol"  # patrol / chase / suspicion
var target: Node3D = null
var chase_timer := 0.0
var suspicion_timer := 0.0
var patrol_points: Array[Vector3] = []
var patrol_index := 0
var attack_cooldown := 0.0
var last_seen := Vector3.ZERO

signal mira_spotted()
signal mira_lost()
signal mira_attacked()

func _ready() -> void:
	_load_waypoints()
	print("Mira inicializada. Estado: patrulha.")

func _load_waypoints() -> void:
	var path_node := get_node_or_null(waypoints_path)
	if path_node:
		for child in path_node.get_children():
			var marker := child as Node3D
			if marker:
				patrol_points.append(marker.global_position)
	if patrol_points.is_empty():
		# Fallback: patrulha em torno da posição atual
		patrol_points = [global_position, global_position + Vector3(5, 0, 0)]

func _physics_process(delta: float) -> void:
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	if not target:
		target = get_tree().get_first_node_in_group("player") as Node3D
		if not target:
			return
	var distance := global_position.distance_to(target.global_position)
	var sees_player := distance <= detection_range and _has_line_of_sight()
	match state:
		"patrol":
			_follow_patrol()
			if sees_player:
				_start_chase()
		"chase":
			chase_timer += delta
			if sees_player:
				last_seen = target.global_position
				chase_timer = 0.0
			_move_toward(target.global_position, chase_speed)
			if distance <= attack_range and attack_cooldown <= 0.0:
				_attack()
			elif chase_timer >= chase_duration:
				state = "suspicion"
				suspicion_timer = 0.0
				mira_lost.emit()
				_emit_bus_lost()
				print("Mira perdeu o rastro. Investigando o último local.")
		"suspicion":
			suspicion_timer += delta
			_move_toward(last_seen, patrol_speed)
			if sees_player:
				_start_chase()
			elif suspicion_timer >= suspicion_duration:
				state = "patrol"
				print("Mira voltou à patrulha.")

func _start_chase() -> void:
	state = "chase"
	chase_timer = 0.0
	last_seen = target.global_position
	mira_spotted.emit()
	var bus := get_node_or_null("/root/EventBus")
	if bus:
		bus.emit_mira_spotted()
	print("Mira avistou Sintia! Iniciando perseguição.")

func _attack() -> void:
	attack_cooldown = 1.5
	mira_attacked.emit()
	var bus := get_node_or_null("/root/EventBus")
	if bus:
		bus.emit_mira_attacked()
	if target and target.has_method("take_damage"):
		target.take_damage(20)
	print("Mira atacou Sintia!")

func _emit_bus_lost() -> void:
	var bus := get_node_or_null("/root/EventBus")
	if bus:
		bus.emit_mira_lost()

func _has_line_of_sight() -> bool:
	var space := get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(global_position, target.global_position)
	var exclude: Array[RID] = [get_rid()]
	query.exclude = exclude
	query.collide_with_areas = false
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return false
	return hit.get("collider") == target

func _follow_patrol() -> void:
	if patrol_points.is_empty():
		return
	var goal := patrol_points[patrol_index]
	_move_toward(goal, patrol_speed)
	if global_position.distance_to(goal) < 0.5:
		patrol_index = (patrol_index + 1) % patrol_points.size()

func _move_toward(goal: Vector3, speed: float) -> void:
	var offset := goal - global_position
	offset.y = 0.0
	if offset.length() > 0.05:
		velocity = offset.normalized() * speed
		look_at(Vector3(goal.x, global_position.y, goal.z), Vector3.UP)
	else:
		velocity = Vector3.ZERO
	move_and_slide()

func is_chasing() -> bool:
	return state == "chase"

func get_state() -> String:
	return state
