class_name FieldCollider
extends Area3D

var is_hover := false

func get_tile() -> Tile:
	var res:Tile = get_parent()
	return res
