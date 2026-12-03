extends Door

@export var force_max : float = 10
@export var intervalo_som : float = 0.5
@export var variacao_pitch : float = 0.1

@onready var audio: AudioStreamPlayer3D = $AudioStreamPlayer3D

var collision : CollisionShape3D
var mesh : MeshInstance3D
var force : float
var _cooldown_som : float = 0.0

signal pushing(current : float)

func _on_interact(_interactor: Node):
	if aberta:
		return

	force += 1
	pushing.emit(force)

	if _cooldown_som <= 0.0:
		audio.pitch_scale = randf_range(1.0 - variacao_pitch, 1.0 + variacao_pitch)
		audio.play()
		_cooldown_som = intervalo_som

func _ready() -> void:
	init()

	collision = $CollisionShape3D
	mesh = $Mesh
	aberta = false

func _physics_process(delta: float) -> void:
	_cooldown_som = maxf(_cooldown_som - delta, 0.0)

	if !aberta and force >= force_max:
		force = 0
		pushing.emit(force)

		open()

	if !aberta and force > 0:
		force = max(force-0.05, 0)
		pushing.emit(force)

func get_force_max() -> float:
	return force_max
