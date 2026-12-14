extends Control

@export var FightResourceStats : FightMovementsResource

@onready var fight_scene = get_parent().get_parent()
@onready var origin_character = $"../../"
@onready var FIGHT_SCENE_PATH = get_parent().get_parent()
@onready var Movement_type_control = $MovementTypeControl

var selected_attack

var appear_tween : Tween

func clean():
	var box_items = $MovementTypeControl/ScrollContainer/VBoxContainer.get_children()
	for i : TextureButton in $MenuControl.get_children():
		if !i.is_hovered():
			var icon_path = "res://Assets/Art/2DSprites/Icons/"+ i.name+".png"
			i.texture_normal = load(icon_path)
	if !box_items.is_empty():
		for i in box_items:
			i.disappear_animation()

var animation_tween : Tween

var open_animation_tween : Tween

var callable : Callable

var big_line_vertex : PackedVector2Array = [Vector2(2.0, 343.0), Vector2(2.0, 2.0), Vector2(573.0, 2.0), Vector2(573.0, 343.0)]

var small_line_vertex : PackedVector2Array = [Vector2(2.0, 83.0), Vector2(2.0, 2.0), Vector2(573.0, 2.0), Vector2(573.0, 83.0)]

var theme_override_color_scroll_hint_vertical_color : Color

var can_touch_button : bool = true

func open_movement_section():
	if open_animation_tween:
		if !open_animation_tween.is_running():
			open_animation_tween.kill()
	open_animation_tween = create_tween()
	open_animation_tween.parallel().tween_property(Movement_type_control, "size:y", 256.0, 0.25).set_ease(Tween.EASE_OUT)
	open_animation_tween.parallel().tween_property($ColorRect2, "size:y", 256.0, 0.25).set_ease(Tween.EASE_OUT)
	open_animation_tween.parallel().tween_property($Line2D2, "points", big_line_vertex, 0.25).set_ease(Tween.EASE_OUT)
	open_animation_tween.parallel().tween_property($MovementTypeControl/ScrollContainer, "theme_override_colors/scroll_hint_vertical_color", theme_override_color_scroll_hint_vertical_color, 0.25).set_ease(Tween.EASE_OUT)
	open_animation_tween.tween_callback(callable.bind(origin_character))
	
func close_movement_section():
	if open_animation_tween:
		if !open_animation_tween.is_running():
			open_animation_tween.kill()
	open_animation_tween = create_tween()
	open_animation_tween.parallel().tween_property(Movement_type_control, "size:y", 0, 0.25).set_ease(Tween.EASE_OUT)
	open_animation_tween.parallel().tween_property($ColorRect2, "size:y", 0, 0.25).set_ease(Tween.EASE_OUT)
	open_animation_tween.parallel().tween_property($Line2D2, "points", small_line_vertex, 0.25).set_ease(Tween.EASE_OUT)

func scale_tween(button : TextureButton):
	theme_override_color_scroll_hint_vertical_color = button.get_meta("Color")
	if animation_tween:
		if !animation_tween.is_running():
			animation_tween.kill()
	var icon_path = "res://Assets/Art/2DSprites/Icons/"+ button.name +"Foccused.png"
	animation_tween = create_tween()

	if FileAccess.file_exists(icon_path):
		animation_tween.tween_property(button, "texture_normal", load(icon_path) , 0)
	animation_tween.tween_callback(close_movement_section)
	animation_tween.tween_property(self, "can_touch_button", false , 0)
	animation_tween.tween_property(button, "scale", Vector2(3,3) , 0.05).set_trans(Tween.TRANS_BOUNCE)
	animation_tween.tween_interval(0.05)
	animation_tween.tween_property(button, "scale", Vector2(4,4) , 0.1).set_trans(Tween.TRANS_BOUNCE)
	animation_tween.tween_interval(0.25)
	animation_tween.tween_callback(open_movement_section)
	animation_tween.tween_interval(0.5)
	animation_tween.tween_property(self, "can_touch_button", true , 0)

func appear_animation():
	if appear_tween:
		if appear_tween.is_running():
			appear_tween.kill()
	
	appear_tween = create_tween()
	appear_tween.set_ease(Tween.EASE_OUT)

	appear_tween.tween_property(self, "visible", true, 0)
	appear_tween.tween_property(self, "modulate", Color("ffffff00"), 0)
	appear_tween.tween_property(self, "modulate", Color("ffffff"), 0.25)
	
	for button : TextureButton in $MenuControl.get_children():
		button.disabled = false

func disappear_animation():
	if appear_tween:
		if appear_tween.is_running():
			appear_tween.kill()
	
	appear_tween = create_tween()
	appear_tween.set_ease(Tween.EASE_OUT)

	appear_tween.tween_property(self, "modulate", Color("ffffff"), 0)
	appear_tween.tween_property(self, "modulate", Color("ffffff00"), 0.25)
	appear_tween.tween_property(self, "visible", false, 0)
	
	for button : TextureButton in $MenuControl.get_children():
		button.disabled = true

func _on_movement_button_button_down() -> void:
	if can_touch_button:
		await clean()
		if fight_scene:
			callable = fight_scene.prepare_attack_options
		await scale_tween($MenuControl/MovementButton)

func _on_objects_button_button_down() -> void:
	if can_touch_button:
		await clean()
		if fight_scene:
			callable = fight_scene.prepare_item_options
		scale_tween($MenuControl/ObjectsButton)

func _on_special_movement_button_button_down() -> void:
	if can_touch_button:
		await clean()
		if fight_scene:
			callable = fight_scene.prepare_unique_attack_options
		scale_tween($MenuControl/SpecialMovementButton)

func _on_scape_button_button_down() -> void:
	if can_touch_button:
		await clean()
		if fight_scene:
			callable = fight_scene.prepare_scape_options
		scale_tween($MenuControl/ScapeButton)
