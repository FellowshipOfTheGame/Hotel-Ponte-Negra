extends PlayerState
class_name PlayerMoving

static var running : bool
static var crouched : bool

@export var noise_intensity: float = 5.0
@export var aceleracao: float = 35.0       # m/s²
@export var velocidade_giro: float = 12.0  # quão rápido o modelo vira

var step_delay: float = 0.35
var step_timer: float = 0.0

func Enter():
	init()
	step_timer = step_delay / 2.0

func move(velocity: float, delta: float) -> void:
	var direction : Vector3 = input_direction()

	if direction == Vector3.ZERO:
		step_timer = 0.0
		Transitioned.emit(self, "playeridle")
		return

	var horiz := Vector3(player.velocity.x, 0, player.velocity.z)
	horiz = horiz.move_toward(direction * velocity, aceleracao * delta)
	player.velocity.x = horiz.x
	player.velocity.z = horiz.z

	var yaw_alvo := atan2(-direction.x, -direction.z)
	player.rotation.y = lerp_angle(player.rotation.y, yaw_alvo, 1.0 - exp(-velocidade_giro * delta))

	if player.is_on_floor():
		step_timer -= delta
		if step_timer <= 0:
			player.make_noise(noise_intensity)
			player.play_footstep()
			step_timer = step_delay
