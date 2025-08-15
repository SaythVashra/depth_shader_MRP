extends Node3D

@export var acceleration = 100
@export var default_move_max_speed: float = 7

@onready var player: RigidBody3D = get_owner()
#var ground_raycast: RayCast3D
#var is_grounded

var move_max_speed: float
var max_upward_velocity = 5

var aim_move_max_speed: float

var current_move_speed: float

func _ready():
	#ground_raycast = %GroundRayCast
	move_max_speed = default_move_max_speed

func _physics_process(delta):
	
	aim_move_max_speed = move_max_speed * 0.5
	
#	---------- Ground Detection ----------
	#var result = ground_raycast.get_collider()
	#
	#if result:
		#is_grounded = true
	#else:
		#is_grounded = false
	
#	---------- Movement ----------
	var input_vector = Input.get_vector("left","right","up","down")
	var move_vector = Vector3(input_vector.x, 0, input_vector.y)
	
	var delta_acceleration = acceleration * delta
	
	player.linear_velocity.x = move_toward(player.linear_velocity.x, move_vector.x * current_move_speed, delta_acceleration)
	player.linear_velocity.z = move_toward(player.linear_velocity.z, move_vector.z * current_move_speed, delta_acceleration)
	
	if Input.is_action_pressed("aim"):
		current_move_speed = aim_move_max_speed
	else:
		current_move_speed = move_max_speed
	
	#if Input.is_action_just_pressed("jump") && is_grounded:
		#player.apply_impulse(Vector3.UP * 500)
	
	if player.linear_velocity.y > max_upward_velocity:
		player.linear_velocity.y = max_upward_velocity
	
	#print(is_grounded)
	#print(player.linear_velocity)
