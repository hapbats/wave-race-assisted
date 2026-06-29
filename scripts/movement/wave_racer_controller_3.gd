class_name WaveRacerController2
extends MovementController

@export var theta_d_turn_curve: Curve
@export var velocity_turn_curve: Curve

@export var speed_increase_rate: float = 1200.0
@export var speed_decrease_rate: float = 1250.0

@export var theta_d_limit: float = 6.5

@export var brake_speed_limit: float = 1000.0
@export var brake_acceleration_multiplier: float = 3.0
@export var brake_acceleration: float = 2300.0

@export var sideways_speed_ratio_limit: float = 1.55
@export var sideways_speed_penalty: float = 900.0
@export var perpendicular_acceleration_scale: float = 0.00132

@export var low_speed_turn_multiplier: float = 0.4
@export var low_speed_turn_threshold: float = 1.0 / 6.0
@export var nose_reset_speed_threshold: float = 0.05

@export var reverse_velocity_turn_mod: float = 1.45
@export var forward_velocity_turn_mod: float = 0.6

@export var velocity_to_rotation_angle_k: float = 400.0
@export var velocity_angle_change_c: float = 50.6
@export var brake_velocity_angle_change_c: float = 2.0


func physics_step(
	body: CharacterBody2D,
	state: MovementState,
	input: MovementInput,
	delta: float
) -> void:
	if state.collision_timer > 0.0:
		state.collision_timer -= delta
		input.direction = state.collision_normal
	
	_update_speed_limit(state, input, delta)
	_update_max_speed(state, input)
	
	state.v_parallel_length = body.velocity.dot(input.direction)
	state.v_perpendicular = body.velocity - state.v_parallel_length * input.direction
	
	state.linear_acceleration = _get_acceleration(body, state, input)
	state.perpendicular_acceleration = _get_perpendicular_acceleration(state, input)
	
	if input.has_direction:
		var desired_velocity := input.direction * state.speed + state.v_perpendicular * state.perpendicular_acceleration
		if input.brake:
			state.toward_velocity = desired_velocity.limit_length(brake_speed_limit)
		else:
			state.toward_velocity = desired_velocity.limit_length(state.speed)
	else:
		state.toward_velocity = Vector2.ZERO
	
	if input.brake:
		state.linear_acceleration *= brake_acceleration_multiplier
	
	_update_rotating_velocity(body, state, input, delta)
	
	var velocity_change := state.linear_acceleration * delta
	state.prev_velocity = body.velocity
	body.velocity = body.velocity.move_toward(state.toward_velocity, velocity_change)


func handle_collision(
	body: CharacterBody2D,
	state: MovementState,
	collision: KinematicCollision2D
) -> void:
	var normal := collision.get_normal()
	state.collision_normal = normal
	
	var collision_velocity_change := -normal * body.velocity.dot(normal)
	if collision_velocity_change.length() == 0.0:
		body.position += normal * 2.0
	else:
		body.velocity += collision_velocity_change * 0.1
	
	state.collision_timer = 0.15


func _update_rotating_velocity(
	body: CharacterBody2D,
	state: MovementState,
	input: MovementInput,
	delta: float
) -> void:
	
	var theta_diff_k := 258.0
	var theta_d_c := 2.4
	var velocity_angle_change_c_2 := 1.0
	
	state.turn_amplifier = 1.0
	state.theta_dd_modifier = 1.0
	state.theta_dd_modifier_cutoff = PI / 6.0
	state.prev_nose_direction = state.nose_direction
	
	if body.velocity.length() < state.speed * nose_reset_speed_threshold:
		state.nose_direction = Vector2.RIGHT
		state.nose_direction = state.nose_direction.rotated(state.nose_direction.angle_to(body.velocity))
		return
	
	if input.has_direction:
		state.theta_diff = state.nose_direction.angle_to(input.direction)
	else:
		state.theta_diff = 0.0
	
	theta_diff_k = _map_lin(abs(state.theta_diff), 0.0, PI, 40.0, 125.0, 0.8)
	theta_d_c = _map_lin(abs(state.theta_d), 0.0, PI, 2.9, 7.0, 1.0)
	
	if abs(state.theta_diff) < state.theta_dd_modifier_cutoff:
		state.theta_dd_modifier = 1.0
	else:
		state.theta_dd_modifier = _map_lin(abs(state.theta_diff), state.theta_dd_modifier_cutoff, PI, 1.0, 4.0, 1.0)
	
	var theta_dd := (state.theta_diff * theta_diff_k - state.theta_d * theta_d_c) / state.theta_dd_modifier
	state.theta_d += theta_dd * delta
	
	if abs(state.theta_d) > theta_d_limit:
		state.theta_d = theta_d_limit * sign(state.theta_d)
	
	if body.velocity.length() < state.speed * low_speed_turn_threshold:
		state.turn_amplifier = low_speed_turn_multiplier
	
	state.nose_direction = state.nose_direction.rotated(state.theta_d * state.turn_amplifier * delta)
	
	if input.brake:
		velocity_angle_change_c_2 = brake_velocity_angle_change_c
	else:
		velocity_angle_change_c_2 = velocity_angle_change_c
	
	state.velocity_to_rotation_angle = body.velocity.angle_to(state.nose_direction)
	state.velocity_angle_change = -state.prev_velocity.angle_to(body.velocity)
	
	state.velocity_direction_dot = (
		state.velocity_angle_change * velocity_angle_change_c_2
		+ state.velocity_to_rotation_angle * velocity_to_rotation_angle_k * delta
	)
	
	_update_velocity_turn_mod(state)
	
	state.theta_d_turn_mod = _sample_theta_d_turn_curve(abs(state.theta_d) / theta_d_limit)
	
	body.velocity = body.velocity.rotated(
		state.velocity_direction_dot
		* state.velocity_turn_mod
		* state.theta_d_turn_mod
		* delta
	)
	body.rotation = state.nose_direction.angle() + PI / 2.0


func _update_velocity_turn_mod(state: MovementState) -> void:
	if state.v_parallel_length < 0.0:
		state.velocity_turn_mod = reverse_velocity_turn_mod
	else:
		state.velocity_turn_mod = forward_velocity_turn_mod


func _update_speed_limit(state: MovementState, input: MovementInput, delta: float) -> void:
	
	if state.v_parallel_length != 0.0 and state.v_perpendicular.length() != 0.0:
		state.speed_ratio = abs(state.v_perpendicular.length() / state.v_parallel_length)
		
		if state.speed_ratio > sideways_speed_ratio_limit:
			state.speed = _float_move_toward(
				state.speed,
				state.max_speed - sideways_speed_penalty,
				speed_decrease_rate * 1.8,
				delta
			)
	
	if input.has_direction and not input.brake and state.speed_ratio < 1.0:
		state.speed = _float_move_toward(state.speed, state.max_speed, speed_increase_rate, delta)
	
	if input.brake:
		state.speed = _float_move_toward(state.speed, brake_speed_limit, speed_decrease_rate, delta)
	else:
		state.speed += speed_decrease_rate * 0.01
	
	if state.speed > state.max_speed:
		state.speed = state.max_speed
	elif state.speed < state.min_speed:
		state.speed = state.min_speed


func _get_perpendicular_acceleration(state: MovementState, input: MovementInput) -> float:
	var cap := state.speed
	
	if state.v_parallel_length >= cap or input.brake:
		return 0.0
	
	var t := inverse_lerp(-state.speed, cap, state.v_parallel_length)
	var mod := state.speed * perpendicular_acceleration_scale
	
	return -t * mod + mod


func _get_acceleration(
	body: CharacterBody2D,
	state: MovementState,
	input: MovementInput
) -> float:
	
	if not input.has_direction and not input.brake:
		var current_speed := body.velocity.length()
		if current_speed == 0.0:
			return 800.0
		
		if current_speed > state.max_max_speed * 0.8:
			return 500.0
		elif current_speed > state.max_max_speed * 0.5:
			return 600.0
		elif current_speed > state.max_max_speed * 0.2:
			return 1000.0
		else:
			return 200.0
			
	elif input.brake:
		return brake_acceleration
	
	var t := inverse_lerp(state.max_speed, -state.max_speed, state.v_parallel_length)
	var acc_mod := state.max_speed * 1.1
	return (t + 1.0) * acc_mod


func _update_max_speed(state: MovementState, input: MovementInput) -> void:
	if input.speed_change_dir == 0:
		return
	elif input.speed_change_dir > 0:
		state.max_speed = _float_move_toward(state.max_speed, state.max_max_speed, 100.0, 1.0)
	elif input.speed_change_dir < 0:
		state.max_speed = _float_move_toward(state.max_speed, state.min_speed, 200.0, 1.0)


func _sample_theta_d_turn_curve(t: float) -> float:
	if theta_d_turn_curve == null:
		return 1.0
	
	return theta_d_turn_curve.sample(t)


func _float_move_toward(input_val: float, objective_val: float, max_move: float, delta: float) -> float:
	var output := input_val
	
	if output == objective_val:
		return output
	
	if input_val < objective_val:
		output += max_move * delta
		if output > objective_val:
			return objective_val
		return output
	
	output -= max_move * delta
	if output < objective_val:
		return objective_val
	return output


func _map_lin(
	x: float,
	in_low: float,
	in_high: float,
	out_low: float,
	out_high: float,
	power: float
) -> float:
	var t := inverse_lerp(in_low, in_high, x)
	
	if power != 1.0:
		t = pow(t, power)
	
	return out_low - (out_low - out_high) * t
