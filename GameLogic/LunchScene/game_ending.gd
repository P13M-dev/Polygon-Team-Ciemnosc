extends Node
var time:float=0.0
var winning:bool=false
func win()->void:
	print("WWWWWWWWWWWWWww")
	winning=true

func _process(delta: float) -> void:
	#if  (not $"../BoardManager".is_enemy_life) or (not $"../BoardManager".is_player_life):
	if winning or (not $"../BoardManager".is_player_life):
		print("DDDDD")
		time+=delta
		if time>0.6:
			#if not $"../BoardManager".is_enemy_life:
			#	$"../GameWIN".visible=true
			if winning:
				$"../GameWIN".visible=true
			if not $"../BoardManager".is_player_life:
				$"../GameOVER".visible=true
		if time>1.8:
			get_tree().reload_current_scene()
