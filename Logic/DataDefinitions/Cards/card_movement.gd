class_name MovementCard
extends CardBase

@export var image: Texture2D


func get_widget(library:WidgetLibrary) -> Array[CardWidgetBase]:
	var move_widget : MoveWidget = library.move.instantiate()
	
	Game.bm.get_parent().add_child(move_widget)
	
	return [move_widget]

func cast_on(_f:FieldCollider) -> void:
	pass

func activate() -> void:
	print("MOVEMENT MODE ACTIVATED")

func cast(f:Array[CardWidgetBase.WidgetResult]) -> void:
	var r:MoveWidget.MovementWidgetResult=f[0]
	print("casting movement")
	print("from ",r.from.board_position_x," ",r.from.board_position_y)
	print("to ",r.to.board_position_x," ",r.to.board_position_y)
