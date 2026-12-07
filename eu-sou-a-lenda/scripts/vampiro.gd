extends CharacterBody2D
@export var velocidade: float = 45.0
@export var distanciaAtaque: float = 48.0
@export var dano: int = 10
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
var jogador: CharacterBody2D
var ultimaDirecao: String = "down"
var tempoAtaque: float = 0.0
var velocidadeBase: float
var danoBase: int
func _ready():
	jogador = get_tree().get_first_node_in_group("jogador")
	velocidadeBase = velocidade
	danoBase = dano
	var iluminacao = get_parent().get_node_or_null("Iluminacao")
	if iluminacao != null:
		iluminacao.periodoMudou.connect(atualizarPeriodo)
		atualizarPeriodo(iluminacao.periodoAtual)
func atualizarPeriodo(periodo):
	match periodo:
		"NOITE":
			velocidade = velocidadeBase * 1.45
			dano = int(ceil(danoBase * 1.5))
		"ENTARDECER":
			velocidade = velocidadeBase * 1.15
			dano = danoBase
		_:
			velocidade = velocidadeBase * 0.85
			dano = danoBase
func _physics_process(delta):
	if jogador == null:
		jogador = get_tree().get_first_node_in_group("jogador")
		return
	if jogador.vida <= 0:
		velocity = Vector2.ZERO
		return
	if tempoAtaque > 0:
		tempoAtaque -= delta
	var diferenca = jogador.global_position - global_position
	var distancia = diferenca.length()
	var direcao = diferenca.normalized()
	if abs(direcao.x) > abs(direcao.y):
		ultimaDirecao = "right" if direcao.x > 0 else "left"
	else:
		ultimaDirecao = "down" if direcao.y > 0 else "up"
	if distancia <= distanciaAtaque and podeAtacar():
		velocity = Vector2.ZERO
		if tempoAtaque <= 0:
			var nomeAnimacao = "attack_" + ultimaDirecao
			if sprite.sprite_frames.has_animation(nomeAnimacao):
				sprite.play(nomeAnimacao)
			jogador.receberDano(dano)
			tempoAtaque = 1.0
		move_and_slide()
		return
	velocity = direcao * velocidade
	var nomeAnimacao = "walk_" + ultimaDirecao
	if sprite.sprite_frames.has_animation(nomeAnimacao):
		sprite.play(nomeAnimacao)
	move_and_slide()
func podeAtacar():
	var consulta = PhysicsRayQueryParameters2D.create(global_position, jogador.global_position)
	consulta.exclude = [get_rid(), jogador.get_rid()]
	var resultado = get_world_2d().direct_space_state.intersect_ray(consulta)
	return resultado.is_empty() or not (resultado.collider is StaticBody2D)
