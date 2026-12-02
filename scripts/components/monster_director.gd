extends Node3D
## Controla o monstro do Level 3:
## - spawna depois de X toques na vinha (antes disso, só toca os sons de aviso);
## - quando as vinhas secam (puzzle resolvido), começa a perseguição final:
##   se o monstro já existe, entra em chasing; se não, spawna já em chasing.

@export var enemy_scene: PackedScene
@export var spawn_point: Node3D
@export var puzzle_group: String = "PortaFinal"
@export var toques_para_spawn: int = 3

@export_group("Perseguição final")
@export var velocidade_final: float = 4.5

@export_group("Sons")
## Um som por toque antes do spawn: [0] = 1º toque, [1] = 2º toque... (vazio = sem som)
@export var sons_aviso: Array[AudioStream] = []
@export var som_spawn: AudioStream
@export var som_perseguicao_final: AudioStream

var _toques: int = 0
var _enemy: Node3D = null
var _final_iniciado: bool = false
var _audio: AudioStreamPlayer

func _ready() -> void:
	_audio = AudioStreamPlayer.new()
	add_child(_audio)
	EventBus.vine_touched.connect(_on_vine_touched)
	EventBus.puzzle_solved.connect(_on_puzzle_solved)

func _on_vine_touched(posicao: Vector3) -> void:
	if _final_iniciado or is_instance_valid(_enemy):
		return

	_toques += 1
	if _toques < toques_para_spawn:
		var i := _toques - 1
		if i < sons_aviso.size():
			_tocar(sons_aviso[i])
		return

	_tocar(som_spawn)
	_spawn()
	# O monstro chega "de fora", guiado pelo barulho do último toque
	await get_tree().physics_frame
	_mandar_investigar(posicao)

func _on_puzzle_solved(group: String) -> void:
	if group != puzzle_group or _final_iniciado:
		return
	_final_iniciado = true

	_tocar(som_perseguicao_final)
	if not is_instance_valid(_enemy):
		_spawn()
	# Espera um frame de física para o NavigationAgent do monstro estar pronto
	await get_tree().physics_frame
	_iniciar_perseguicao_final()

func _spawn() -> void:
	if enemy_scene == null:
		push_warning("MonsterDirector: enemy_scene não definido")
		return
	_enemy = enemy_scene.instantiate() as Node3D
	get_parent().add_child(_enemy)
	_enemy.global_transform = spawn_point.global_transform if spawn_point else global_transform

func _mandar_investigar(posicao: Vector3) -> void:
	if not is_instance_valid(_enemy):
		return
	var memory: EnemyMemory = _enemy.get_node_or_null("EnemyMemory")
	if memory:
		memory.last_noise_pos = posicao
		memory.last_noise_score = 0.0
		memory.has_noise_to_investigate = true
	_trocar_estado("enemyinvestigate")

func _iniciar_perseguicao_final() -> void:
	if not is_instance_valid(_enemy):
		return
	var chasing: EnemyChasing = _enemy.get_node_or_null("StateMachine/EnemyChasing")
	if chasing:
		chasing.speed = velocidade_final
		chasing.nunca_desistir = true
	_trocar_estado("enemychasing")

func _trocar_estado(nome: String) -> void:
	var sm: StateMachine = _enemy.get_node_or_null("StateMachine")
	if sm and sm.current_state:
		var atual: State = sm.current_state
		atual.Transitioned.emit(atual, nome)

func _tocar(stream: AudioStream) -> void:
	if stream == null:
		return
	_audio.stream = stream
	_audio.play()
