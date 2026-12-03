extends Node3D

var speed : float = 1
var direction : Vector3
var maxSpikeDelay : float
var origin_attack : Node3D
var objetive_group : String

@export var rockSpikes : PackedScene
@export var spikeDelay : float = 0.2


func _ready() -> void:
	maxSpikeDelay = spikeDelay

func setup(new_direction, new_origin_attack : Node3D):
	direction = new_direction
	origin_attack = new_origin_attack
	if origin_attack.origin_entity.is_entity_ally:
		objetive_group = "EnemyBodyPart"
	else:
		objetive_group = "AllyBodyPart"

func _process(delta: float) -> void:
	if direction != null:
		global_position += (direction * speed * delta)
	
	spikeDelay -= delta
	if spikeDelay <= 0.0:
		spikesSetups()
		spikeDelay = maxSpikeDelay

func spikesSetups():
	var i : Node3D = rockSpikes.instantiate()
	
	get_parent().add_child(i)
	i.global_position = global_position
	i.rotation.y = i.global_position.angle_to(direction)
	
	i.get_node("AnimationPlayer").play("out")

func _on_timer_timeout() -> void:
	origin_attack.check_if_all_invokable_freed()
	queue_free()

func _on_area_3d_area_entered(area: Area3D) -> void:
	if area.get_parent().is_in_group("EnemyBodyPart") and objetive_group == "EnemyBodyPart":
		area.get_parent().get_damage("fire", 2, 2)
		origin_attack.successfull_inputs += 1
		origin_attack.check_if_all_invokable_freed()
		queue_free()
	if area.get_parent().is_in_group("AllyBodyPart") and objetive_group == "AllyBodyPart":
		area.get_parent().get_damage("fire", 1, 2)
		origin_attack.check_if_all_invokable_freed()
		queue_free()
