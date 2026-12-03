extends Node
class_name Mouse3D
@export var cam:Camera3D
@export var ray:RayCast3D
var current_field:FieldCollider=null

func  _ready() -> void:
	Game.mouse3d=self

func _process(_delta: float) -> void:
	var ogr:Vector3=cam.project_ray_origin(get_viewport().get_mouse_position())
	var no:Vector3=cam.project_ray_normal(get_viewport().get_mouse_position())
	
	ray.global_transform=Transform3D.IDENTITY.translated(ogr)
	ray.target_position=no*10000.0
	ray.force_raycast_update()
	if current_field!=null:
		current_field.is_hover=false
	if ray.is_colliding():
		var collider:CollisionObject3D=ray.get_collider()
		if collider is FieldCollider:
			collider.is_hover=true
			current_field=collider
	else:
		current_field=null
