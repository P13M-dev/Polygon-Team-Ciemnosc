class_name TileEntity
extends Node3D

enum Type {
	FIRE = 0,
	PUDDLE = 1,
	ROCK = 2,
	FOREST = 3,
	WIND = 4,
	ICE = 5,
	NONE = 6, # TODO: migrate to 0, swap with fire
}

var resource: TileEntityResource:
	set(value):
		resource=value
		state=value.create_state()
		if sprite3D==null:
			sprite3D = Sprite3D.new()
			sprite3D.texture = resource.texture
		add_child(sprite3D)
		sprite3D.rotate_x(-PI/2)
		sprite3D.position = Vector3(0,0.1,resource.sprite_offset)
		sprite3D.pixel_size = 64.0/sprite3D.texture.get_height()

var state: TileEntityState:
	set(value):
		state = value
		value.entity = self

var template_path:String
var tile: Tile
var sprite3D: Sprite3D

func die() -> void:
	print("DIE")
	if tile!=null:
		tile.entities.erase(self)
	queue_free()


func save() -> SaveGameEffectResource:
	var result := SaveGameEffectResource.new()
	result.template = template_path
	result.state = state.duplicate()
	return result
