class_name Mana
extends Control

var mana:int=4
var max_mana:int=4

func _ready() -> void:
	mana=Game.level.max_mana
	max_mana=Game.level.max_mana
	Game.mana=self

func _physics_process(_delta: float) -> void:
	$Label.text=str(mana)+"/"+str(max_mana)

func new_turn() -> void:
	mana = max_mana

func has_mana(n:int) -> bool:
	return mana >= n

func use_mana(n:int) -> void:
	mana -= n
