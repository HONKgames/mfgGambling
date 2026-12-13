extends Node2D

signal solved

const SIZE: int = 5
const CELL: int = 24

@onready var container: GridContainer = $GridContainer

var grid: Array[bool] = []
var buttons: Array[Button] = []

func idx(x: int, y: int) -> int:
	return y * SIZE + x

func _ready() -> void:
	container.columns = SIZE
	grid.resize(SIZE * SIZE)
	grid.fill(true)
	for x in SIZE * SIZE:
		var b: Button = Button.new()
		b.custom_minimum_size = Vector2(CELL, CELL)
		b.pressed.connect(_on_cell_pressed.bind(x % SIZE, x / SIZE))
		container.add_child(b)
		buttons.append(b)
	scramble(10)
	update_visuals()

func flip(x: int, y: int) -> void:
	if x < 0 or x >= SIZE or y < 0 or y >= SIZE:
		return
	grid[idx(x, y)] = not grid[idx(x, y)]

func toggle(x: int, y: int) -> void:
	flip(x, y)
	flip(x + 1, y)
	flip(x - 1, y)
	flip(x, y + 1)
	flip(x, y - 1)

func is_solved() -> bool:
	return not grid.has(false)

func scramble(moves: int) -> void:
	for x in moves:
		toggle(randi() % SIZE, randi() % SIZE)
	if is_solved():
		scramble(moves)

func update_visuals() -> void:
	for x in buttons.size():
		var s: StyleBoxFlat = StyleBoxFlat.new()
		s.bg_color = Color(1.0, 0.9, 0.3) if grid[x] else Color(0.15, 0.15, 0.15)
		for st in ["normal", "hover", "pressed", "focus", "disabled"]:
			buttons[x].add_theme_stylebox_override(st, s)

func _on_cell_pressed(x: int, y: int) -> void:
	toggle(x, y)
	update_visuals()
	if is_solved():
		for b in buttons:
			b.disabled = true
		solved.emit()
