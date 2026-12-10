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
	print("Wybieranie gracza")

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

#when player select taget eg "move" but before move and mana payment
#result == null if cancelled:

func on_play(_card:CardBase,result:WidgetResult)->void:
	var m:RuchData=result
	var player_unit2:Unit=m.from.unit
	m.to.unit=player_unit2
	m.from.unit=null

func on_fail()->void:
	print("ruch on fail")
	player = null
	player_unit = null
	state = MovementState.nieaktywny




var state: MovementState = MovementState.nieaktywny
var player: FieldCollider = null
var player_unit: Unit = null
var move_distance: int = 1
signal wykonano_ruch(success: bool	)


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
		emit_signal("wykonano_ruch",  false)
		return

	if state == MovementState.select_player:
		
		var ok:bool=true
		if clicked_field.get_tile().unit==null:
			ok=false
		if ok:
			if clicked_field.get_tile().unit.enemy:
				ok=false
		if not ok:
			print("pole bez gracza")
			state = MovementState.nieaktywny
			on_bad_input()
			emit_signal("wykonano_ruch",  false)
			return

		player = clicked_field
		player_unit = player.get_tile().unit
		print("ddd")
		print(Game.ruch.name,self.name)
		print(Game.ruch.player_unit)
		print(player_unit)
		print(player_unit==Game.ruch.player_unit)
		state = MovementState.select_field
		print("gracz wybrany")
		return

	if state == MovementState.select_field:
		var from_tile:Tile = player.get_tile()
		var to_tile:Tile = clicked_field.get_tile()
		if not is_walkable(to_tile) or not _is_reachable(from_tile,to_tile,move_distance):
			print("nie można przejść na wybrane pole")
			state = MovementState.nieaktywny
			on_bad_input()
			emit_signal("wykonano_ruch",  false)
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
