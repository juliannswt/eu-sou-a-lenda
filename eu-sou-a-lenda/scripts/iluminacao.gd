extends Node2D
signal periodoMudou(periodo)
signal diaMudou(dia)
@export var duracaoCiclo: float = 150.0
@export_range(0.0, 24.0, 0.5) var horaInicial: float = 17.0
@onready var luzAmbiente: CanvasModulate = $LuzAmbiente
@onready var luzPosto: PointLight2D = $LuzPosto
@onready var luzLoja: PointLight2D = $LuzLoja
@onready var luzJogador: PointLight2D = $LuzJogador
@onready var luzOeste: PointLight2D = $LuzOeste
@onready var luzLeste: PointLight2D = $LuzLeste
@onready var luzSul: PointLight2D = $LuzSul
@onready var rotuloHorario: Label = $Relogio/LabelHora
var jogador: Node2D
var tempoAtual: float = 17.0
var diaAtual: int = 1
var periodoAtual: String = ""
func _ready():
    jogador = get_parent().get_node_or_null("Player") as Node2D
    tempoAtual = horaInicial
    atualizarIluminacao()
func _process(delta):
    if not get_tree().paused and duracaoCiclo > 0:
        var novaHora = tempoAtual + delta * 24.0 / duracaoCiclo
        var diasPassados = int(novaHora / 24.0)
        tempoAtual = fposmod(novaHora, 24.0)
        if diasPassados > 0:
            diaAtual += diasPassados
            diaMudou.emit(diaAtual)
    atualizarIluminacao()
func atualizarIluminacao():
    luzAmbiente.color = corDoHorario(tempoAtual)
    var noite = intensidadeNoite(tempoAtual)
    luzPosto.energy = 0.85 * noite
    luzLoja.energy = 0.55 * noite
    luzJogador.energy = 0.38 * noite
    luzOeste.energy = 0.75 * noite
    luzLeste.energy = 0.7 * noite
    luzSul.energy = 0.7 * noite
    luzPosto.enabled = noite > 0.01
    luzLoja.enabled = noite > 0.01
    luzOeste.enabled = noite > 0.01
    luzLeste.enabled = noite > 0.01
    luzSul.enabled = noite > 0.01
    luzJogador.enabled = noite > 0.01 and is_instance_valid(jogador)
    if is_instance_valid(jogador):
        luzJogador.global_position = jogador.global_position
    var novoPeriodo = "NOITE"
    if tempoAtual >= 6.0 and tempoAtual < 9.0:
        novoPeriodo = "AMANHECER"
    elif tempoAtual >= 9.0 and tempoAtual < 17.0:
        novoPeriodo = "DIA"
    elif tempoAtual >= 17.0 and tempoAtual < 20.0:
        novoPeriodo = "ENTARDECER"
    if novoPeriodo != periodoAtual:
        periodoAtual = novoPeriodo
        periodoMudou.emit(periodoAtual)
    rotuloHorario.text = "DIA %02d  |  %s" % [diaAtual, periodoAtual]
func corDoHorario(hora: float) -> Color:
    var horarios = [0.0, 5.0, 7.0, 9.0, 17.0, 19.0, 21.0, 24.0]
    var cores = [Color("#3c4668"), Color("#3c4668"), Color("#998b88"), Color("#ffffff"), Color("#ffffff"), Color("#b58e7b"), Color("#515b7b"), Color("#3c4668")]
    for i in range(horarios.size() - 1):
        if hora >= horarios[i] and hora < horarios[i + 1]:
            var progresso = (hora - horarios[i]) / (horarios[i + 1] - horarios[i])
            return cores[i].lerp(cores[i + 1], smoothstep(0.0, 1.0, progresso))
    return cores[0]
func intensidadeNoite(hora: float) -> float:
    if hora >= 21.0 or hora < 5.0:
        return 1.0
    if hora >= 17.0:
        return smoothstep(17.0, 21.0, hora)
    if hora < 9.0:
        return 1.0 - smoothstep(5.0, 9.0, hora)
    return 0.0
