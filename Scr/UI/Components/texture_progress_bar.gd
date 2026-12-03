extends TextureProgressBar

var input_command : String = ""
var origin_node = null
var original_position : Vector2
var original_scale : Vector2

@export var max_position_offset := Vector2(0.5, 0.5)
@export var trauma_decay: float = 2
var trauma: float = 0.0
var time: float = 0.0

func setup(new_original_scale : Vector2 = Vector2.ZERO, new_original_position : Vector2 = Vector2.ZERO, new_origin_node : Node3D = null, new_input_command : String = "", new_color_scheme : Color = Color(1.0, 1.0, 1.0, 1.0)):
	original_scale = new_original_scale
	original_position = new_original_position
	scale = new_original_scale
	position = new_original_position
	$Letter.play(new_input_command)
	origin_node = new_origin_node
	input_command = new_input_command
	tint_progress = new_color_scheme

func _process(delta: float) -> void:
	if trauma > 0.0:
		trauma = max(trauma - trauma_decay * delta, 0.0)
		time += delta * 30.0
		_apply_shake(delta)
	if origin_node:
		value = origin_node.defense_executed_delay / origin_node.max_defense_executed_delay * 100
	if InputMap.has_action(input_command):
		if Input.is_action_just_pressed(input_command):
			if origin_node.can_input:
				input_pressed()
			else:
				add_trauma(2)

func input_pressed():
	GameDataManager.MAIN.camera.get_object_in_mouse()
	deactivate_tween()

func deactivate_tween():
	var tween: Tween = create_tween()
	tween.tween_property(self, "position", original_position + position / 10,  0.1).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(self, "modulate", Color("ffffff91"),  0.1).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(self, "scale", original_scale * 0.95,  0.1).set_ease(Tween.EASE_OUT)
	tween.tween_interval(1.65)
	tween.tween_property(self, "trauma", 0,  0)
	tween.tween_property(self, "position", original_position,  0.05).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(self, "modulate", Color("ffffffff"),  0.05).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(self, "scale", original_scale,  0.05).set_ease(Tween.EASE_OUT)

func add_trauma(amount: float) -> void:
	trauma = clamp(trauma + amount, 0.0, 2.0)

func _apply_shake(delta) -> void:
	var shake := trauma * trauma
	
	# Aplica desplazamiento directo usando offset y rotación
	offset_transform_position.x = randf_range(-1.0, 1.0) * max_position_offset.x * shake
	offset_transform_position.y = randf_range(-1.0, 1.0) * max_position_offset.y * shake
