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
var sprite3D: Sprite3D
var selected:bool=false
@export var attack_texture: AnimatedTexture
@export var path:Array[Vector3]=[]
var path_time:float=0.0
var dir:int=0
@export var walk_texture: AnimatedTexture
