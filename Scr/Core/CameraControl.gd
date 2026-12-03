extends Camera3D

@export var max_position_offset := Vector3(0.5, 0.5, 0.2)
@export var max_rotation_offset := Vector3(0.05, 0.05, 0.05) # En radianes
@export var trauma_decay: float = 1.8 # Velocidad a la que se reduce el temblor
@export var ray_length: float = 1000.0

var trauma: float = 0.0
var time: float = 0.0

func _process(delta: float) -> void:
	if trauma > 0.0:
		trauma = max(trauma - trauma_decay * delta, 0.0)
		time += delta * 30.0
		_apply_shake()

func add_trauma(amount: float) -> void:
	trauma = clamp(trauma + amount, 0.0, 1.0)

func _apply_shake() -> void:
	var shake := trauma * trauma
	
	h_offset = randf_range(-1.0, 1.0) * max_position_offset.x * shake
	v_offset = randf_range(-1.0, 1.0) * max_position_offset.y * shake
	
	rotation.z = randf_range(-1.0, 1.0) * max_rotation_offset.z * shake

func move_camera(new_position : Vector3, new_rotation = Vector3.ZERO, new_size : float = 1):
	var tween = create_tween().set_parallel()
	
	tween.tween_property(self, "position", new_position, 0.7)
	tween.tween_property(self, "rotation", new_rotation, 0.7)
	tween.parallel().tween_property(self, "size", new_size, 0.7)

func get_object_in_mouse():
	var origin: Vector3 = project_ray_origin(get_viewport().get_mouse_position())
	var normal: Vector3 = project_ray_normal(get_viewport().get_mouse_position())
	var end: Vector3 = origin + normal * ray_length
	var query = PhysicsRayQueryParameters3D.create(origin, end)
	query.collide_with_areas = true
	query.collide_with_bodies = false
	
	var space_state:= get_world_3d().direct_space_state
	var result : Dictionary = space_state.intersect_ray(query)
	if !result.is_empty():
		print(result.collider.get_parent().input())
