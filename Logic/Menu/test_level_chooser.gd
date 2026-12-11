extends ColorRect

@onready var levels_list:OptionButton = $TestLevelsList
@onready var open_button:Button = $RunTestLevel


func _ready() -> void:
	open_button.pressed.connect(run_level)
	fill_level_list()


func fill_level_list() -> void:
	levels_list.add_item("res://Test/Zephyr/test_level_zeph.tres")


func run_level() -> void:
	if levels_list.selected < 0:
		push_error("No test level selected")
		return
	var lv_path := levels_list.get_item_text(levels_list.selected)
	var lv := load(lv_path) as Level
	if not lv:
		push_error("Not a level: ",  lv_path)
		return
	Game.start_level(lv)
