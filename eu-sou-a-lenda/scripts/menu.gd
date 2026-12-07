extends Control

@onready var botaoJogar = $Painel/BotaoJogar
@onready var botaoSair = $Painel/BotaoSair
@onready var titulo = $Painel/Titulo

func _ready():
	get_tree().paused = false
	var caminhoFonte = "res://assets/ui/fonts/CheapHorror.ttf"
	if ResourceLoader.exists(caminhoFonte):
		var fonte = load(caminhoFonte)
		if fonte is Font:
			titulo.add_theme_font_override("font", fonte)
	botaoJogar.pressed.connect(iniciarJogo)
	botaoSair.pressed.connect(sairJogo)
	botaoJogar.grab_focus()

func iniciarJogo():
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func sairJogo():
	get_tree().quit()
