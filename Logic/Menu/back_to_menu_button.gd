extends TextureButton

var menu_scene := "res://main_menu_scene.tscn"

func _ready() -> void:
	pressed.connect(func open_menu()->void: get_tree().change_scene_to_file(menu_scene))
