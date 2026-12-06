
extends CharacterBody2D
@export var velocidade: float = 100.0
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
var ultimaDirecao: String = "down"
var tempoDisparo: float = 0.0
var cenaProjetil = preload("res://scenes/bullet.tscn")
func _physics_process(delta):
	var direcao = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if tempoDisparo > 0:
		tempoDisparo -= delta
	if direcao != Vector2.ZERO:
		velocity = direcao.normalized() * velocidade
		if abs(direcao.x) > abs(direcao.y):
			if direcao.x > 0:
				ultimaDirecao = "right"
			else:
				ultimaDirecao = "left"
		else:
			if direcao.y > 0:
				ultimaDirecao = "down"
			else:
				ultimaDirecao = "up"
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
	projetil.global_position = global_position + direcao * 16
	var nomeAnimacao = "shoot_" + ultimaDirecao
	if sprite.sprite_frames.has_animation(nomeAnimacao):
		sprite.play(nomeAnimacao)
	tempoDisparo = 0.2
