class_name CardNode
extends ColorRect

@export var efect:String="XX"

@export var card:CardBase

const CARD_SCENE : PackedScene = preload("res://Logic/UI/Card/card_node.tscn")

func _ready() -> void:
	if card!=null:
		$Label.text=card.name
		if $TextureRect2!=null:
			$TextureRect2.texture=card.image
		if  $Label2!=null:
			$Label2.text=card.description
		if card.card_image!=null:
			$TextureRect.texture=card.card_image
		$Label.add_theme_color_override("font_color",card.font_color)
		$Label2.add_theme_color_override("default_color",card.font_color)


static func create(template:CardBase) -> CardNode:
	var cn := CARD_SCENE.instantiate() as CardNode
	cn.card = template
	return cn
