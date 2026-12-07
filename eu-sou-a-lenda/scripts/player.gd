extends CharacterBody2D
signal disparou
signal sofreuDano
@export var velocidade: float = 100.0
@export var vidaMaxima: int = 100
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
var ultimaDirecao: String = "down"
var tempoDisparo: float = 0.0
var vida: int = 100
var cenaProjetil = preload("res://scenes/bullet.tscn")
func _ready():
	vida = vidaMaxima
	sprite.play("idle_down")
	atualizarInterface()
func _physics_process(delta):
	if vida <= 0:
		return
	var direcao = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if tempoDisparo > 0:
		tempoDisparo -= delta
	if direcao != Vector2.ZERO:
		velocity = direcao.normalized() * velocidade
		if abs(direcao.x) > abs(direcao.y):
			ultimaDirecao = "right" if direcao.x > 0 else "left"
		else:
			ultimaDirecao = "down" if direcao.y > 0 else "up"
		if tempoDisparo <= 0:
			sprite.play("walk_" + ultimaDirecao)
	else:
		velocity = Vector2.ZERO
		if tempoDisparo <= 0:
			sprite.play("idle_" + ultimaDirecao)
	move_and_slide()
	if Input.is_action_just_pressed("ui_accept") and tempoDisparo <= 0:
		atirar()
func atirar():
	var direcao = Vector2.ZERO
	match ultimaDirecao:
		"right":
			direcao = Vector2.RIGHT
		"left":
			direcao = Vector2.LEFT
		"up":
			direcao = Vector2.UP
		"down":
			direcao = Vector2.DOWN
	var projetil = cenaProjetil.instantiate()
	projetil.direcao = direcao
	get_parent().add_child(projetil)
	projetil.global_position = global_position + direcao * 32
	var nomeAnimacao = "shoot_" + ultimaDirecao
	if sprite.sprite_frames.has_animation(nomeAnimacao):
		sprite.play(nomeAnimacao)
	tempoDisparo = 0.2
	disparou.emit()
func receberDano(valor):
	if vida <= 0:
		return
	vida = max(vida - valor, 0)
	sofreuDano.emit()
	atualizarInterface()
	if vida <= 0:
		morrer()
func atualizarInterface():
	get_tree().call_group("interface", "atualizarVida", vida)
func morrer():
	velocity = Vector2.ZERO
	set_physics_process(false)
	if sprite.sprite_frames.has_animation("death"):
		sprite.play("death")
	get_tree().call_group("interface", "mostrarFim")
