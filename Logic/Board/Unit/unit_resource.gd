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
var selected:bool=false
var path_time:float=0.0
var dir:int=0
var at:float

func update_after_turn() -> void:
	at = 0.0


func unit_moved(from:Tile, to:Tile) -> void:
	var f := from.get_coords()
	var t := to.get_coords()
	path=[from.global_position,to.global_position]
	path_time=0.0
	# TODO: dir condition looks wierd, double check
	dir = 1 if (t.x-f.x-(t.y-f.y))>0 else -1


func save() -> SaveGameEffectResource:
	var result := SaveGameEffectResource.new()
	result.template = template_path
	return result
