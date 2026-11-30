extends Control

func _process(_delta: float) -> void:
	$Sprite2D/Label.text = str($"../Deck".get_child_count())
