class_name MoveWidget
extends CardWidgetBase

enum MovementState {
	INACTIVE,
	SELECT_PLAYER,
	SELECT_FIELD,
}

var state: MovementState = MovementState.INACTIVE
var player_tile: Tile = null
var player_unit: Unit = null
var move_distance: int = 1

@onready var bg_node := $ColorRect as ColorRect
@onready var label := $ColorRect/Label as Label


func _ready() -> void:
	Game.move_widget=self


func _process(_delta: float) -> void:
	if state == MovementState.INACTIVE:
		bg_node.visible=false
		return
	
	bg_node.visible=true
	match state:
		MovementState.SELECT_PLAYER: label.text = "Select player"
		MovementState.SELECT_FIELD: label.text = "Select goal field"
	
	if not Input.is_action_just_pressed("mouse_click"):
		return
	
	var clicked_field: FieldCollider = Game.mouse3d.current_field
	if clicked_field == null:
		widget_input.emit(null)
		return
	
	on_click(clicked_field.get_tile())


func on_click(clicked_tile:Tile) -> void:
	if state == MovementState.SELECT_PLAYER:
		on_click_player_select(clicked_tile)
	elif state == MovementState.SELECT_FIELD:
		on_click_field_select(clicked_tile)


func on_click_player_select(clicked_tile:Tile) -> void:
	var ok := clicked_tile.unit != null\
			and not clicked_tile.unit.enemy
	if not ok:
		print("PICK PLAYER failed - no player on field")
		state = MovementState.INACTIVE
		on_bad_input()
		return

	player_tile = clicked_tile
	player_unit = player_tile.unit
	
	print("MOVE WIDGET PICK PLAYER DEBUG")
	print("Game.move_widget: ", Game.move_widget.get_path())
	print("self              ", self.get_path())
	print("Game.move_widget.player_unit: ", Game.move_widget.player_unit)
	print("self            .player_unit: ",player_unit)
	print("Is same: ",player_unit == Game.move_widget.player_unit)
	state = MovementState.SELECT_FIELD
	print("[PLAYER PICKED]")

func on_click_field_select(clicked_tile:Tile) -> void:
	var from_tile:Tile = player_tile
	var to_tile:Tile = clicked_tile
	var walkable := is_walkable(to_tile)
	var reachable := _is_reachable(from_tile,to_tile,move_distance)
	if not walkable or not reachable:
		print("[PICK FIELD FAILED]")
		print("walkable ", walkable)
		print("reachable ", reachable, " [distance ", move_distance, "]")
		state = MovementState.INACTIVE
		on_bad_input()
		Game.toast.display_toast("Field not reachable")
		return
		
	print("[PICK FIELD SUCCESS]")
	widget_input.emit(MovementWidgetResult.new(from_tile,to_tile))
	player_tile = null
	player_unit = null
	state = MovementState.INACTIVE


func widget_ready(card:CardBase)->void:
	state = MovementState.SELECT_PLAYER
	player_tile = null
	player_unit = null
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
			var next_tile:Tile = Game.get_board().get_tile_v(next)
			if not is_walkable(next_tile):
				continue
			if next == target:
				print ("DISTANCE ", distance+1, " MAX STEPS ", max_steps)
				return distance + 1 <= max_steps
			distances[next] = distance + 1
			queue.append(next)

	return false


func on_play(_card:CardBase, result:WidgetResult) -> void:
	# when player selects taget eg "move" but before move and mana payment
	# result == null if cancelled:
	var m:MovementWidgetResult = result
	var player_unit2:Unit = m.from.unit
	m.to.unit = player_unit2
	m.from.unit = null


func on_fail()->void:
	print("move widget - on fail")
	player_tile = null
	player_unit = null
	state = MovementState.INACTIVE


func on_bad_input()->void:
	player_tile = null
	player_unit = null
	state = MovementState.INACTIVE
	widget_input.emit(null)


class MovementWidgetResult extends CardWidgetBase.WidgetResult:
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
