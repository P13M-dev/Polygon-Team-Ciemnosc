@abstract class_name TileEntityResource
extends Resource

@export var type: TileEntity.Type
@export var texture: Texture2D
@export var sprite_offset: float = 0
@export var blocked_by: Array[TileEntity.Type]
@export var kills: Array[TileEntity.Type]
@export var change_into: TileEntity.Type=TileEntity.Type.NONE

@abstract
func is_unit()->bool

@abstract
func create_state()->TileEntityState
