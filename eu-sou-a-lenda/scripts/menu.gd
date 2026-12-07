extends Control
@onready var botaoJogar = $Painel/BotaoJogar
@onready var botaoSair = $Painel/BotaoSair
func _ready():
	get_tree().paused = false
	botaoJogar.pressed.connect(iniciarJogo)
	botaoSair.pressed.connect(sairJogo)
	botaoJogar.grab_focus()
func iniciarJogo():
	get_tree().change_scene_to_file("res://scenes/main.tscn")
func sairJogo():
	get_tree().quit()
