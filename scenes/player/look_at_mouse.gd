extends Node3D

@onready var player: CollisionShape3D = %player_collision_shape
@onready var player_camera: Camera3D = %player_camera
@onready var camera_target: Node3D = %camera_target

const RAY_LENGTH = 1000.0
var ray

func _process(delta):
	
	# get mouse position
	var space_state = get_world_3d().direct_space_state

	var mousepos = get_viewport().get_mouse_position()
	
	# cast ray from camera to mouse position
	var origin = player_camera.project_ray_origin(mousepos)
	var end = origin + player_camera.project_ray_normal(mousepos) * RAY_LENGTH
	var query = PhysicsRayQueryParameters3D.create(origin, end)
	
	ray = space_state.intersect_ray(query)
	
	# make player look at the mouse
	if ray:
		var middle_point = lerp(player.global_position, ray.position, 0.25)
		camera_target.set_global_position(camera_target.global_position.lerp(middle_point, 10 * delta))
		
		var ray_pos_at_player_height:Vector3 = Vector3(ray.position.x, player.global_position.y, ray.position.z)
		
		#Globals.ray_from_camera = ray
		#Globals.ray_pos_at_player_height = ray_pos_at_player_height
		
		player.look_at(ray_pos_at_player_height, Vector3.UP, true)
