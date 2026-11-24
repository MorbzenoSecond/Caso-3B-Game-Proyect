extends Node3D

var speed : float = 1
var direction = null
var maxSpikeDelay : float

@export var rockSpikes : PackedScene
@export var spikeDelay : float = 0.2

func _ready() -> void:
	maxSpikeDelay = spikeDelay

func setup(new_direction):
	direction = new_direction

func _process(delta: float) -> void:
	if direction != null:
		global_position += (direction * speed * delta)
	
	spikeDelay -= delta
	if spikeDelay <= 0.0:
		spikesSetups()
		spikeDelay = maxSpikeDelay

func spikesSetups():
	var i = rockSpikes.instantiate()
	
	get_parent().add_child(i)
	i.global_position = global_position
	
	i.get_node("AnimationPlayer").play("out")

func _on_timer_timeout() -> void:
	queue_free()

func _on_area_3d_area_entered(area: Area3D) -> void:
	print(area.name)
