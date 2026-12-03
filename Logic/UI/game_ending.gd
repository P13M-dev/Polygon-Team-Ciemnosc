class_name GameEndSplash
extends Node

var time:float=0.0
var winning:bool=false


func win()->void:
	print("GAME WON")
	winning=true

func _process(delta: float) -> void:
	var player_is_dead := not Game.get_board().is_player_life
	if winning or player_is_dead:
		time += delta
		if time > 0.6:
			print("SHOW_END_SPLASH")
			if winning:
				$"GameWIN".visible=true
			else:
				$"GameOVER".visible=true
		if time > 1.8:
			print("RESTART LEVEL")
			get_tree().reload_current_scene()
