# autoload singleton: Game
extends Node

const MAIN_GAME_SCENE := "res://Logic/main_game_scene.tscn"

var gm:GameManager
var bm:BoardManager
var mouse3d:Mouse3D
var move_widget:MoveWidget
var hand:Hand
var level:Level
var mana:Mana

func get_board()->BoardManager:
	assert(bm!=null)
	return bm

func get_mouse_tile()->Tile:
	assert(mouse3d!=null)
	return mouse3d.current_field.get_parent()

func _process(_delta: float) -> void:
	if Input.is_key_pressed(KEY_5):
		DisplayServer.window_set_mode(DisplayServer.WindowMode.WINDOW_MODE_FULLSCREEN)


func start_level(lv:Level)->void:
	level = lv
	get_tree().change_scene_to_file(MAIN_GAME_SCENE)
