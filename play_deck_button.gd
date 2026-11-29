extends TextureButton

@export var deck:CardDeck
@export var wave:WaveResource
@export var i=5

func _ready() -> void:
	var play:Callable=func()->void:
			Game.deck=deck
			Game.wave=wave
			get_tree().change_scene_to_file("res://GameLogic/LunchScene/combi.tscn")
	self.pressed.connect(play)
