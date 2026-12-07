extends Node

@onready var jogador = $"../Player"
@onready var iluminacao = $"../Iluminacao"
@onready var telaVitoria = $"../Interface/TelaVitoria"
@onready var telaDerrota = $"../Interface/TelaDerrota"
@onready var telaPausa = $"../Interface/TelaPausa"
@onready var contador = $"../Interface/ContadorVampiros"
@onready var contadorFinal = $"../Interface/TelaVitoria/Painel/Contador"
@onready var objetivo = $"../Interface/Objetivo"
@onready var tituloVitoria = $"../Interface/TelaVitoria/Painel/Titulo"
@onready var subtituloVitoria = $"../Interface/TelaVitoria/Painel/Subtitulo"
@onready var textoBotaoVitoria = $"../Interface/TelaVitoria/Painel/BotaoNovamente/TextoBotao"

var cenaVampiro = preload("res://scenes/vampiro.tscn")
var vampirosEliminados: int = 0
var suprimentos: int = 0
var totalSuprimentos: int = 1
var diaVitoria: int = 3
var tempoReforco: float = 0.0
var proximoPonto: int = 0
var terminou: bool = false
var pontosAparecimento = [
	Vector2(-300, -150),
	Vector2(1680, -150),
	Vector2(1670, 1010),
	Vector2(-310, 1010),
	Vector2(620, 1070),
	Vector2(1100, -230)
]

func _ready():
	add_to_group("gerenciador")
	get_tree().paused = false
	telaVitoria.hide()
	telaPausa.hide()
	for inimigo in get_tree().get_nodes_in_group("inimigos"):
		inimigo.tree_exited.connect(registrarEliminacao)
	atualizarContador()
	atualizarObjetivo()
	iluminacao.periodoMudou.connect(atualizarPeriodo)
	iluminacao.diaMudou.connect(atualizarDia)
	jogador.disparou.connect(reproduzirTiro)
	jogador.sofreuDano.connect(reproduzirDano)
	$"../MusicaAmbiente".finished.connect(repetirAmbiente)
	$"../Interface/TelaVitoria/Painel/BotaoNovamente".pressed.connect(reiniciar)
	$"../Interface/TelaPausa/Painel/BotaoContinuar".pressed.connect(alternarPausa)
	$"../Interface/TelaPausa/Painel/BotaoReiniciar".pressed.connect(reiniciar)
	$"../Interface/TelaPausa/Painel/BotaoMenu".pressed.connect(voltarMenu)

func _process(delta):
	if terminou or get_tree().paused or jogador.vida <= 0:
		return
	if iluminacao.periodoAtual == "NOITE":
		tempoReforco += delta
		if tempoReforco >= 20.0:
			tempoReforco = 0.0
			chamarReforco()
	verificarVitoria()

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

func coletarSuprimento():
	if terminou or suprimentos >= totalSuprimentos:
		return
	suprimentos += 1
	atualizarObjetivo()
	mostrarVitoria("coleta")

func atualizarContador():
	contador.text = "AMEAÇAS ELIMINADAS: %d" % vampirosEliminados
	contadorFinal.text = "SUPRIMENTO: %d/%d  |  AMEAÇAS: %d" % [suprimentos, totalSuprimentos, vampirosEliminados]

func atualizarObjetivo():
	objetivo.text = "COLETE O ITEM-CHAVE OU SOBREVIVA 3 DIAS"
	atualizarContador()

func atualizarPeriodo(_periodo):
	tempoReforco = 0.0
	verificarVitoria()

func atualizarDia(_dia):
	verificarVitoria()

func verificarVitoria():
	if terminou or jogador.vida <= 0:
		return
	if iluminacao.diaAtual >= diaVitoria:
		mostrarVitoria("sobreviveu")

func chamarReforco():
	if get_tree().get_nodes_in_group("inimigos").size() >= 10:
		return
	for i in range(pontosAparecimento.size()):
		var indice = (proximoPonto + i) % pontosAparecimento.size()
		var ponto = pontosAparecimento[indice]
		if jogador.global_position.distance_to(ponto) < 320.0:
			continue
		var novoVampiro = cenaVampiro.instantiate()
		novoVampiro.position = ponto
		get_parent().add_child(novoVampiro)
		novoVampiro.tree_exited.connect(registrarEliminacao)
		proximoPonto = (indice + 1) % pontosAparecimento.size()
		return

func reproduzirTiro():
	$"../SomTiro".play()

func reproduzirDano():
	$"../SomDano".play()

func repetirAmbiente():
	if not terminou:
		$"../MusicaAmbiente".play()

func mostrarVitoria(motivo: String):
	terminou = true
	atualizarContador()
	if motivo == "coleta":
		tituloVitoria.text = "FASE CONCLUIDA"
		subtituloVitoria.text = "ITEM-CHAVE ENCONTRADO\nPróxima fase desbloqueada."
		contadorFinal.text = "AMEAÇAS ELIMINADAS: %d" % vampirosEliminados
	else:
		tituloVitoria.text = "FASE CONCLUIDA"
		subtituloVitoria.text = "TRÊS DIAS SOBREVIVIDOS\nPróxima fase desbloqueada."
		contadorFinal.text = "AMEAÇAS ELIMINADAS: %d" % vampirosEliminados
	textoBotaoVitoria.text = "JOGAR NOVAMENTE"
	objetivo.hide()
	contador.hide()
	$"../Interface/BarraVida".hide()
	var relogio = iluminacao.get_node_or_null("Relogio")
	if relogio != null:
		relogio.hide()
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
