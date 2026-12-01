@abstract
extends Node
class_name GameLoopStage

@export var active:bool=true

@abstract
func stage_enter()->void
@abstract
func stage_process()->void

func stage_exit()->void:
	Game.gm.next_stage()
	
