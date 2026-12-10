class_name Tile
extends Node3D

var entities: Array[TileEntity]
var board_position_x:int=-1
var board_position_y:int=-1
#var unit:UnitEntityResource.UnitState
var unit:Unit

#func add_unit(u:UnitEntityResource)->void:
#	self.unit=u.UnitState.new()
func add_unit(u:Unit)->void:
	self.unit=u
func pop_unit()->Unit:
	print("POP!!!!!!!!!!!!!!!111")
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
	

func make_entity(resource: TileEntityResource) -> void:
	var entity: TileEntity = TileEntity.new()
	entity.resource = resource
	add_entity(entity)

func is_treversible(ignore_enemy_units:bool)->bool:
	
	return not has_entity(TileEntity.Type.ROCK)
var at:=1.0
var defalut_sqeure:Texture2D
var defalut_sqeure_ma:BaseMaterial3D
var sprite_offset:Vector3
func _ready() -> void:
	var ma:BaseMaterial3D=$Node3D/MeshInstance3D.material_override
	defalut_sqeure=ma.albedo_texture
	defalut_sqeure_ma=ma
	sprite_offset=$Sprite3D2.position

func update_squere_texture():
	$Node3D/MeshInstance3D.material_override=defalut_sqeure_ma
	for e in entities:
		if e.tile!=null:
			if e.resource is TileEffectResource:
				if e.resource.squere_texture!=null:
					if $Node3D/MeshInstance3D.material_override!=null:
						var ma2:BaseMaterial3D=$Node3D/MeshInstance3D.material_override.duplicate()
						ma2.albedo_texture=e.resource.squere_texture
						$Node3D/MeshInstance3D.material_override=ma2


func _process(delta: float) -> void:
	
	update_squere_texture()

	
	
	if unit==null:
		$Sprite3D2.visible=false
		$Sprite3D3.visible=false
	else:
		#print("uu")
		at+=delta
		$Sprite3D2.visible=true
		if unit.attack_texture!=null and at<2.0:
			$Sprite3D2.texture=unit.walk_texture if Game.bm.is_player_life else unit.attack_texture
		else:
			$Sprite3D2.texture=unit.texture
		#$Sprite3D2.texture=unit.texture if (at>1.0 or unit.attack_texture==null) else unit.attack_texture
		$Sprite3D2.modulate=unit.modulate2 if unit==Game.ruch.player_unit else unit.modulate
		if unit.path.size()>1:
			unit.path_time=min(1.0,unit.path_time+delta)
			$Sprite3D2.global_position=sprite_offset+unit.path[0]+unit.path_time*(unit.path[1]-unit.path[0])
		$Sprite3D2.flip_h=unit.dir==-1
		$Sprite3D3.global_position=$Sprite3D2.global_position
		if unit.shield_texture!=null:
			if unit.shield_modulate.size()>0:
				$Sprite3D3.visible=true
				$Sprite3D3.texture=unit.shield_texture
				$Sprite3D3.modulate=unit.shield_modulate[unit.shield_stacks]
			else:
				$Sprite3D3.visible=false
		#$Sprite3D2.texture=unit.texture
