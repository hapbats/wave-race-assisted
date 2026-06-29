class_name MovementController
extends Resource

@export var display_name: String = "Movement Controller"


func activated(body: CharacterBody2D, state: MovementState) -> void:
	pass


func deactivated(body: CharacterBody2D, state: MovementState) -> void:
	pass


func physics_step(
	body: CharacterBody2D,
	state: MovementState,
	input: MovementInput,
	delta: float
) -> void:
	pass


func handle_collision(
	body: CharacterBody2D,
	state: MovementState,
	collision: KinematicCollision2D
) -> void:
	pass
