extends TextureButton

@export var deck:CardDeck
@export var wave:WaveResource
@export var i=5

var main_game_scene = "res://Logic/main_game_scene.tscn"

func _ready() -> void:
	var play:Callable=func()->void:
			Game.deck=deck
			Game.wave=wave
			get_tree().change_scene_to_file(main_game_scene)
	self.pressed.connect(play)
