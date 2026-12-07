
extends CanvasLayer
@onready var barraVida = $BarraVida
@onready var telaDerrota = $TelaDerrota
@onready var botaoNovamente = $TelaDerrota/Painel/BotaoNovamente
func _ready():
	add_to_group("interface")
	telaDerrota.hide()
	botaoNovamente.pressed.connect(reiniciar)
func atualizarVida(valor):
	barraVida.value = valor
func mostrarFim():
	telaDerrota.show()
	botaoNovamente.grab_focus()
func reiniciar():
	get_tree().reload_current_scene()
