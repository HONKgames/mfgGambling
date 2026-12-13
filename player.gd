extends CharacterBody2D

@export var SPEED = 400 # How fast the player will move (pixels/sec).
var SCREEN_SIZE # Size of the game window.


func _ready():
	SCREEN_SIZE = get_viewport_rect().size
	
func _physics_process(delta: float) -> void:
	var velocity = Vector2.ZERO # The player's movement vector.
	if Input.is_action_pressed("move_right"):
		velocity.x += 1
		$AnimatedSprite2D.play("move_right")
	if Input.is_action_pressed("move_left"):
		velocity.x -= 1
		$AnimatedSprite2D.play("move_left")
	if velocity.length() > 0:
		velocity = velocity.normalized() * SPEED
	else:
		$AnimatedSprite2D.stop()
	position += velocity * delta
	position = position.clamp(Vector2.ZERO, SCREEN_SIZE)
