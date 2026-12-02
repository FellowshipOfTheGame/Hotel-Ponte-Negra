extends EnemyState
class_name EnemyIdle

@export var rondar: bool = false
@export var intervalo_rondar: Vector2 = Vector2(6.0, 10.0) # segundos (mín, máx)
@export var raio_rondar: Vector2 = Vector2(5.0, 9.0)       # distância do player (mín, máx)

var _timer_rondar: float = 0.0

func Enter():
	super.Enter()
	start_hearing()
	if not noise_detected.is_connected(on_noise_detected):
		noise_detected.connect(on_noise_detected)
	_timer_rondar = randf_range(intervalo_rondar.x, intervalo_rondar.y)
	print("Entrou em idle")

func Update(_delta: float):
	pass

func Physics_Update(delta: float):
	if is_player_in_proximity():
		Transitioned.emit(self, "enemychasing")
		return

	if rondar and player and memory:
		_timer_rondar -= delta
		if _timer_rondar <= 0.0:
			var dir := Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).normalized()
			memory.last_noise_pos = player.global_position + dir * randf_range(raio_rondar.x, raio_rondar.y)
			memory.last_noise_score = 0.0
			memory.has_noise_to_investigate = true
			Transitioned.emit(self, "enemyinvestigate")

func on_noise_detected(_pos: Vector3, _dist: float, _intensity: float, _score: float):
	Transitioned.emit(self, "enemyinvestigate")

func Exit():
	stop_hearing()
	if noise_detected.is_connected(on_noise_detected):
		noise_detected.disconnect(on_noise_detected)
