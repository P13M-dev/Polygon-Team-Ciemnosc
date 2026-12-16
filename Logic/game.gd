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
var toast:Toast
var loading_save := false


func _ready() -> void:
	Console.add_command("save_game", save_game)
	Console.add_command("load_last", load_last_save)


func _process(_delta: float) -> void:
	if Input.is_key_pressed(KEY_5):
		DisplayServer.window_set_mode(DisplayServer.WindowMode.WINDOW_MODE_FULLSCREEN)


func get_board()->BoardManager:
	assert(bm!=null)
	return bm


func get_mouse_tile()->Tile:
	assert(mouse3d!=null)
	return mouse3d.current_field.get_parent()


func start_level(lv:Level)->void:
	level = lv
	get_tree().change_scene_to_file(MAIN_GAME_SCENE)


func save_game() -> void:
	SaveGameResource.create_game_save()


func load_last_save() -> void:
	SaveGameResource.load_last_save()
