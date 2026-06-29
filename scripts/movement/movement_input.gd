class_name MovementInput
extends RefCounted

var direction: Vector2 = Vector2.ZERO
var has_direction: bool = false
var brake: bool = false
var speed_change_dir: int = 0


static func from_actions() -> MovementInput:
	var movement_input := MovementInput.new()
	movement_input.direction = Input.get_vector("left", "right", "up", "down")
	movement_input.has_direction = movement_input.direction.length() != 0.0
	movement_input.brake = Input.is_action_pressed("button_1")
	
	if Input.is_action_just_pressed("speed_up"):
		movement_input.speed_change_dir += 1
	if Input.is_action_just_pressed("speed_down"):
		movement_input.speed_change_dir -= 1
	
	return movement_input
