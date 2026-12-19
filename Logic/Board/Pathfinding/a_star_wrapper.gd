class_name AStarWrapper
extends Object


const MAX_TARGETS_TO_TRY: int = 3

var path_find_grid:AStarGrid2D # pathowanie a* 

func _init(size:int) -> void:
	path_find_grid = AStarGrid2D.new()
	path_find_grid.region = Rect2i(0, 0, size, size)
	path_find_grid.cell_size = Vector2(1, 1)
	path_find_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	path_find_grid.update()


func update_solids() -> void:
	var b := Game.get_board()
	for x in path_find_grid.region.size.x:
		for y in path_find_grid.region.size.y:
			var coord := Vector2i(x, y)
			var treversible := b.get_tile_v(coord).is_treversible(true)
			if treversible:
				path_find_grid.set_point_solid(coord, false)
				path_find_grid.set_point_weight_scale(coord, 2.0)
				# dodaj funkcje aby znajdować pola trudniejsze do przejścia
			else:
				path_find_grid.set_point_solid(coord, true)


func get_point_path(from:Vector2i, to: Vector2i) -> PackedVector2Array:
	return path_find_grid.get_point_path(from, to)

## metropolitan metric distance
static func distance(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)


func move_enemy_units() -> void:
	update_solids()
	var board := Game.bm
	var enemies: Array[Vector2i] = []
	var occupied: Dictionary = {}
	for x: int in board.tiles.size():
		for y: int in board.tiles[x].size():
			var unit := board.get_tile(x,y).unit
			if unit == null:
				continue
			occupied[Vector2i(x, y)] = true
			if unit.enemy:
				enemies.append(Vector2i(x, y))
	var priority: Dictionary = {}
	for pos: Vector2i in enemies:
		var targets: Array[Vector2i] = find_nearest_units(pos.x, pos.y, false)
		if targets.is_empty():
			priority[pos] = 9999
		else: 
			priority[pos] = distance(pos, targets[0]) 
	var prio_sort := func(a: Vector2i, b: Vector2i) -> bool:
		return priority[a] < priority[b]
	enemies.sort_custom(prio_sort)

	for pos: Vector2i in enemies:
		var unit: Unit = board.get_tile_v(pos).unit
		
		var destination: Vector2i = find_destination(pos, unit, occupied)
		if destination == pos: continue
		occupied.erase(pos)
		occupied[destination] = true
		var moved: Unit = board.get_tile_v(pos).pop_unit()
		var from := board.get_tile_v(pos)
		var to := board.get_tile_v(destination)
		to.add_unit(moved)
		moved.unit_moved(from, to)


func find_destination(from: Vector2i, unit: Unit, occupied: Dictionary) -> Vector2i:
	var targets: Array[Vector2i] = find_nearest_units(from.x, from.y, false)
	print("found",targets)
	for i: int in mini(targets.size(), MAX_TARGETS_TO_TRY):
		var path := get_point_path(from, targets[i])
		#var furthest: int = mini(unit.movesPerTurn, path.size() - 2)
		var furthest:= mini(unit.movesPerTurn, path.size() - 2)#
		for step in range(furthest, 0, -1):
			var candidate := Vector2i(path[step])
			if not occupied.has(candidate):
				return candidate
		#if path.size()>0:
		#	return path[1]
	return from


func find_nearest_units(origin_x: int, origin_y: int, unit_team: bool) -> Array[Vector2i]:
	var board := Game.bm

	var origin := Vector2i(origin_x, origin_y)
	var result: Array[Vector2i] = []
	for x in board.tiles.size():
		for y in board.tiles[x].size():
			var unit := board.get_tile(x,y).unit
			if unit != null and unit.enemy == unit_team:
				result.append(Vector2i(x, y))
	var closer_to_origin := func (a: Vector2i, b: Vector2i) -> bool:
		return distance(origin, a) < distance(origin, b)
	result.sort_custom(closer_to_origin)
	return result
