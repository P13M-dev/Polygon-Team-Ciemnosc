@tool
extends TextureButton

@export var level:Level
@export var label:Label

var main_game_scene := "res://Logic/main_game_scene.tscn"

func _ready() -> void:
	var play:Callable=func()->void:
		if not Engine.is_editor_hint():
			#Game.deck=deck
			#Game.wave=wave
			Game.level=level
			get_tree().change_scene_to_file(main_game_scene)
	self.pressed.connect(play)

func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		if label!=null:
			label.text=level.level_name if level!=null else "NO LEVEL"
