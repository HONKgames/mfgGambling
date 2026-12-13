extends Node2D
class_name PipeGame
signal puzzle_solved

const GRID_SIZE := 5
const TILE_SIZE := 16

@export var tile_scene: PackedScene = preload("res://games/pipes/pipetile.tscn")

const DIRS: Array [Vector2i] = [
	Vector2i(0,-1),
	Vector2i(1,0),
	Vector2i(0,1),
	Vector2i(-1,0)
]
const OPPOSITE_DIR: Array[int] = [2,3,0,1]

var tiles: Array[Array] = []
var is_solved: bool = false

func _ready() -> void:
	_build_grid()
	generate_puzzle()
	
func _build_grid() -> void:
	tiles.clear()
	for x in range(GRID_SIZE):
		var col: Array[PipeTile] = []
		for y in range(GRID_SIZE):
			var tile: PipeTile = tile_scene.instantiate()
			tile.position = Vector2(x * TILE_SIZE, y * TILE_SIZE)
			tile.grid_pos = Vector2i(x, y)
			tile.rotated.connect(_on_tile_rotated)
			add_child(tile)
			col.append(tile)
		tiles.append(col)
	
	tiles[0][0].disable()
	tiles[GRID_SIZE - 1][GRID_SIZE - 1].disable()
		
func generate_puzzle() -> void:
	is_solved = false
	
	var path: Array[Vector2i] = _find_random_path(Vector2i(0,0), Vector2i(GRID_SIZE - 1, GRID_SIZE - 1))
	for x in range(GRID_SIZE):
		for y in range(GRID_SIZE):
			tiles[x][y].pipe_type = PipeTile.Type.values().pick_random()
			tiles[x][y].rotation_degrees = 0.0
			tiles[x][y]._update_connections()
	
	for i in range(path.size()):
		var curr: Vector2i = path[i]
		var needed_dirs: Array[bool] = [false, false, false, false]
		
		if i > 0:
			var prev_dir := _get_dir(curr, path[i - 1])
			needed_dirs[prev_dir] = true
		if i < path.size() - 1:
			var next_dir := _get_dir(curr, path[i + 1])
			needed_dirs[next_dir] = true
		
		if curr == Vector2i(0,0) or curr == Vector2i(GRID_SIZE - 1, GRID_SIZE - 1):
			var end_tile: PipeTile = tiles[curr.x][curr.y]
			end_tile.pipe_type = PipeTile.Type.STRAIGHT
			end_tile.rotation_degrees = 0.0
			end_tile._update_connections()
			for _r in range(4):
				var matches:= true
				for d in range(4):
					if needed_dirs[d] and not end_tile.connections[d]:
						matches = false
					if matches:
						break
					end_tile.rotation(1)
		else:
			_apply_matching_type(tiles[curr.x][curr.y], needed_dirs)
	
	for x in range(GRID_SIZE):
		for y in range(GRID_SIZE):
			var pos := Vector2i(x,y)
			if pos == Vector2i(0,0) or pos == Vector2i(GRID_SIZE - 1, GRID_SIZE -1):
				continue
			#tiles[x][y].rotation(randi_range(1, 3))
			#tiles[x][y]._update_connections()
	
	_update_water_flow()
	
func _find_random_path(start: Vector2i, end: Vector2i) -> Array[Vector2i]:
	var visited := {}
	var path: Array[Vector2i] = []
	_dfs_path(start, end, visited, path)
	return path
	
func _dfs_path(curr: Vector2i, end: Vector2i, visited: Dictionary, path: Array[Vector2i]) -> bool:
	visited[curr] = true
	path.append(curr)
	if curr == end:
		return true
	
	var order := [0, 1, 2, 3]
	order.shuffle()
	for d in order:
		var next: Vector2i = curr + DIRS[d]
		if _in_bounds(next) and not visited.has(next):
			if _dfs_path(next, end, visited, path):
				return true
	path.pop_back()
	return false

func _apply_matching_type(tile: PipeTile, needed: Array[bool]) -> void:
	var count := 0
	for b in needed:
		if b:
			count += 1
	match count:
		0:
			tile.pipe_type = PipeTile.Type.PLATE
		1:
			tile.pipe_type = PipeTile.Type.STRAIGHT
		2:
			if (needed[0] and needed[2]) or (needed[1] and needed[3]):
				tile.pipe_type = PipeTile.Type.STRAIGHT
			else:
				tile.pipe_type = PipeTile.Type.CURVE
		3:
			tile.pipe_type = PipeTile.Type.T
		4:
			tile.pipe_type = PipeTile.Type.PLUS
	tile.rotation_degrees = 0.0
	tile._update_connections()
	for _i in range(4):
		if tile.connections == needed:
			break
		tile.rotation(1)

func _get_dir(from_pos: Vector2i, to_pos: Vector2i) -> int:
	var diff := to_pos - from_pos
	for i in range(DIRS.size()):
		if DIRS[i] == diff:
			return i
	return 0

func _in_bounds(pos: Vector2i) -> bool:
	return pos.x >= 0 and pos.x < GRID_SIZE and pos.y >= 0 and pos.y < GRID_SIZE
	
func _on_tile_rotated(_tile: PipeTile) -> void:
	if is_solved: return
	_update_water_flow()

func _update_water_flow() -> void:
	for x in range(GRID_SIZE):
		for y in range(GRID_SIZE):
			tiles[x][y].has_water = false
	var start_pos := Vector2i(0,0)
	var queue: Array[Vector2i] = [start_pos]
	var seen := {start_pos: true}
	tiles[start_pos.x][start_pos.y].has_water = true
	
	while not queue.is_empty():
		var curr: Vector2i = queue.pop_front()
		var curr_tile: PipeTile = tiles[curr.x][curr.y]
		for d in range(4):
			if not curr_tile.connections[d]:
				continue
			var next: Vector2i = curr + DIRS[d]
			if not _in_bounds(next) or seen.has(next):
				continue
			var next_tile: PipeTile = tiles[next.x][next.y]
			if next_tile.connections[OPPOSITE_DIR[d]]:
				seen[next] = true
				next_tile.has_water = true
				queue.append(next)
	var end_tile: PipeTile = tiles[GRID_SIZE - 1][GRID_SIZE - 1]
	if end_tile.has_water and not is_solved:
		is_solved = true
		puzzle_solved.emit()
