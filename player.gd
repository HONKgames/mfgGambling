extends CharacterBody2D

@export var SPEED = 400 # How fast the player will move (pixels/sec).
var SCREEN_SIZE # Size of the game window.


func _ready():
	SCREEN_SIZE = get_viewport_rect().size
	
func _physics_process(delta: float) -> void:
	var dir := Input.get_axis("move_left", "move_right")
	velocity = Vector2(dir * SPEED, 0)

	if dir > 0:
		$AnimatedSprite2D.play("moving_right")
	elif dir < 0:
		$AnimatedSprite2D.play("moving_left")
	else:
		$AnimatedSprite2D.stop()
	move_and_slide()
	
	#for i in get_slide_collision_count():
	#	var c := get_slide_collision(i)
	#	print("Hit: ", c.get_collider().name, " at ", c.get_position())
