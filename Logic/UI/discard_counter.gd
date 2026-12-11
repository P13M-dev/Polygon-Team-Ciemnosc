extends Control

var previewOn:bool

func _process(_delta: float) -> void:
	$Sprite2D/Label.text = str(Game.gm.discard_node.get_child_count())
	var mouseover:bool = ( $Sprite2D.global_transform * $Sprite2D.get_rect()).has_point(get_global_mouse_position())
	if previewOn != mouseover:
		previewOn = mouseover
		Game.gm.request_show_discard = mouseover
