extends PlayerState

class_name PlayerIdle

@export var deceleration: float = 60.0 # m/s²

func Enter():
	init()

func Physics_Update(_delta: float):
	var direction : Vector3 = input_direction()

	if direction != Vector3.ZERO:
		Transitioned.emit(self, "playerwalking")
		return

	player.velocity.x = move_toward(player.velocity.x, 0, deceleration * _delta)
	player.velocity.z = move_toward(player.velocity.z, 0, deceleration * _delta)


func Update(delta : float):
	if stamina < stamina_max:
		inc_stamina(delta)
	if cold_down_run > 0:
		dec_coldDown(delta)
	if stamina == stamina_max:
		tired = false
