class_name MenuWidget
extends CardWidgetBase

var choice_idx := -1

@export var option:Array[String]
@export var option_b:Array[Button]
@export var ok_button:Button
@export var cancel_button:Button

@onready var canvas:CanvasLayer = $"."


func _ready() -> void:
	canvas.visible = false


func widget_ready(_card:CardBase)->void:
	canvas.visible = true
	ok_button.disabled = true
	assert(option_b.size() == option.size(), "Buttons count doesn't match string count.")
	for bid in range(option_b.size()):
		var b := option_b[bid]
		b.text = option[bid]
		b.pressed.connect(func ()->void: choose(bid))
	ok_button.pressed.connect(on_ok_pressed)
	cancel_button.pressed.connect(on_cancel_pressed)

func choose(bid:int)->void:
	if choice_idx >= 0:
		option_b[choice_idx].modulate = Color.WHITE

	choice_idx = bid
	ok_button.disabled = false
	option_b[choice_idx].modulate = Color.DIM_GRAY

func on_ok_pressed()->void:
	canvas.visible=false
	var result := WidgetString.new(option_b[choice_idx].text)
	widget_input.emit(result)

func on_cancel_pressed()->void:
	widget_input.emit(null)

func on_play(_card:CardBase,_result:WidgetResult)->void:
	print("remove move selector")
	queue_free()

func on_fail()->void:
	print("remove move selector")
	queue_free()


class WidgetString extends WidgetResult:
	var vaule:String
	func _init(v:String) -> void:
		vaule=v
	func print_widget_debug_value() -> void:
		print('MenuResult: "',vaule,'"')
