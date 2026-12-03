extends NodeInvokerClass

@export var Speed : float = 1
@export var max_ally_rotation : float = 30
@export var min_ally_rotation : float = -30

@export var max_enemy_rotation : float = 210
@export var min_enemy_rotation : float = 150

var tween : Tween

func setup(new_objetive : Array, new_origin_entity):
	super.setup(new_objetive, new_origin_entity)
	GameDataManager.MAIN.camera.move_camera(Vector3(0,1,0), Vector3(deg_to_rad(-45), 0,0), 2.2)
	movement_tween()

func movement_tween():
	tween = create_tween().set_loops()
	
	var max_rotation : float = 0
	var min_rotation : float = 0
	
	if origin_entity.is_entity_ally:
		max_rotation = max_ally_rotation
		min_rotation = min_ally_rotation
	else:
		max_rotation = max_enemy_rotation
		min_rotation = min_enemy_rotation
	
	tween.tween_property($Movement, "rotation:y", deg_to_rad(max_rotation), Speed)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property($Movement, "rotation:y", deg_to_rad(min_rotation), Speed)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_IN_OUT)

func _process(delta: float) -> void:
	if origin_entity:
		if attack_delay <= 0.5:
			attack_delay += delta
			return
		
		if !origin_entity.is_entity_ally:
			if $Movement/RayCast3D.is_colliding():
				collision = $Movement/RayCast3D.get_collider().get_parent()
				if collision.is_in_group("AllyBodyPart"):
					invoke()
		else:
			if $Movement/RayCast3D.is_colliding():
				if is_instance_valid($Movement/RayCast3D.get_collider()):
					collision = $Movement/RayCast3D.get_collider().get_parent()
					if collision.is_in_group("EnemyBodyPart"):
						$Movement/Sprite3D.modulate = Color("ff00ff")
						tween.set_speed_scale(0.5)
					else:
						$Movement/Sprite3D.modulate = Color("ffffffff")
						tween.set_speed_scale(1)
			else:
				$Movement/Sprite3D.modulate = Color("ffffffff")
				tween.set_speed_scale(1)

			if Input.is_action_just_pressed(origin_entity.FightResourceStats.input):
				invoke()

func invoke():
	super.invoke()
	
	if inkoved_obj <= max_invokable_limits_obj:
		var i : Node3D = invokable_obj.instantiate()
		get_parent().add_child(i)
		if max_invokable_limits_obj - inkoved_obj == max_invokable_limits_obj:
			i.setup(global_position.direction_to($Movement/Marker3D.global_position), self)
		else:
			i.setup(global_position.direction_to($Movement/Marker3D.global_position), self)

func _on_timer_timeout() -> void:
	for body_part in origin_entity.body_parts:
		body_part.animated_sprite_3D.play("Idle")
	await GameDataManager.MAIN.camera.move_camera(Vector3(0,0,0), Vector3(deg_to_rad(-15), 0,0))
	origin_entity.FIGHT_SCENE_PATH.turns()
	queue_free()
