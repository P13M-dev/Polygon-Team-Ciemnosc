extends TextureRect

var t:float=0.0
func set_up(c:CardBase)->void:
	$SubViewport/Card7.card=c
	$SubViewport/Card7._ready()
func _process(delta: float) -> void:
	t+=delta
	var m:ShaderMaterial=material
	m.set_shader_parameter("d",t-0.1)
	if t>1.0:
		if Game.bm==null:#test in scence mode
			t=0.0
		else:
			self.queue_free()
