extends MeshInstance3D

@onready var sub_viewport: SubViewport = %sub_viewport
@onready var depth_buffer_camera: Camera3D = %depth_buffer_camera
@onready var sentry_scan_test: MeshInstance3D = %sentry_scan_test

var depth_texture: Texture2D

func _ready() -> void:
	await RenderingServer.frame_post_draw
	depth_texture = sub_viewport.get_texture()
	get_active_material(0).set_shader_parameter("viewport_depth_texture", depth_texture)
	depth_texture.get_image().save_png("res://materials/depth_buffer/depth.png")
	
	var camera_view_matrix: Transform3D = depth_buffer_camera.global_transform.affine_inverse()
	
	print("global_transform: " + str(depth_buffer_camera.global_transform.affine_inverse()))
	print("camera_projection: " + str(depth_buffer_camera.get_camera_projection()))
	print("mesh_transform_on_view_space: " + str(camera_view_matrix * sentry_scan_test.global_position))

func _process(_delta: float) -> void:
	depth_texture = sub_viewport.get_texture()
	get_active_material(0).set_shader_parameter("viewport_depth_texture", depth_texture)
	
	var camera_view_matrix: Transform3D = depth_buffer_camera.global_transform.affine_inverse()
	var camera_projection_matrix: Projection = depth_buffer_camera.get_camera_projection()
	
	get_active_material(0).set_shader_parameter("camera_view_matrix", camera_view_matrix)
	get_active_material(0).set_shader_parameter("camera_projection_matrix", camera_projection_matrix)
