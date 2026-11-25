extends CharacterBody2D
@export var speed: float = 100.0
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
var lastDirection: String = "down"
func _physics_process(_delta):
	var direction = Input.get_vector(
		"ui_left",
		"ui_right",
		"ui_up",
        "ui_down"
	)
	if direction != Vector2.ZERO:
		velocity = direction.normalized() * speed
		if direction.x > 0 and abs(direction.x) > abs(direction.y):
			lastDirection = "right"
		elif direction.x < 0 and abs(direction.x) > abs(direction.y):
			lastDirection = "left"
		elif direction.y < 0:
			lastDirection = "up"
		elif direction.y > 0:
			lastDirection = "down"
		sprite.play("walk_" + lastDirection)
	else:
		velocity = Vector2.ZERO
		sprite.play("idle_" + lastDirection)
	move_and_slide()
