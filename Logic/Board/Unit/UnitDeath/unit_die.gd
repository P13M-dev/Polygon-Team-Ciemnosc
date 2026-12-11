class_name UnitDie
extends Node3D

var t:float=0.0

func _process(delta: float) -> void:
	t+=delta
	var m:ShaderMaterial=$SubViewport/TextureRect.material
	m.set_shader_parameter("d",t)
	m.set_shader_parameter("d2",t*3.0)
	if t>1.0:
		if Game.bm==null:#test in scence mode
			t=0.0
		else:
			self.queue_free()


func set_up(tex:Texture2D,c:Color)->void:
	$SubViewport/TextureRect.texture=tex
	var m:ShaderMaterial=$SubViewport/TextureRect.material.duplicate()
	$SubViewport/TextureRect.material=m
	m.set_shader_parameter("c",c)
