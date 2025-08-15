extends Node3D

var chaff_scene = preload("uid://rrdbhapvruc0")

@onready var enemies: Node3D = %enemies

func _on_enemy_spawner_timer_timeout() -> void:
	if enemies.get_child_count() < 500:
		var chaff = chaff_scene.instantiate()
		enemies.add_child(chaff)
		
		chaff.global_position = global_position
