extends Node
@onready var jogador = $"../Player"
@onready var telaVitoria = $"../Interface/TelaVitoria"
@onready var telaDerrota = $"../Interface/TelaDerrota"
@onready var telaPausa = $"../Interface/TelaPausa"
@onready var contador = $"../Interface/ContadorVampiros"
@onready var contadorFinal = $"../Interface/TelaVitoria/Painel/Contador"
var totalVampiros: int = 0
var vampirosEliminados: int = 0
var terminou: bool = false
func _ready():
	get_tree().paused = false
	telaVitoria.hide()
	telaPausa.hide()
	for inimigo in get_tree().get_nodes_in_group("inimigos"):
		totalVampiros += 1
		inimigo.tree_exited.connect(registrarEliminacao)
	atualizarContador()
	jogador.disparou.connect(reproduzirTiro)
	jogador.sofreuDano.connect(reproduzirDano)
	$"../MusicaAmbiente".finished.connect(repetirAmbiente)
	$"../Interface/TelaVitoria/Painel/BotaoNovamente".pressed.connect(reiniciar)
	$"../Interface/TelaPausa/Painel/BotaoContinuar".pressed.connect(alternarPausa)
	$"../Interface/TelaPausa/Painel/BotaoReiniciar".pressed.connect(reiniciar)
	$"../Interface/TelaPausa/Painel/BotaoMenu".pressed.connect(voltarMenu)
func _input(event):
	if event.is_action_pressed("ui_cancel") and not event.is_echo():
		if not terminou and not telaDerrota.visible:
			alternarPausa()
			get_viewport().set_input_as_handled()
func alternarPausa():
	if terminou or telaDerrota.visible:
		return
	var pausado = not get_tree().paused
	telaPausa.visible = pausado
	get_tree().paused = pausado
	if pausado:
		$"../Interface/TelaPausa/Painel/BotaoContinuar".grab_focus()
func registrarEliminacao():
	if not is_inside_tree() or terminou:
		return
	vampirosEliminados += 1
	atualizarContador()
	if vampirosEliminados >= totalVampiros and totalVampiros > 0 and jogador.vida > 0:
		mostrarVitoria()
func atualizarContador():
	contador.text = "VAMPIROS: %d/%d" % [vampirosEliminados, totalVampiros]
	contadorFinal.text = "VAMPIROS ELIMINADOS: %d/%d" % [vampirosEliminados, totalVampiros]
func reproduzirTiro():
	$"../SomTiro".play()
func reproduzirDano():
	$"../SomDano".play()
func repetirAmbiente():
	if not terminou:
		$"../MusicaAmbiente".play()
func mostrarVitoria():
	terminou = true
	telaVitoria.show()
	$"../SomVitoria".play()
	$"../Interface/TelaVitoria/Painel/BotaoNovamente".grab_focus()
	get_tree().paused = true
func reiniciar():
	get_tree().paused = false
	get_tree().reload_current_scene()
func voltarMenu():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/menu.tscn")
