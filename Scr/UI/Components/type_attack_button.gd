extends Control

var movement_resource : FightMovements 

@onready var button = $TypeAttackButton
@onready var sprite = $TypeAttackButton/targets
@onready var icon = $TypeAttackButton/Icon
@onready var effects_animated_sprite_2D = $TypeAttackButton/effect

@onready var name_label = $TypeAttackButton/NameLabel
@onready var number_label = $TypeAttackButton/NumberLabel

var is_selected : bool = false
var animation_tween : Tween
var appear_tween : Tween
var big_line_vertex : PackedVector2Array = [Vector2(546.0, 2.0), Vector2(323.2221, 2.0), Vector2(2.0, 2.0), Vector2(2.0, 78.0), Vector2(546.0, 78.0)]
var small_line_vertex : PackedVector2Array = [Vector2(457.0, 2.0), Vector2(323.2221, 2.0), Vector2(2.0, 2.0), Vector2(2.0, 78.0), Vector2(457.0, 78.0)]

func grow_tween():
	if animation_tween:
		if !animation_tween.is_running():
			animation_tween.kill()
	animation_tween = create_tween()
	animation_tween.parallel().tween_property($TypeAttackButton/Control, "size:y", 84, 0.12).set_trans(Tween.TRANS_BOUNCE)
	animation_tween.parallel().tween_property(self, "custom_minimum_size:y", 156 , 0.12).set_trans(Tween.TRANS_BOUNCE)
	animation_tween.parallel().tween_property(button, "size:x", 544 , 0.12)
	#animation_tween.parallel().tween_property($TypeAttackButton/Line2D, "points", [Vector2(457.0, 2.0), Vector2(323.2221, 2.0), Vector2(2.0, 2.0), Vector2(2.0, 78.0), Vector2(457.0, 78.0)], 0.12)
	animation_tween.parallel().tween_property($TypeAttackButton/Line2D, "points", big_line_vertex, 0.12)
	animation_tween.parallel().tween_property($TypeAttackButton/Line2D2, "points", big_line_vertex, 0.12)
	animation_tween.parallel().tween_property($TypeAttackButton/Control/ColorRect, "size:x", 544, 0.12)
	is_selected = true

func decrease_tween():
	if animation_tween:
		if !animation_tween.is_running():
			animation_tween.kill()
	animation_tween = create_tween()
	animation_tween.parallel().tween_property($TypeAttackButton/Control, "size:y", 0, 0.12).set_trans(Tween.TRANS_BOUNCE)
	animation_tween.parallel().tween_property(self, "custom_minimum_size:y", 80 , 0.12).set_trans(Tween.TRANS_BOUNCE)
	animation_tween.parallel().tween_property(button, "size:x", 459 , 0.12)
	#animation_tween.parallel().tween_property($TypeAttackButton/Line2D, "points", [Vector2(457.0, 2.0), Vector2(323.2221, 2.0), Vector2(2.0, 2.0), Vector2(2.0, 78.0), Vector2(457.0, 78.0)], 0.12)
	animation_tween.parallel().tween_property($TypeAttackButton/Line2D, "points", small_line_vertex, 0.12)
	animation_tween.parallel().tween_property($TypeAttackButton/Line2D2, "points", small_line_vertex, 0.12)
	animation_tween.parallel().tween_property($TypeAttackButton/Control/ColorRect, "size:x", 544, 0.12)
	is_selected = false

func appear_animation():
	if appear_tween:
		if appear_tween.is_running():
			appear_tween.kill()
	
	appear_tween = create_tween()
	appear_tween.set_ease(Tween.EASE_OUT)

	appear_tween.parallel().tween_property(button, "position:x", 0, 0.22)
	appear_tween.parallel().tween_property(self, "modulate", Color("ffffff"), 0.34)
