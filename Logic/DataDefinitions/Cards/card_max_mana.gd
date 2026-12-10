class_name MaxManaCard
extends CardBase

@export var mana:int=1
@export var image:Texture2D



func get_widget(library:WidgetLibrary) -> Array[CardWidgetBase]:
	var filed_cast:CastWidget=library.cast.instantiate()
	Game.bm.get_parent().add_child(filed_cast)
	var w:Array[CardWidgetBase]=[filed_cast]#CardBase.SecelectFieldWidget.new()
	return w
	
func cast_on(f:FieldCollider) -> void:
	pass

func cast(f:Array[CardWidgetBase.WidgetResult]) -> void:
	var v:CastWidget.WidgetField=f[0]
	Game.mana.max_mana+=mana
