extends Area2D

@export_enum("suprimento", "kitMedico") var tipo: String = "suprimento"
@onready var brilho: Sprite2D = $Brilho
@onready var imagem: Sprite2D = $Imagem
var tempoAnimacao: float = 0.0

func _ready():
	imagem.texture = load("res://assets/environment/icons/single/medkit.png" if tipo == "kitMedico" else "res://assets/environment/icons/single/radio.png")
	brilho.modulate = Color(0.50, 1.0, 0.68, 0.65) if tipo == "kitMedico" else Color(1.0, 0.89, 0.44, 0.72)
	body_entered.connect(aoColetar)

func _process(delta):
	tempoAnimacao += delta
	imagem.position = Vector2(0, sin(tempoAnimacao * 2.6) * 4.0)
	brilho.scale = Vector2.ONE * (1.20 + 0.10 * sin(tempoAnimacao * 3.4))
	brilho.modulate.a = 0.50 + 0.18 * (0.5 + 0.5 * sin(tempoAnimacao * 4.2))

func aoColetar(corpo):
	if not corpo.is_in_group("jogador"):
		return
	if tipo == "kitMedico":
		if corpo.vida >= corpo.vidaMaxima:
			return
		corpo.curar(35)
	else:
		get_tree().call_group("gerenciador", "coletarSuprimento")
	queue_free()
