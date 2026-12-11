extends Line2D

func _process(_delta: float) -> void:
	var active_card := Game.gm.hand_node.active_card
	if active_card == null:
		self.visible = false
		return

	self.visible = true
	var p1:Vector2 = active_card.global_position
	var p2:Vector2 = get_viewport().get_mouse_position()
	points = PackedVector2Array([p1,p2])
