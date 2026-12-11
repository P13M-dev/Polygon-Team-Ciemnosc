class_name MoveWidget
extends CardWidgetBase

enum MovementState {
	nieaktywny,
	select_player,
	select_field,
}

func _ready() -> void:
	Game.ruch=self
	
func widget_ready(card:CardBase)->void:
	state = MovementState.select_player
	player = null
	player_unit =null
	move_distance = _get_move_distance(card)
	print("Picking player")

func _get_move_distance(card:CardBase)->int:
	for property:Dictionary in card.get_property_list():
		if property.name == &"move":
			return maxi(1, int(card.get("move")))
	return 1

func is_walkable(tile:Tile)->bool:
	return tile != null and tile.unit == null

func _is_reachable(from_tile:Tile, to_tile:Tile, max_steps:int)->bool:
	if from_tile == to_tile or max_steps < 1:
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

		for direction:Vector2i in directions:
			var next:Vector2i = current + direction
			if distances.has(next):
				continue
			var next_tile:Tile = Game.get_board().get_tile(next)
			if not is_walkable(next_tile):
				continue
			if next == target:
				print ("DISTANCE ", distance+1, " MAX STEPS ", max_steps)
				return distance + 1 == max_steps
			distances[next] = distance + 1
			queue.append(next)

	return false
	

class RuchData extends CardWidgetBase.WidgetResult:
	var from:Tile
	var to:Tile
	func _init(form_:Tile,to_:Tile) -> void:
		to=to_
		from=form_
	func print_widget_debug_value() -> void:
		var x1 := from.board_position_x
		var y1 := from.board_position_y
		var x2 := to.board_position_x
		var y2 := to.board_position_y
		print("Move [X ", x1, ", Y ", y1, "] -> [", x2,", ",y2,"]")

#when player select taget eg "move" but before move and mana payment
#result == null if cancelled:

func on_play(_card:CardBase,result:WidgetResult)->void:
	var m:RuchData=result
	var player_unit2:Unit=m.from.unit
	m.to.unit=player_unit2
	m.from.unit=null

func on_fail()->void:
	print("move widget - on fail")
	player = null
	player_unit = null
	state = MovementState.nieaktywny




var state: MovementState = MovementState.nieaktywny
var player: FieldCollider = null
var player_unit: Unit = null
var move_distance: int = 1


func _process(_delta: float) -> void:
	$ColorRect.visible=false
	if state == MovementState.nieaktywny:
		return
	$ColorRect.visible=true
	if not Input.is_action_just_pressed("mouse_click"):
		return

	var clicked_field: FieldCollider = Game.mouse3d.current_field

	if clicked_field == null:
		emit_signal("widget_input",null)
		return

	if state == MovementState.select_player:
		
		var ok:bool=true
		if clicked_field.get_tile().unit==null:
			ok=false
		if ok:
			if clicked_field.get_tile().unit.enemy:
				ok=false
		if not ok:
			print("no player on field")
			state = MovementState.nieaktywny
			on_bad_input()
			return

		player = clicked_field
		player_unit = player.get_tile().unit
		print("MOVE WIDGET DEBUG")
		print("Game: ", Game.ruch.name, " me: ", self.name)
		print("Widget.Player: ", Game.ruch.player_unit)
		print("Unit on field: ",player_unit)
		print("Is same: ",player_unit == Game.ruch.player_unit)
		state = MovementState.select_field
		print("Player picked")
		return

	if state == MovementState.select_field:
		var from_tile:Tile = player.get_tile()
		var to_tile:Tile = clicked_field.get_tile()
		var walkable := is_walkable(to_tile)
		var reachable := _is_reachable(from_tile,to_tile,move_distance)
		if not walkable or not reachable:
			print("nie można przejść na wybrane pole")
			print("walkable ", walkable)
			print("reachable ", reachable, " [distance ", move_distance, " ]")
			state = MovementState.nieaktywny
			on_bad_input()
			return

		emit_signal("widget_input",RuchData.new(from_tile,to_tile))
		player = null
		player_unit = null
		state = MovementState.nieaktywny

func on_bad_input()->void:
	player = null
	player_unit = null
	state = MovementState.nieaktywny
	emit_signal("widget_input",null)
