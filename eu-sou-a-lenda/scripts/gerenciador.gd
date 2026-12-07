extends Node

@onready var jogador = $"../Player"
@onready var iluminacao = $"../Iluminacao"
@onready var telaVitoria = $"../Interface/TelaVitoria"
@onready var telaDerrota = $"../Interface/TelaDerrota"
@onready var telaPausa = $"../Interface/TelaPausa"
@onready var contador = $"../Interface/ContadorVampiros"
@onready var contadorFinal = $"../Interface/TelaVitoria/Painel/Contador"
@onready var subtituloVitoria = $"../Interface/TelaVitoria/Painel/Subtitulo"

var cenaVampiro = preload("res://scenes/vampiro.tscn")
var vampirosEliminados: int = 0
var tempoReforco: float = 0.0
var proximoPonto: int = 0
var terminou: bool = false
var pontosAparecimento = [
	Vector2(-300, -150), Vector2(1680, -150), Vector2(1670, 1010),
	Vector2(-310, 1010), Vector2(620, 1070), Vector2(1100, -230)
]

func _ready():
	add_to_group("gerenciador")
	get_tree().paused = false
	telaVitoria.hide()
	telaPausa.hide()
	for inimigo in get_tree().get_nodes_in_group("inimigos"):
		inimigo.tree_exited.connect(registrarEliminacao)
	atualizarContador()
	iluminacao.periodoMudou.connect(atualizarPeriodo)
	iluminacao.diaMudou.connect(atualizarDia)
	jogador.disparou.connect($"../SomTiro".play)
	jogador.sofreuDano.connect($"../SomDano".play)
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

func _input(event):
	if event.is_action_pressed("ui_cancel") and not event.is_echo() and not terminou and not telaDerrota.visible:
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
	if terminou or not is_inside_tree():
		return
	vampirosEliminados += 1
	atualizarContador()

func coletarSuprimento():
	if not terminou and jogador.vida > 0:
		mostrarVitoria("coleta")

func atualizarContador():
	contador.text = "AMEAÇAS ELIMINADAS: %d" % vampirosEliminados

func atualizarPeriodo(_periodo):
	tempoReforco = 0.0

func atualizarDia(_dia):
	if iluminacao.diaAtual >= 3 and jogador.vida > 0 and not terminou:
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

func repetirAmbiente():
	if not terminou:
		$"../MusicaAmbiente".play()

func mostrarVitoria(motivo: String):
	if terminou:
		return
	terminou = true
	subtituloVitoria.text = "ITEM-CHAVE ENCONTRADO\nPróxima fase desbloqueada." if motivo == "coleta" else "TRÊS DIAS SOBREVIVIDOS\nPróxima fase desbloqueada."
	contadorFinal.text = "AMEAÇAS ELIMINADAS: %d" % vampirosEliminados
	$"../Interface/Objetivo".hide()
	contador.hide()
	$"../Interface/BarraVida".hide()
	iluminacao.get_node("Relogio").hide()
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
