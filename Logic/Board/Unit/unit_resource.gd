class_name Unit
extends Resource

@export var shield_stacks: int = 0
@export var type: Elemental.Type = Elemental.Type.NONE
@export var texture: Texture2D
@export var shield_texture: Texture2D
@export var shield_modulate:Array[Color]=[]
@export var modulate:Color
@export var modulate2:Color
@export var movesPerTurn:int=1 #ile pól na ture może przejść
@export var enemy:bool=true # potem możemy zrobić jakiś enum jak chcemy neutral team
@export var attack_texture: AnimatedTexture
@export var path:Array[Vector3]=[]
@export var walk_texture: AnimatedTexture

var template_path:String

var sprite3D: Sprite3D
var selected:bool = false
var path_time:float = 0.0
var dir:int = 0
var at:float = 1.0


func update_after_turn() -> void:
	at = 0.0


func update(delta:float)->void:
	at += delta
	if path.size() > 1:
		path_time=min(1.0,path_time+delta)


func get_texture()->Texture2D:
	if attack_texture != null and at < 2.0:
		if Game.bm.is_player_life:
			return walk_texture
		return attack_texture
	return texture


func get_modulate() -> Color:
	if Game.move_widget and self == Game.move_widget.player_unit:
		return modulate2
	return modulate


func get_sprite_position(sprite_offset:Vector3) -> Vector3:
	if path.size()>1:
		var move_offset := path[0] - path[1].lerp(path[0], path_time)
		return sprite_offset + move_offset
	return sprite_offset


func unit_moved(from:Tile, to:Tile) -> void:
	var f := from.get_coords()
	var t := to.get_coords()
	path=[from.global_position,to.global_position]
	path_time=0.0
	dir = 1 if (t.x-f.x-(t.y-f.y))>0 else -1


func save() -> SaveGameEffectResource:
	var result := SaveGameEffectResource.new()
	result.template = template_path
	return result
