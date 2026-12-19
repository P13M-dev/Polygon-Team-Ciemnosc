class_name Tile
extends Node3D

var board_position_x:int=-1
var board_position_y:int=-1

var unit:Unit
var entities: Array[TileEntity]

var sprite_offset:Vector3
var shield_sprite_offset:Vector3

var default_ground_texture:Texture2D
var ground_material:BaseMaterial3D


@onready var field_collider:FieldCollider = $FieldCollider
@onready var ground_mesh:MeshInstance3D = $Node3D/MeshInstance3D
@onready var sprite:Sprite3D = $Sprite
@onready var shield_sprite:Sprite3D = $ShieldSprite


func _ready() -> void:
	default_ground_texture = ground_mesh.material_override.albedo_texture
	ground_material = ground_mesh.material_override.duplicate()
	ground_mesh.material_override = ground_material
	
	sprite_offset = sprite.position
	shield_sprite_offset = shield_sprite.position
	
	name = "Tile%dx%d" % [board_position_x,board_position_y]


func _process(delta: float) -> void:
	update_squere_texture()
	update_unit_texture(delta)


func get_coords() -> Vector2i:
	return Vector2i(board_position_x, board_position_y)

func update_squere_texture() -> void:
	ground_material.albedo_texture = get_ground_texture()
	ground_material.albedo_color = get_ground_colorize()


func get_ground_texture()->Texture:
	for e in entities:
		if e.tile and e.resource is TileEffectResource \
				and e.resource.squere_texture:
			return e.resource.squere_texture
	return default_ground_texture


func get_ground_colorize()->Color:
	if field_collider.is_hover:
		return Color.RED
	return Color.WHITE

func update_unit_texture(delta:float) -> void:
	if unit == null:
		sprite.visible = false
		shield_sprite.visible = false
		return
	#print("uu")
	sprite.visible=true
	unit.update(delta)
	sprite.texture = unit.get_texture()
	sprite.modulate = unit.get_modulate()
	sprite.position = unit.get_sprite_position(sprite_offset)
	sprite.flip_h = unit.dir == -1
	if unit.shield_texture != null:
		if unit.shield_modulate.size()>0:
			shield_sprite.visible = true
			shield_sprite.texture = unit.shield_texture
			shield_sprite.modulate = unit.shield_modulate[unit.shield_stacks]
			shield_sprite.position = unit.get_sprite_position(shield_sprite_offset)
		else:
			shield_sprite.visible = false


func make_unit(template:Unit)->void:
	var d := template.duplicate()
	d.template_path = template.resource_path
	add_unit(d)


func add_unit(u:Unit)->void:
	assert(unit == null, "adding unit to field that already has one")
	self.unit=u


func pop_unit()->Unit:
	print("POP UNIT")
	var u:Unit = unit
	unit = null
	return u


func has_entity(type: TileEntity.Type) -> bool:
	for i: TileEntity in entities:
		if i.resource.type==type:
			return true
	return false


func get_entity(type: TileEntity.Type) -> TileEntity:
	for i: TileEntity in entities:
		if i.resource.type==type:
			return i
	return null


func get_entities(type: TileEntity.Type) -> Array[TileEntity]:
	var result: Array[TileEntity]
	for i: TileEntity in entities:
		if i.resource.type==type:
			result.append(i)
	return result


func add_entity(entity: TileEntity) -> void:
	if entity.tile!=null:
		entity.tile.entities.erase(entity)
	entity.tile = self
	entity.position=Vector3.ZERO
	entities.append(entity)
	self.add_child(entity)
	entity.state.placed_on(entity.tile)


func make_entity(template: TileEntityResource) -> void:
	var entity: TileEntity = TileEntity.new()
	entity.resource = template.duplicate()
	entity.template_path = template.resource_path
	add_entity(entity)


func is_treversible(_ignore_enemy_units:bool)->bool:
	return not has_entity(TileEntity.Type.ROCK)


func save() -> SaveGameFieldResource:
	var result := SaveGameFieldResource.new()
	if unit:
		result.unit = unit.save()
	result.effects = []
	for e in entities:
		result.effects.append(e.save())
	return result


func load(tile_info:SaveGameFieldResource) -> void:
	if tile_info.unit and tile_info.unit.template and\
			not tile_info.unit.template.strip_edges().is_empty():
		make_unit(load(tile_info.unit.template))
	for e in tile_info.effects:
		make_entity(load(e.template))
