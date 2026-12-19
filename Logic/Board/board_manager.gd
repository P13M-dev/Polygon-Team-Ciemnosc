extends Node
class_name BoardManager

const BOARD_SIZE: int = 10
const TILE_X_LENGTH := Vector3(41,0,24)
const TILE_Y_LENGTH := Vector3(-41,0,24)

var is_player_life:=true
var is_enemy_life:=true

var tile_scene : PackedScene = preload("res://Logic/Board/Tile/tile.tscn")
var rock_effect : TileEntityResource = preload("res://Content/Effects/rock_entity_resource.tres")
var water_effect : TileEntityResource = preload("res://Content/Effects/water_entity_resource.tres")

var tiles: Array[Array] #powinno być Array[Array[Tile]], ale GDscript nie pozwala :P
var pathfinding := AStarWrapper.new(BOARD_SIZE)

@export var fire : TileEntityResource
@export var unit_die_partile : PackedScene
@export var rock : TileEntityResource

@export var hero : Unit
@export var enemy : Unit

@onready var tiles_parent : Node3D = $Tiles

var _directions : Array[Vector2i] = [
	Vector2i(1,0),Vector2i(-1,0),
	Vector2i(0,-1),Vector2i(0,1),
]

var _enemy_spawn_positions : Array[Vector2i] = [
	Vector2i(3,0),Vector2i(6,0),Vector2i(3,9),Vector2i(6,9),
	Vector2i(0,3),Vector2i(0,6),Vector2i(9,3),Vector2i(9,6),
	Vector2i(2,0),Vector2i(7,0),Vector2i(2,9),Vector2i(7,9),
	Vector2i(0,2),Vector2i(0,7),Vector2i(9,2),Vector2i(9,7),
]

var _water_kill_this_turn := false

func _enter_tree() -> void:
	Game.bm=self


func _ready() -> void:
	init_board()


func init_board() -> void:
	if not tiles.is_empty():
		#spawn_wave(Game.gm.wave)
		return

	# EMPTY TILES
	for x in range(BOARD_SIZE):
		tiles.append([])
		tiles[x].resize(BOARD_SIZE)
		for y in range(BOARD_SIZE):
			spawn_tile(x, y)

	if Game.loading_save:
		return
	
	spawn_default_board()
	spawn_wave(Game.gm.wave)


func spawn_default_board() -> void:
	#for x in range(0,board_width):
		#for y in range(0,board_width):
			#if randi() % 10==0:#to jest głównie do testowania czy, i demonstacji jak działa dodawanie efektów do planszy
				#if x<3 or x>7 or y<3 or y>7:
					#if false:
						#tiles[x][y].make_entity(rock_effect.duplicate())
			#elif randi()%10==0:#tutaj są dawane tylko efekty, ale nie ma zmiany stanu pola na cokolwiek
				#if false:
					#tiles[x][y].make_entity(water_effect.duplicate())
			##elif randi()%10==0:
			##	tiles[x][y].add_unit(preload("res://Resources/Units/flame_unit.tres").duplicate())
			##	tiles[x][y].unit.enemy = true
			#
	# ROCKS
	get_tile(3,6).make_entity(rock_effect)
	get_tile(3,7).make_entity(rock_effect)
	get_tile(7,5).make_entity(rock_effect)
	get_tile(7,4).make_entity(rock_effect)
	get_tile(7,3).make_entity(rock_effect)
	get_tile(3,5).make_entity(rock_effect)
	# PLAYER
	get_tile(5,5).make_unit(hero)


func spawn_tile(x:int, y:int)->Tile:
	var offset :=  -(BOARD_SIZE * TILE_X_LENGTH + BOARD_SIZE * TILE_Y_LENGTH)/2
	var tile:Tile = tile_scene.instantiate()
	tile.board_position_x = x
	tile.board_position_y = y
	tiles[x][y] = tile
	tile.unit = null
	tile.position = offset + x * TILE_X_LENGTH + y * TILE_Y_LENGTH
	tiles_parent.add_child(tile)
	return tile


func get_tile_v(postion:Vector2i)->Tile:
	return get_tile(postion.x, postion.y)


func get_tile(x:int, y:int) ->Tile:
	if x<0 or x>=tiles.size():
		return null
	if y<0 or y>=tiles[x].size():
		return null
	return tiles[x][y]


func show_die(t:Tile,elemental:TileEntity.Type)->void:
	var ud:UnitDie=unit_die_partile.instantiate()
	t.add_child(ud)
	print("UNIT DEATH")
	var c:Color=Color.LIGHT_SEA_GREEN
	if elemental==TileEntity.Type.FIRE:
		c=Color.RED
	ud.set_up(t.unit.texture,c)


func update_board()->void:
	# update entities
	for x in range(BOARD_SIZE):
		for y in range(BOARD_SIZE):
			var pos := Vector2i(x,y)
			var t:Tile = get_tile_v(pos)
			for e in t.entities:
				e.state.on_tick(e)

	_water_kill_this_turn = false
	
	for x in range(BOARD_SIZE):
		for y in range(BOARD_SIZE):
			var t:Tile=get_tile(x,y)
			if t.unit!=null:
				update_unit(t)
	
	if _water_kill_this_turn:
		Music.make_sound(Music.Sounds.DIE_WATER)
	
	spread_fire()
	
	pathfinding.move_enemy_units()
	enemy_attack()
	
	is_enemy_life = false
	is_player_life = false
	for x in range(BOARD_SIZE):
		for y in range(BOARD_SIZE):
			var t := get_tile(x,y)
			if t.unit:
				if t.unit.enemy:
					is_enemy_life = true
				else:
					is_player_life = true

func spread_fire()->void:
	var burned:Array[Vector2i]=[]
	for x in range(BOARD_SIZE):
		for y in range(BOARD_SIZE):
			if not get_tile(x,y).has_entity(TileEntity.Type.FIRE):
				continue
			for d:Vector2i in _directions:
				var forest_p := Vector2i(x,y)+d
				var t2:Tile=get_tile_v(forest_p)
				if t2==null:
					continue
				for e:TileEntity in t2.entities:
					if e.resource.type==TileEntity.Type.FOREST:
						burned.append(forest_p)
						e.die()
	for p in burned:
		get_tile_v(p).make_entity(fire)


func enemy_attack()->void:
	for x in range(BOARD_SIZE):
		for y in range(BOARD_SIZE):
			var t := get_tile(x,y)
			if t.unit==null:
				continue
			if not t.unit.enemy:
				continue
			for d in _directions:
				var ntile:=get_tile_v(t.get_coords() + d)
				if ntile and ntile.unit and not ntile.unit.enemy:
					print("ENEMY ATTACKS!!!!!")
					ntile.unit = null


func update_unit(t:Tile)->void:
	t.unit.update_after_turn()
	
	var unit_type := t.unit.type
	var drown := unit_type==Elemental.Type.FIRE and t.has_entity(TileEntity.Type.PUDDLE)
	var burn := unit_type==Elemental.Type.FOREST and t.has_entity(TileEntity.Type.FIRE)
	var dry := unit_type==Elemental.Type.PUDDLE and t.has_entity(TileEntity.Type.FIRE)
	var can_damage := drown or burn or dry
	if not can_damage:
		return
	if t.unit.shield_stacks > 0:
		t.unit.shield_stacks -= 1
		return
	
	if drown:
		show_die(t,TileEntity.Type.PUDDLE)
		_water_kill_this_turn = true
	elif burn:
		show_die(t,TileEntity.Type.FIRE)
	else:
		show_die(t,TileEntity.Type.FIRE)
	t.unit=null


func spawn_wave(w:WaveResource)->void:
	var spawned_count:=0
	for e in w.enemies:
		spawned_count += 1 # TODO: why skip position 0 ???
		var sp := _enemy_spawn_positions[spawned_count]
		get_tile_v(sp).make_unit(e)
