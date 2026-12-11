class_name UnitCard
extends CardBase

@export var unit:Unit
@export var image:Texture2D

func get_widget(library:WidgetLibrary) -> Array[CardWidgetBase]:
	var filed_cast:CastWidget=library.cast.instantiate()
	Game.bm.get_parent().add_child(filed_cast)
	var w:Array[CardWidgetBase]=[filed_cast]#CardBase.SecelectFieldWidget.new()
	return w


func cast_on(_f:FieldCollider)->void:
	pass


func cast_on2(f:FieldCollider)->void:
	var t:Tile=f.get_tile()
	if t.unit==null:
		t.unit=unit.duplicate()


func cast(f:Array[CardWidgetBase.WidgetResult]) -> void:
	var v:CastWidget.WidgetField=f[0]
	#var t:Tile=v.t
	cast_on2(v.f)
