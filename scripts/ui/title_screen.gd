class_name TitleScreen
extends Control

signal game_started(pantheon_id: String)
signal game_loaded(save_id: String)
signal options_opened()
signal game_quit()

@onready var btn_novo_jogo: Button = _get_or_create_button("BtnNovoJogo", "Novo Jogo", 0.0)
@onready var btn_carregar: Button = _get_or_create_button("BtnCarregar", "Carregar", 0.15)
@onready var btn_opcoes: Button = _get_or_create_button("BtnOpcoes", "Opções", 0.30)
@onready var btn_sair: Button = _get_or_create_button("BtnSair", "Sair", 0.45)

func _ready() -> void:
	btn_novo_jogo.pressed.connect(_on_novo_jogo_pressed)
	btn_carregar.pressed.connect(_on_carregar_pressed)
	btn_opcoes.pressed.connect(_on_opcoes_pressed)
	btn_sair.pressed.connect(_on_sair_pressed)
	print("[TitleScreen] Menu inicial carregado")

func _get_or_create_button(name: String, text: String, offset_y: float) -> Button:
	var btn: Button = get_node_or_null(name)
	if btn == null:
		btn = Button.new()
		btn.name = name
		btn.text = text
		btn.size = Vector2(240, 50)
		btn.position = Vector2(size.x / 2.0 - 120, size.y / 2.0 - 100 + offset_y * 100)
		add_child(btn)
	return btn

func _on_novo_jogo_pressed() -> void:
	print("[TitleScreen] Novo jogo selecionado")
	game_started.emit("greek")

func _on_carregar_pressed() -> void:
	print("[TitleScreen] Carregar jogo selecionado")
	game_loaded.emit("save_1")

func _on_opcoes_pressed() -> void:
	print("[TitleScreen] Opções selecionado")
	options_opened.emit()

func _on_sair_pressed() -> void:
	print("[TitleScreen] Sair selecionado")
	game_quit.emit()
	get_tree().quit()
