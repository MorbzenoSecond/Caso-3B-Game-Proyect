extends Control

var movement_resource : FightMovements 

@onready var button = $TypeAttackButton
@onready var sprite = $"TypeAttackButton/8x8Icons/targets"
@onready var icon = $TypeAttackButton/Icon
@onready var effects_animated_sprite_2D = $"TypeAttackButton/8x8Icons/effect"

@onready var name_label = $TypeAttackButton/NameLabel
@onready var number_label = $TypeAttackButton/NumberLabel
@onready var description_label = $TypeAttackButton/Control/DescriptionLabel

var is_selected : bool = false
var animation_tween : Tween
var appear_tween : Tween
var big_line_vertex : PackedVector2Array = [Vector2(546.0, 2.0), Vector2(323.2221, 2.0), Vector2(2.0, 2.0), Vector2(2.0, 78.0), Vector2(546.0, 78.0)]
var small_line_vertex : PackedVector2Array = [Vector2(457.0, 2.0), Vector2(323.2221, 2.0), Vector2(2.0, 2.0), Vector2(2.0, 78.0), Vector2(457.0, 78.0)]

func grow_tween():
	is_selected = true
	if animation_tween:
		if !animation_tween.is_running():
			animation_tween.kill()
	animation_tween = create_tween()
	animation_tween.parallel().tween_property($TypeAttackButton/Control, "size:y", 84, 0.25).set_ease(Tween.EASE_OUT)
	animation_tween.parallel().tween_property(self, "custom_minimum_size:y", 156 , 0.25).set_ease(Tween.EASE_OUT)
	animation_tween.parallel().tween_property(button, "size:x", 544 , 0.25).set_ease(Tween.EASE_OUT)
	#animation_tween.parallel().tween_property($TypeAttackButton/Line2D, "points", [Vector2(457.0, 2.0), Vector2(323.2221, 2.0), Vector2(2.0, 2.0), Vector2(2.0, 78.0), Vector2(457.0, 78.0)], 0.12)
	animation_tween.parallel().tween_property($TypeAttackButton/Line2D, "points", big_line_vertex, 0.25).set_ease(Tween.EASE_OUT)
	animation_tween.parallel().tween_property($TypeAttackButton/Line2D2, "points", big_line_vertex, 0.25).set_ease(Tween.EASE_OUT)
	animation_tween.parallel().tween_property($TypeAttackButton/Control/ColorRect, "size:x", 544, 0.25).set_ease(Tween.EASE_OUT)
	animation_tween.parallel().tween_property($"TypeAttackButton/8x8Icons", "position:x", 520, 0.25).set_ease(Tween.EASE_OUT)
	animation_tween.parallel().tween_property($TypeAttackButton/Control/DescriptionLabel, "size:x", 540, 0.25).set_ease(Tween.EASE_OUT)

func decrease_tween():
	if animation_tween:
		if !animation_tween.is_running():
			animation_tween.kill()
	animation_tween = create_tween()
	animation_tween.parallel().tween_property($TypeAttackButton/Control, "size:y", 0, 0.12).set_ease(Tween.EASE_IN)
	animation_tween.parallel().tween_property(self, "custom_minimum_size:y", 80 , 0.12).set_ease(Tween.EASE_IN)
	animation_tween.parallel().tween_property(button, "size:x", 459 , 0.12).set_ease(Tween.EASE_IN)
	#animation_tween.parallel().tween_property($TypeAttackButton/Line2D, "points", [Vector2(457.0, 2.0), Vector2(323.2221, 2.0), Vector2(2.0, 2.0), Vector2(2.0, 78.0), Vector2(457.0, 78.0)], 0.12)
	animation_tween.parallel().tween_property($TypeAttackButton/Line2D, "points", small_line_vertex, 0.12).set_ease(Tween.EASE_IN)
	animation_tween.parallel().tween_property($TypeAttackButton/Line2D2, "points", small_line_vertex, 0.12).set_ease(Tween.EASE_IN)
	animation_tween.parallel().tween_property($TypeAttackButton/Control/ColorRect, "size:x", 544, 0.12).set_ease(Tween.EASE_IN)
	animation_tween.parallel().tween_property($"TypeAttackButton/8x8Icons", "position:x", 435, 0.12).set_ease(Tween.EASE_IN)
	animation_tween.parallel().tween_property($TypeAttackButton/Control/DescriptionLabel, "size:x", 451, 0.12).set_ease(Tween.EASE_IN)
	is_selected = false

func appear_animation():
	if appear_tween:
		if appear_tween.is_running():
			appear_tween.kill()
	
	appear_tween = create_tween()
	appear_tween.set_ease(Tween.EASE_OUT)

	appear_tween.parallel().tween_property(button, "position:x", 0, 0.22).set_ease(Tween.EASE_OUT)
	appear_tween.parallel().tween_property(button, "modulate", Color("ffffff"), 0.34)

func disappear_animation():
	if appear_tween:
		if appear_tween.is_running():
			appear_tween.kill()
	
	appear_tween = create_tween()
	appear_tween.set_ease(Tween.EASE_OUT)

	appear_tween.parallel().tween_property(button, "position:x", 458, 0.22).set_ease(Tween.EASE_OUT)
	appear_tween.parallel().tween_property(button, "modulate", Color("33333300"), 0.34)
	appear_tween.tween_callback(queue_free)
