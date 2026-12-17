extends CharacterBody3D

# Mira — Androide de segurança série S-9
# Antagonista que persegue Sintia acreditando que ela causou o Colapso
# Perseguição scriptada: Mira aparece, persegue Sintia, e se aproxima demais, o jogo entra em estado de evasão

@export var chase_speed := 6.0
@export var patrol_speed := 3.0
@export var detection_range := 8.0
@export var attack_range := 1.5
@export var chase_duration := 10.0  # segundos de perseguição antes de desistir

var state: String = "patrol"  # patrol / chase / lost
var target: Node3D = null
var chase_timer: float = 0.0
var patrol_path: Array[Vector3] = []
var patrol_index: int = 0
var attack_cooldown: float = 0.0

signal mira_spotted()
signal mira_lost()
signal mira_attacked()

func _ready() -> void:
	target = get_tree().get_first_node_in_group("player") as Node3D
	state = "patrol"
	print("Mira inicializada. Estado: patrulha.")

func _physics_process(delta: float) -> void:
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	if not target:
		target = get_tree().get_first_node_in_group("player") as Node3D
		if not target:
			return

	var distance := global_position.distance_to(target.global_position)

	match state:
		"patrol":
			_patrol(delta)
			if distance < detection_range:
				state = "chase"
				mira_spotted.emit()
				print("Mira avistou Sintia! Iniciando perseguição.")

		"chase":
			_chase(delta)
			chase_timer += delta
			if chase_timer >= chase_duration:
				state = "lost"
				chase_timer = 0
				mira_lost.emit()
				print("Mira perdeu o rastro de Sintia.")
			elif distance < attack_range and attack_cooldown <= 0.0:
				attack_cooldown = 1.5
				mira_attacked.emit()
				print("Mira atacou Sintia!")
				if target.has_method("take_damage"):
					target.take_damage(20)

		"lost":
			_patrol(delta)
			if distance < detection_range:
				state = "chase"
				chase_timer = 0

func _patrol(delta: float) -> void:
	velocity = Vector3.ZERO
	var direction := Vector3(1, 0, 0)  # patrulha simples em linha reta
	velocity.x = direction.x * patrol_speed
	velocity.z = direction.z * patrol_speed
	move_and_slide()

func _chase(delta: float) -> void:
	var direction := (target.global_position - global_position).normalized()
	velocity.x = direction.x * chase_speed
	velocity.z = direction.z * chase_speed
	move_and_slide()

	# Olhar para o jogador
	look_at(target.global_position, Vector3(0, 1, 0))

func is_chasing() -> bool:
	return state == "chase"

func get_state() -> String:
	return state
