class_name BasicMovementController
extends MovementController

@export var move_speed: float = 900.0
@export var acceleration: float = 4500.0
@export var friction: float = 5200.0
@export var friction2: float = 5200.0
@export var face_movement_direction: bool = true


func activated(body: CharacterBody2D, state: MovementState) -> void:
	body.velocity = Vector2.ZERO
	state.prev_velocity = Vector2.ZERO
	state.toward_velocity = Vector2.ZERO
	state.speed = move_speed
	state.max_speed = move_speed
	state.collision_timer = 0.0


func physics_step(
	body: CharacterBody2D,
	state: MovementState,
	input: MovementInput,
	delta: float
) -> void:
	state.prev_velocity = body.velocity
	
	if input.has_direction:
		state.toward_velocity = input.direction * move_speed
		body.velocity = body.velocity.move_toward(state.toward_velocity, acceleration * delta)
		state.nose_direction = input.direction.normalized()
		
		if face_movement_direction:
			body.rotation = state.nose_direction.angle() + PI / 2.0
	else:
		state.toward_velocity = Vector2.ZERO
		body.velocity = body.velocity.move_toward(Vector2.ZERO, friction * delta)
	
	state.speed = move_speed
	state.max_speed = move_speed
