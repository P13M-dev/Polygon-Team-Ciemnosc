class_name Toast
extends CanvasLayer


@onready var bg := $ColorRect as ColorRect
@onready var label := $ColorRect/RichTextLabel as RichTextLabel
@onready var anim := $AnimationPlayer as AnimationPlayer


func _ready() -> void:
	Game.toast = self
	bg.visible = false


func display_toast(text:String) -> void:
	label.text = "[center]%s[/center]"%[text]
	bg.visible = true
	anim.play("fade")
