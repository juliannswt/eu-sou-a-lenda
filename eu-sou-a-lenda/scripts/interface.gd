extends CanvasLayer

@onready var barraVida = $BarraVida
@onready var telaDerrota = $TelaDerrota
@onready var botaoNovamente = $TelaDerrota/Painel/BotaoNovamente

func _ready():
	add_to_group("interface")
	telaDerrota.hide()
	aplicarFonteTitulos()
	botaoNovamente.pressed.connect(reiniciar)

func aplicarFonteTitulos():
	var caminhoFonte = "res://assets/ui/fonts/CheapHorror.ttf"
	if not ResourceLoader.exists(caminhoFonte):
		return
	var fonte = load(caminhoFonte)
	if fonte is Font:
		$TelaDerrota/Painel/Titulo.add_theme_font_override("font", fonte)
		$TelaVitoria/Painel/Titulo.add_theme_font_override("font", fonte)
		$TelaPausa/Painel/Titulo.add_theme_font_override("font", fonte)

func atualizarVida(valor):
	barraVida.value = valor

func mostrarFim():
	telaDerrota.show()
	botaoNovamente.grab_focus()

func reiniciar():
	get_tree().reload_current_scene()
