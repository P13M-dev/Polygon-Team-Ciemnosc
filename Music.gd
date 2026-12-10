extends Node
class_name MusicClass
enum Sounds {NONE,CAST_FIRE,CAST_WATER,CAST_NATURE,
			CAST_MOVE,
			DIE_WATER
			}










func make_sound(type: Sounds)->void:
	var s:AudioStreamPlayer = AudioStreamPlayer.new()
	self.add_child(s)
	if type == Sounds.CAST_FIRE:
		s.stream = load("res://Assets/Sounds/dragon-studio-fire-spell-impact-393921.mp3")
	elif type == Sounds.CAST_WATER:
		s.stream = load("res://Assets/Sounds/universfield-water-splash-199583.mp3")
	elif type == Sounds.CAST_NATURE:
		s.stream = load("res://Assets/Sounds/freesound_community-big-plants-crops-growing-quickly-43721.mp3")
		s.volume_db=+10
	elif type == Sounds.CAST_MOVE:
		s.stream = load("res://Assets/Sounds/biww-whoosh-fly-by-sound-effect-561945.mp3")
	elif type == Sounds.DIE_WATER:
		s.stream = load("res://Assets/Sounds/universfield-water-bubbling-278823.mp3")
		s.volume_db=+10
	s.play()
	if type==Sounds.DIE_WATER:
		s.seek(s.stream.get_length()*0.9)
	s.connect("finished", func()->void:
		s.queue_free()
	)
