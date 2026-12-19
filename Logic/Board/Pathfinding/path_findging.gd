@abstract class_name PathFinding
extends Object
# abstract used, but its a static class really


static func is_walkable(tile:Tile)->bool:
	return tile != null and tile.unit == null


static func path_exists(from_tile:Tile, to_tile:Tile, max_steps:int)->bool:
	if max_steps < 1:
		return false
	if from_tile == to_tile:
		return false

	var start := Vector2i(from_tile.board_position_x, from_tile.board_position_y)
	var target := Vector2i(to_tile.board_position_x, to_tile.board_position_y)
	var queue:Array[Vector2i] = [start]
	var distances:Dictionary = {start: 0}
	var directions:Array[Vector2i] = [
		Vector2i.RIGHT,
		Vector2i.LEFT,
		Vector2i.UP,
		Vector2i.DOWN,
	]

	while not queue.is_empty():
		var current:Vector2i = queue.pop_front()
		var distance:int = distances[current]
		if distance >= max_steps:
			continue

		for direction in directions:
			var next : = current + direction
			if distances.has(next):
				continue
			var next_tile:Tile = Game.get_board().get_tile_v(next)
			if not is_walkable(next_tile):
				continue
			if next == target:
				print ("DISTANCE ", distance+1, " MAX STEPS ", max_steps)
				return distance + 1 <= max_steps
			distances[next] = distance + 1
			queue.append(next)
			# TODO: queue sort by (x => distances[x]) missing

	return false
