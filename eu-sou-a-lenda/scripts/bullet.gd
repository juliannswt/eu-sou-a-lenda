extends Area2D
@export var velocidade: float = 450.0
var direcao: Vector2 = Vector2.ZERO
var tempoVida: float = 2.0
func _ready():
	body_entered.connect(aoAtingir)
func _physics_process(delta):
	global_position += direcao * velocidade * delta
	tempoVida -= delta
	if tempoVida <= 0:
		queue_free()
func _draw():
	draw_circle(Vector2.ZERO, 4.0, Color.YELLOW)
func aoAtingir(corpo):
	if corpo.is_in_group("inimigos"):
		corpo.queue_free()
		queue_free()
	elif corpo is StaticBody2D:
		queue_free()
