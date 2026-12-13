extends Node2D
class_name PipeTile
signal rotated(tile: PipeTile)
enum Type {
	STRAIGHT,
	CURVE,
	T,
	PLUS,
	PLATE
}

@export var pipe_type: Type = Type.STRAIGHT:
	set(value):
		pipe_type = value
		_update_connections()
		_update_visual()
		
@onready var button: Button = $Button
@onready var water: ColorRect = $ColorRect
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var grid_pos: Vector2i = Vector2i.ZERO
var connections: Array[bool] = [false, false, false, false]
var has_water: bool = false:
	set(value):
		has_water = value
		_update_water_visual()
		
func _ready() -> void:
	_update_connections()
	_update_visual()
	_update_water_visual()


func _update_connections() -> void:
	match pipe_type:
		Type.STRAIGHT:
			connections = [true, false, true, false]
		Type.CURVE:
			connections = [false, true, true, false]
		Type.T:
			connections = [true, true, true, false]
		Type.PLUS:
			connections = [true, true, true, true]
		Type.PLATE:
			connections = [false, false, false, false]
			
func rotation(steps: int = 1) -> void:
	var count := posmod(steps, 4)
	for _i in range(count):
		var last: bool = connections.pop_back()
		connections.push_front(last)
		rotation_degrees = wrapf(rotation_degrees + 90.0, 0.0, 360.0)
	_update_visual()


func _on_button_pressed() -> void:
	rotation(1)
	rotated.emit(self)
	
func _update_visual() -> void:
	var num: int = 4
	match pipe_type:
		Type.STRAIGHT:
			num = 0
		Type.CURVE:
			num = 1
		Type.T:
			num = 2
		Type.PLUS:
			num = 3
		Type.PLATE:
			num = 4
			
	sprite.set_frame(num)

func _update_water_visual() -> void:
	water.visible = has_water
	
func disable() -> void:
	button.disabled = true
