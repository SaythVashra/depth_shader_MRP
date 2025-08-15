extends Node3D

@onready var flashlight: SpotLight3D = %flashlight

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("flashlight"):
		toggle_flashlight()

func toggle_flashlight() -> void:
	if flashlight.is_visible_in_tree():
		flashlight.hide()
	else:
		flashlight.show()
