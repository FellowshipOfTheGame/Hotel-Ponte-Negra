extends CharacterBody3D

## Configurações de Combate
@export var attack_cooldown: float = 2.0

@export_group("Som de movimento")
@export var som_movimento: AudioStream
@export var pitch_movimento: float = 0.9
@export var velocidade_minima_som: float = 0.2

var can_attack: bool = true

@onready var action_cast: ShapeCast3D = $ActionComponent
@onready var enemyChasing: Node = $StateMachine/EnemyChasing
@onready var movement_audio: AudioStreamPlayer3D = get_node_or_null("MovementPlayer")

func _ready() -> void:
	if movement_audio:
		movement_audio.stream = som_movimento
		movement_audio.pitch_scale = pitch_movimento
		movement_audio.finished.connect(_on_movement_audio_finished)

func _physics_process(delta: float) -> void:
	apply_gravity(delta)
	if can_attack:
		check_attack_collision()
	
	if is_inside_tree(): # Evita erros no restart
		move_and_slide()
		_atualizar_som_movimento()

func _esta_se_movendo() -> bool:
	var v := get_real_velocity()
	return is_on_floor() and Vector2(v.x, v.z).length() > velocidade_minima_som

func _atualizar_som_movimento() -> void:
	if movement_audio == null or movement_audio.stream == null:
		return

	if _esta_se_movendo():
		if not movement_audio.playing:
			movement_audio.play()
	elif movement_audio.playing:
		movement_audio.stop()

func _on_movement_audio_finished() -> void:
	if _esta_se_movendo():
		movement_audio.play()

func check_attack_collision() -> void:
	action_cast.force_shapecast_update()
	
	if action_cast.is_colliding():
		for i in action_cast.get_collision_count():
			var collider = action_cast.get_collider(i)
			if collider.is_in_group("Player"):
				execute_attack()
				collider.get_node("State Machine").current_state.die()
				
				break

func execute_attack() -> void:
	can_attack = false
	#print("Inimigo atacou o alvo detectado!")
	
	
	await get_tree().create_timer(attack_cooldown).timeout
	can_attack = true

func apply_gravity(delta: float) -> void:
	if not is_on_floor():
		var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")
		velocity.y -= gravity * delta

func _on_body_entered(body):
	if body is Player:
		body.morrer()
