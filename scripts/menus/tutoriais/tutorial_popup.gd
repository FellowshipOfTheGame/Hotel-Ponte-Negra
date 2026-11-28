extends CanvasLayer
class_name TutorialPopup

## Emitido quando o jogador fecha o tutorial
signal tutorial_fechado

## Guarda quais tutoriais já foram vistos. Por ser static, sobrevive ao reload da fase (ex: ao morrer e reviver).
static var _vistos : Dictionary = {}

@export_category("Conteúdo")
## Identifica este tutorial. Use um id diferente para cada fase/tutorial.
@export var id_tutorial : String = "inicio"
@export var titulo : String = "Como jogar"
@export_multiline var texto_intro : String = "Explore o hotel com cuidado. Seus passos fazem barulho e podem ser ouvidos por quem vive aqui."
@export_multiline var texto_camera : String = "Mova o mouse (ou o analógico direito) para girar a câmera."
## Descrição -> lista de ações do Input Map. As teclas mostradas acompanham o que o jogador configurou.
@export var controles : Dictionary = {
	"Andar": ["movimento_frente", "movimento_esquerda", "movimento_tras", "movimento_direita"],
	"Correr (gasta stamina)": ["correr"],
	"Agachar": ["agachar"],
	"Interagir": ["interacao"],
	"Pausar": ["_pausa"],
}
@export var texto_botao : String = "Entendi"

@export_category("Comportamento")
## Se marcado, o tutorial aparece só na primeira vez (até fechar o jogo).
@export var mostrar_apenas_uma_vez : bool = true

var _raiz : Control

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 50

	if mostrar_apenas_uma_vez and _vistos.get(id_tutorial, false):
		queue_free()
		return

	_construir_interface()
	_abrir()

func _abrir() -> void:
	# Espera um frame (e o fim de uma transição de fase, se houver), senão o SceneManager
	# ou a câmera desfazem a pausa e o mouse capturado logo depois que o tutorial abre.
	await get_tree().process_frame
	var gerenciador = get_node_or_null("/root/SceneManager")
	while gerenciador and gerenciador.em_transicao:
		await get_tree().process_frame

	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _construir_interface() -> void:
	_raiz = Control.new()
	_raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_raiz)

	var fundo := ColorRect.new()
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	fundo.color = Color(0, 0, 0, 0.65)
	_raiz.add_child(fundo)

	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	_raiz.add_child(centro)

	var painel := PanelContainer.new()
	painel.custom_minimum_size = Vector2(560, 0)
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0.07, 0.05, 0.05, 0.96)
	estilo.border_color = Color(0.55, 0.12, 0.12)
	estilo.set_border_width_all(2)
	estilo.set_corner_radius_all(6)
	estilo.set_content_margin_all(28)
	painel.add_theme_stylebox_override("panel", estilo)
	centro.add_child(painel)

	var caixa := VBoxContainer.new()
	caixa.add_theme_constant_override("separation", 14)
	painel.add_child(caixa)

	var label_titulo := Label.new()
	label_titulo.text = titulo
	label_titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label_titulo.add_theme_font_size_override("font_size", 30)
	label_titulo.add_theme_color_override("font_color", Color(0.85, 0.25, 0.25))
	caixa.add_child(label_titulo)

	if texto_intro != "":
		caixa.add_child(_criar_texto(texto_intro))

	caixa.add_child(HSeparator.new())

	var grade := GridContainer.new()
	grade.columns = 2
	grade.add_theme_constant_override("h_separation", 28)
	grade.add_theme_constant_override("v_separation", 8)
	caixa.add_child(grade)

	for descricao in controles:
		var acoes : Array = controles[descricao]
		var tecla := Label.new()
		tecla.text = _texto_das_acoes(acoes)
		tecla.custom_minimum_size = Vector2(190, 0)
		tecla.add_theme_color_override("font_color", Color(0.95, 0.85, 0.5))
		grade.add_child(tecla)

		var explicacao := Label.new()
		explicacao.text = str(descricao)
		explicacao.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grade.add_child(explicacao)

	if texto_camera != "":
		caixa.add_child(_criar_texto(texto_camera))

	var botao := Button.new()
	botao.text = texto_botao
	botao.custom_minimum_size = Vector2(180, 42)
	botao.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	botao.pressed.connect(_fechar)
	caixa.add_child(botao)
	botao.grab_focus()

	_raiz.modulate.a = 0.0
	create_tween().tween_property(_raiz, "modulate:a", 1.0, 0.3)

func _criar_texto(conteudo: String) -> Label:
	var label := Label.new()
	label.text = conteudo
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return label

func _texto_das_acoes(acoes: Array) -> String:
	var nomes : Array[String] = []
	for acao in acoes:
		if InputMap.has_action(acao):
			nomes.append(_nome_da_tecla(acao))
	return " / ".join(nomes)

func _nome_da_tecla(acao: StringName) -> String:
	var eventos := InputMap.action_get_events(acao)
	for evento in eventos:
		if evento is InputEventKey:
			return evento.as_text().get_slice(" (", 0)
		if evento is InputEventMouseButton:
			return evento.as_text()
	if eventos.size() > 0:
		return eventos[0].as_text()
	return "?"

func _fechar() -> void:
	_vistos[id_tutorial] = true
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	tutorial_fechado.emit()
	queue_free()
