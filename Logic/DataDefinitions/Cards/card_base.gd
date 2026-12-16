@abstract class_name CardBase
extends Resource

@export var name:String
@export var mana_cost := 1
@export var exile:bool=false
@export var description:String
@export var card_image:Texture2D
@export var font_color:Color
@export var sound:MusicClass.Sounds=MusicClass.Sounds.NONE


class WidetResult:
	pass

class CastResult extends WidetResult:
	var ok:bool

@abstract
func get_widget(library:WidgetLibrary) -> Array[CardWidgetBase]

@abstract
func cast_on(f:FieldCollider) -> void

@abstract
func cast(f:Array[CardWidgetBase.WidgetResult]) -> void
