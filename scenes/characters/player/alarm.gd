extends Node3D

@export var pitch_perseguicao: float = 1.9
@export var duracao_rampa: float = 2.0

@onready var audio_stream_player: AudioStreamPlayer3D = $AudioStreamPlayer3D
@onready var radius: float = $AlarmArea.get_node("CollisionShape3D").shape.radius

var monsters_nearby: Array[Node3D] = []
var modo_perseguicao: bool = false

var _pitch_inicial: float = 1.0
var _tempo_rampa: float = 0.0

func _ready() -> void:
	EventBus.chase_started.connect(_on_chase_started)
	EventBus.chase_ended.connect(_on_chase_ended)
	audio_stream_player.finished.connect(_on_audio_finished)

func _process(delta: float) -> void:
	if modo_perseguicao:
		_tempo_rampa += delta
		var t := 1.0
		if duracao_rampa > 0.0:
			t = clampf(_tempo_rampa / duracao_rampa, 0.0, 1.0)
		audio_stream_player.pitch_scale = lerp(_pitch_inicial, pitch_perseguicao, t)
		return

	var closest_monster_dist = get_closest_monster_pos()
	if closest_monster_dist != null:
		var t := clampf(closest_monster_dist / radius, 0.0, 1.0)
		audio_stream_player.pitch_scale = lerp(2.0, 1.0, t)

func set_modo_perseguicao(ativo: bool) -> void:
	if ativo and not modo_perseguicao:
		_pitch_inicial = audio_stream_player.pitch_scale if audio_stream_player.playing else 1.0
		_tempo_rampa = 0.0

	modo_perseguicao = ativo
	if ativo:
		if not audio_stream_player.playing:
			audio_stream_player.pitch_scale = _pitch_inicial
			audio_stream_player.play()
	elif monsters_nearby.is_empty():
		audio_stream_player.stop()

func _on_chase_started() -> void:
	set_modo_perseguicao(true)

func _on_chase_ended() -> void:
	set_modo_perseguicao(false)

func _on_audio_finished() -> void:
	if modo_perseguicao or not monsters_nearby.is_empty():
		audio_stream_player.play()

func _on_alarm_area_body_exited(body: Node3D) -> void:
	monsters_nearby.erase(body)
	if monsters_nearby.is_empty() and not modo_perseguicao:
		audio_stream_player.stop()

func _on_alarm_area_body_entered(body: Node3D) -> void:
	if not audio_stream_player.playing:
		audio_stream_player.play()
	if body not in monsters_nearby:
		monsters_nearby.append(body)

func get_closest_monster_pos():
	if monsters_nearby.is_empty():
		return null

	var closest_distance := INF
	for monster in monsters_nearby:
		if not is_instance_valid(monster):
			continue
		closest_distance = minf(closest_distance, global_position.distance_to(monster.global_position))

	return closest_distance if closest_distance != INF else null
