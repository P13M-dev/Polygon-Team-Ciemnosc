extends Node
class_name MusicClass

enum Sounds {
	NONE,
	CAST_FIRE,
	CAST_WATER,
	CAST_NATURE,
	CAST_MOVE,
	DIE_WATER
}

static var paths : Dictionary [Sounds, String] = {
	Sounds.CAST_FIRE   : "res://Sounds/dragon-studio-fire-spell-impact-393921.mp3",
	Sounds.CAST_WATER  : "res://Sounds/universfield-water-splash-199583.mp3",
	Sounds.CAST_NATURE : "res://Sounds/freesound_community-big-plants-crops-growing-quickly-43721.mp3",
	Sounds.CAST_MOVE   : "res://Sounds/biww-whoosh-fly-by-sound-effect-561945.mp3",
	Sounds.DIE_WATER   : "res://Sounds/universfield-water-bubbling-278823.mp3",
}


func make_sound(type: Sounds)->void:
	if type == Sounds.NONE:
		return

	if not type in paths:
		push_error("NO SOUND DEFINED FOR ", type)
		return

	var s:AudioStreamPlayer = AudioStreamPlayer.new()
	self.add_child(s)
	s.stream  = load(paths[type])
	if type in [Sounds.CAST_NATURE, Sounds.DIE_WATER]:
		s.volume_db=+10
	s.play()
	if type==Sounds.DIE_WATER:
		s.seek(s.stream.get_length()*0.9)
	s.finished.connect(func()->void:
		s.queue_free()
	)
