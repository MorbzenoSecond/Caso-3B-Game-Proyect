extends Control

@onready var allies = $MarginContainer/Characters/Allies
@onready var enemies =  $MarginContainer/Characters/Enemies
@onready var back_ground = $BackGround
@onready var movement_icon_sprite = $MarginContainer/Characters/IconSprite2D
@onready var shader_particlers = $MarginContainer/Characters/ShaderParticles

var modulate_array : Array = [Color(1.0, 1.0, 1.0, 1.0), Color(0.641, 0.641, 0.641, 1.0), Color(0.34, 0.34, 0.34, 1.0), Color(0.199, 0.199, 0.199, 1.0)]

var appear_tween : Tween

func setup(attack_effect, attack_effect_enum, new_movement_icon_sprite :  CompressedTexture2D , characters: Array = [], origin_character_side : String = "player"):
	clear()
	
	var character_to_hit : int = 0
	var enemy_to_hit : int = 0
	
	var index = 0
	for character in characters:
		var new_animated_sprite_2d = AnimatedSprite2D.new()
		
		new_animated_sprite_2d.offset = character.animated_sprite_3D.sprite_frames.get_meta("offset_position_for_ui")
		
		if character.origin_entity.data["type"] == "player":
			allies.add_child(new_animated_sprite_2d)
			new_animated_sprite_2d.offset.x += character_to_hit
			character_to_hit -= 15
		else:
			enemies.add_child(new_animated_sprite_2d)
			new_animated_sprite_2d.offset.x += enemy_to_hit
			enemy_to_hit += 15
			new_animated_sprite_2d.modulate = modulate_array[index]
			new_animated_sprite_2d.z_index = -index
			index += 1
		
		
		new_animated_sprite_2d.sprite_frames = load(character.animated_sprite_3D.sprite_frames.resource_path)
		new_animated_sprite_2d.play("Idle")
		

	movement_icon_sprite.texture = new_movement_icon_sprite
	#back_ground.play(origin_character_side)
	var new_color_a : Color = Color(0.0, 0.0, 0.0, 0.0)
	var new_color_b : Color = Color(0.0, 0.0, 0.0, 0.0)

	match attack_effect:
		attack_effect_enum.neutral:
			new_color_a = Color(0.186, 0.186, 0.186, 0.144)
			new_color_b = Color(1.0, 1.0, 1.0, 1.0)
		attack_effect_enum.fire:
			new_color_a = Color(0.901, 0.478, 0.158, 0.144)
			new_color_b = Color(1.0, 0.086, 0.086, 1.0)
		attack_effect_enum.chaos:
			new_color_a = Color(0.477, 0.309, 0.609, 0.0)
			new_color_b = Color(0.843, 0.51, 0.859, 1.0)
		attack_effect_enum.electricity:
			new_color_a = Color(0.268, 0.913, 0.851, 0.144)
			new_color_b = Color(0.269, 1.0, 0.716, 1.0)
		attack_effect_enum.cure:
			new_color_a = Color(0.515, 1.0, 0.284, 0.144)
			new_color_b = Color(0.155, 1.0, 0.153, 1.0)

	if origin_character_side == "enemy":
		position = Vector2(1544.0, 485.0)
		allies.position = Vector2(85, 13)
		enemies.position = Vector2(146, 13)
		$MarginContainer/Characters/IconSprite2D.position = Vector2(109, 11)
		$MarginContainer/Characters/ShaderParticles.position = Vector2(10, 0)
		back_ground.flip_h = true
		appear_animation(752.0, 732.0, 132, new_color_a, new_color_b, -8)
	else:
		position = Vector2(-360, 485.0)
		allies.position = Vector2(22, 13)
		enemies.position = Vector2(83, 13)
		$MarginContainer/Characters/IconSprite2D.position = Vector2(59, 11)
		$MarginContainer/Characters/ShaderParticles.position = Vector2(0, 0)
		back_ground.flip_h = false
		appear_animation(400, 420, 1020, new_color_a, new_color_b, 8)


func clear():
	for i in allies.get_children():
		i.queue_free()
	for i in enemies.get_children():
		i.queue_free()

func appear_animation(new_position, position_rash, new_fade_position, new_color_a, new_color_b, new_g_speed):
	if appear_tween:
		if appear_tween.is_running():
			appear_tween.kill()

	var mat :Material= shader_particlers.material.duplicate()
	var original_mat = mat
	shader_particlers.material = mat
	
	
	appear_tween = create_tween()
	appear_tween.set_ease(Tween.EASE_OUT)

	appear_tween.tween_property(self, "modulate", Color("ffffff00"), 0)
	appear_tween.parallel().tween_property(shader_particlers.material, "shader_parameter/g_speed:x", new_g_speed, 0.0)
	appear_tween.tween_property(self, "modulate", Color("ffffff"), 0.25)
	appear_tween.parallel().tween_property(shader_particlers.material, "shader_parameter/g_color_a", new_color_a, 0.25)
	appear_tween.parallel().tween_property(shader_particlers.material, "shader_parameter/g_color_b", new_color_b, 0.25)
	appear_tween.parallel().tween_property(self, "position:x", new_position, 0.2)
	appear_tween.tween_property(self, "position:x", position_rash, 1.5).set_ease(Tween.EASE_OUT_IN)
	appear_tween.parallel().tween_interval(1.2)
	appear_tween.tween_property(self, "position:x", new_fade_position, 0.25).set_ease(Tween.EASE_OUT_IN)
	appear_tween.parallel().tween_property(shader_particlers.material, "shader_parameter/g_color_a", Color(0.0, 0.0, 0.0, 0.0), 0.25)
	
	appear_tween.parallel().tween_property(shader_particlers.material, "shader_parameter/g_color_b", Color(0.0, 0.0, 0.0, 0.0), 0.25)
	appear_tween.parallel().tween_property(self, "modulate", Color("ffffff00"), 0.25)
	
	
	
