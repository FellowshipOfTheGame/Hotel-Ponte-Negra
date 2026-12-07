extends Node3D

@export var enemy_scene: PackedScene
@export var spawn_point: Node3D
@export var puzzle_group: String = "PortaFinal"

@export_group("Perseguição final")
@export var velocidade_final: float = 4.5
@export var som_perseguicao_final: AudioStream
@export var pitch_som_final: float = 1.3
@export var volume_som_final_db: float = 0.0

var _enemy: Node3D = null
var _final_iniciado: bool = false
var _audio: AudioStreamPlayer

func _ready() -> void:
	_audio = AudioStreamPlayer.new()
	add_child(_audio)
	EventBus.puzzle_solved.connect(_on_puzzle_solved)

func _on_puzzle_solved(group: String) -> void:
	if group != puzzle_group or _final_iniciado:
		return
	_final_iniciado = true

	await _tocar_som_final()

	_spawn()
	await get_tree().physics_frame
	_iniciar_perseguicao_final()

func _tocar_som_final() -> void:
	if som_perseguicao_final == null:
		return

	_audio.stream = som_perseguicao_final
	_audio.pitch_scale = pitch_som_final
	_audio.volume_db = volume_som_final_db
	_audio.play()

	var duracao := som_perseguicao_final.get_length() / maxf(pitch_som_final, 0.01)
	if duracao > 0.0:
		await get_tree().create_timer(duracao).timeout
	else:
		await _audio.finished

func _spawn() -> void:
	if enemy_scene == null:
		push_warning("MonsterDirector: enemy_scene não definido")
		return
	_enemy = enemy_scene.instantiate() as Node3D
	get_parent().add_child(_enemy)
	_enemy.global_transform = spawn_point.global_transform if spawn_point else global_transform

func _iniciar_perseguicao_final() -> void:
	if not is_instance_valid(_enemy):
		return
	var chasing: EnemyChasing = _enemy.get_node_or_null("StateMachine/EnemyChasing")
	if chasing:
		chasing.speed = velocidade_final
		chasing.nunca_desistir = true

	var sm: StateMachine = _enemy.get_node_or_null("StateMachine")
	if sm and sm.current_state:
		var atual: State = sm.current_state
		atual.Transitioned.emit(atual, "enemychasing")

	EventBus.chase_started.emit()
