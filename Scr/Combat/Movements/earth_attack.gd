
extends Node3D

@export var Speed : float = 1
@export var max_rotation : float = 30
@export var rocks : PackedScene

var collision : Object

func _ready() -> void:
	movement_tween()

func movement_tween():
	var tween = create_tween().set_loops()
	
	tween.tween_property($Movement, "rotation:y", deg_to_rad(max_rotation), Speed)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property($Movement, "rotation:y", -deg_to_rad(max_rotation), Speed)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_IN_OUT)

func _process(delta: float) -> void:
	if $Movement/RayCast3D.is_colliding():
		collision = $Movement/RayCast3D.get_collider()
	if Input.is_action_just_pressed("click"):
		
		var i = rocks.instantiate()
		add_child(i)
		i.setup(global_position.direction_to($Movement/Marker3D.global_position) )
