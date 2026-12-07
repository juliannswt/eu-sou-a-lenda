extends CharacterBody2D
signal disparou
signal sofreuDano

@export var velocidade: float = 110.0
@export var velocidadeCorrida: float = 180.0
@export var vidaMaxima: int = 100

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var camera: Camera2D = $Camera2D

var ultimaDirecao: String = "down"
var tempoDisparo: float = 0.0
var tempoInvulneravel: float = 0.0
var tempoPiscarDano: float = 0.0
var intensidadeTremor: float = 0.0
var vida: int = 100
var cenaProjetil = preload("res://scenes/bullet.tscn")

func _ready():
	vida = vidaMaxima
	sprite.play("idle_down")
	atualizarInterface()

func _physics_process(delta):
	if vida <= 0:
		return

	if tempoDisparo > 0:
		tempoDisparo -= delta
	if tempoInvulneravel > 0:
		tempoInvulneravel -= delta
	if tempoPiscarDano > 0:
		tempoPiscarDano -= delta
		atualizarVisualDano()
	else:
		sprite.modulate = Color(1, 1, 1, 1)
	if intensidadeTremor > 0:
		intensidadeTremor = max(intensidadeTremor - delta * 20.0, 0.0)
		camera.offset = Vector2(randf_range(-intensidadeTremor, intensidadeTremor), randf_range(-intensidadeTremor, intensidadeTremor))
	else:
		camera.offset = camera.offset.lerp(Vector2.ZERO, min(delta * 16.0, 1.0))

	var direcao = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var correndo = Input.is_key_pressed(KEY_SHIFT) and direcao != Vector2.ZERO
	var velocidadeAtual = velocidadeCorrida if correndo else velocidade
	sprite.speed_scale = 1.45 if correndo else 1.0
	if direcao != Vector2.ZERO:
		velocity = direcao.normalized() * velocidadeAtual
		if abs(direcao.x) > abs(direcao.y):
			ultimaDirecao = "right" if direcao.x > 0 else "left"
		else:
			ultimaDirecao = "down" if direcao.y > 0 else "up"
		if tempoDisparo <= 0 and tempoPiscarDano <= 0:
			sprite.play("walk_" + ultimaDirecao)
	else:
		velocity = Vector2.ZERO
		if tempoDisparo <= 0 and tempoPiscarDano <= 0:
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
	tempoDisparo = 0.18
	disparou.emit()

func receberDano(valor):
	if vida <= 0 or tempoInvulneravel > 0:
		return
	vida = max(vida - valor, 0)
	tempoInvulneravel = 0.55
	tempoPiscarDano = 0.35
	intensidadeTremor = 6.0
	if sprite.sprite_frames.has_animation("hurt"):
		sprite.play("hurt")
	sofreuDano.emit()
	atualizarInterface()
	if vida <= 0:
		morrer()

func atualizarVisualDano():
	var pulso = sin((0.35 - tempoPiscarDano) * 45.0)
	if pulso > 0:
		sprite.modulate = Color(1.0, 0.45, 0.45, 1.0)
	else:
		sprite.modulate = Color(1.0, 1.0, 1.0, 1.0)

func atualizarInterface():
	get_tree().call_group("interface", "atualizarVida", vida)

func morrer():
	velocity = Vector2.ZERO
	set_physics_process(false)
	camera.offset = Vector2.ZERO
	if sprite.sprite_frames.has_animation("death"):
		sprite.play("death")
	get_tree().call_group("interface", "mostrarFim")

func curar(valor):
	if vida <= 0:
		return
	vida = min(vida + valor, vidaMaxima)
	atualizarInterface()
