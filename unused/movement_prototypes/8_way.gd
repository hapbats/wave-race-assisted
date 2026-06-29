#class_name WaveRacer
extends CharacterBody2D

@onready var debug_overlay = $"../DebugLayer/DebugOverlay"

var screen_size = Vector2(1920, 1080)

var collectible_score : int = 0

var rotating_dir : Vector2 = Vector2.RIGHT
var prev_rotating_dir : Vector2 = Vector2.RIGHT
var theta_d : float = 0.0                         # rad / s

var nose_dir : Vector2 = Vector2.RIGHT

var v_parallel_length : float = 0
var v_perpendicular : Vector2 = Vector2.ZERO

var print_timer : Timer
var brake_timer = 0.0

var prev_velocity : Vector2 = Vector2.ZERO
var toward_velocity : Vector2 = Vector2.ZERO

var speed : float = 1000.0
var max_speed : float = 2500
var min_speed : float = 20

var max_max_speed : float = 4000

var input_direction : Vector2 = Vector2.ZERO
var is_input := input_direction.length() != 0.0

var is_brake : bool = false
var brake_mod : float = 0

var speed_increase_rate : float = 1200
var speed_decrease_rate : float = 1250

var speed_increase_rate_cap : float = 55
var speed_decrease_rate_cap : float = 150

var speed_update_timer_max : float = 0.1
var speed_update_timer: float = 0

var speed_before : float = 0
var speed_after : float = 0

var speed_change_dir : float = 0

var collision_timer : float = 0
var collision_normal : Vector2 = Vector2.ZERO

var theta_diff : float = 0

var linear_acceleration : float = 0
var perpendicular_acceleration : float = 0
	
var velocity_turn_mod : float = 1
var theta_d_turn_mod : float = 1
	
var theta_d_limit : float = 5

func get_input():
	
	input_direction = Input.get_vector("left", "right", "up", "down")
	is_input = input_direction.length() != 0.0
	
	is_brake = Input.is_action_pressed("button_1")
	
	speed_change_dir = 0
	if Input.is_action_just_pressed("speed_up"):
		speed_change_dir += 1 
	if Input.is_action_just_pressed("speed_down"):
		speed_change_dir -= 1 
	
	
func _ready():
	
	print_timer = Timer.new()
	print_timer.wait_time = 1.0
	print_timer.one_shot = false
	print_timer.autostart = true
	add_child(print_timer)

	print_timer.timeout.connect(_on_print_timer_timeout)
	
	
func _on_print_timer_timeout():
	#speed -= 50
	#print(velocity.normalized())
	#print(input_direction)
	#print(rotating_dir)
	#print(theta_d)
	#print(steering_direction)
	#print(speed_after)
	#print('')
	pass
	
	
func _process(_delta: float) -> void:

		#position.x = 0
	#if position.x < 0:
		#position.x = screen_size.x
	#if position.y > screen_size.y:
		#position.y = 0
	#if position.y < 0:
		#position.y = screen_size.y
		
	pass
		
	
func _physics_process(delta):
	
	get_input()
	
	if collision_timer > 0:
		collision_timer -= delta
		input_direction = collision_normal
	
	
	update_speed_limit(delta)
	update_max_speed(delta)
	
	
	v_parallel_length = velocity.dot(input_direction)
	v_perpendicular = velocity - v_parallel_length * input_direction
	
	
	linear_acceleration = get_acceleration(v_parallel_length)
	
	perpendicular_acceleration = get_perpendicular_acceleration(v_parallel_length)
	
	
	if is_input:
		if not is_brake:
			toward_velocity = (input_direction * speed + v_perpendicular * perpendicular_acceleration).limit_length(speed)
		else:
			toward_velocity = (input_direction * speed + v_perpendicular * perpendicular_acceleration).limit_length(1000)
	else:
		toward_velocity = Vector2.ZERO
		
		
	if is_brake:
		linear_acceleration *= 3.0
	
	
	update_rotating_v(delta)
	
	
	var v_change = linear_acceleration * delta
	
	prev_velocity = velocity
	
	velocity = velocity.move_toward(toward_velocity, v_change)
	
	
	move_and_slide()
	
	
	if get_slide_collision_count():
		
		var collision = get_slide_collision(0)
	
		print("\nPosition: ", collision.get_position())
		print("Normal: ", collision.get_normal())
		print("Remainder: ", collision.get_remainder())
		print("Travel: ", collision.get_travel())
		#print("Collider Shape: ", collision.get_collider_shape())
		
		#print("Collider: ", collision.collider)
		#print("Collider ID: ", collision.collider_id)
		#print("Collider Shape Index: ", collision.collider_shape_index)
		#print("Local Shape: ", collision.get_local_shape())
		#print("Local Shape Index: ", collision.local_shape_index)
		
		deal_with_collision(collision, delta)
		collision_timer = 0.15
		
	debug_overlay.set_debug_vectors(velocity, rotating_dir, input_direction, speed, max_speed, max_max_speed)
	debug_overlay.update_theta_d_label(theta_d, position)
		
		
		
func deal_with_collision(collision, _delta):
	
	var normal = collision.get_normal()
	
	collision_normal = normal
	
	var v_collision_change = - normal * velocity.dot(normal) * 1.0
	if v_collision_change.length() == 0:
		position += normal * 2
	else:
		velocity += v_collision_change
	
	
func update_rotating_v(delta):
	
	var k = 258
	var k_2 = 400
	var c = 2.4
	
	var theta_dd_modifier : float = 1
	var theta_dd_modifier_cutoff : float = PI/6
	
	var v_dir_diff
	var v_dir_d
	var turn_amplifier: float = 1
	
	prev_rotating_dir = rotating_dir
	
	if velocity.length() < speed *.05:
		rotating_dir = Vector2.RIGHT
		rotating_dir = rotating_dir.rotated(rotating_dir.angle_to(velocity))
		
	else:
		if is_input:
			theta_diff = rotating_dir.angle_to(input_direction)
		else:
			theta_diff = 0
			
		update_toward_velocity()
			
		k = map_lin(abs(theta_diff), 0, PI, 40, 125, 0.8)
		c = map_lin(abs(theta_d), 0, PI, 2.9, 7, 1)
		
			
		if abs(theta_diff) < theta_dd_modifier_cutoff:
			theta_dd_modifier = 1
		else:
			theta_dd_modifier = map_lin(abs(theta_diff), theta_dd_modifier_cutoff, PI, 1, 4, 1)
			
		var theta_dd = (theta_diff * k - theta_d * c) / theta_dd_modifier
		
		theta_d += theta_dd * delta
		
		if abs(theta_d) > theta_d_limit:
			theta_d = theta_d_limit * sign(theta_d)
		
		if velocity.length() < speed / 6:
			turn_amplifier = 4
		
		rotating_dir = rotating_dir.rotated(theta_d * turn_amplifier * delta)
		
		var c_2
		
		if is_brake:
			c_2 = 2
		else:
			c_2 = 50.6
			
		v_dir_diff = velocity.angle_to(rotating_dir)
		v_dir_d = -prev_velocity.angle_to(velocity) * c_2 + v_dir_diff * k_2 * delta
		
		update_velocity_turn_mod()
		update_theta_d_turn_mod()
		
		velocity = velocity.rotated(v_dir_d * velocity_turn_mod * theta_d_turn_mod * delta)
		
		rotation = rotating_dir.angle() + PI /2
	
	
func update_theta_d_turn_mod():
	var in_vals = [0, PI/2, PI]
	var out_vals = [1, .4, .5]
	var p_vals = [1, 1.2]
	theta_d_turn_mod =  map_interpolate(abs(theta_d), in_vals, out_vals, p_vals)

	
	
func update_velocity_turn_mod():
	if v_parallel_length < 0:
		velocity_turn_mod = 0.45
	else:
		velocity_turn_mod = 1.7
	
	
func update_toward_velocity():
	var atd = abs(theta_diff)
	
	if atd > PI / 6:
		
		
		pass
		
		
	pass
	
	
func update_speed_limit(delta):
	
	var speed_ratio : float = 0
	
	if v_parallel_length != 0 and v_perpendicular.length() != 0:
		speed_ratio = abs(v_perpendicular.length() / v_parallel_length)
		
		if speed_ratio > 1.55:
			
			speed_before = speed
			speed = float_move_toward(speed, max_speed-900, speed_decrease_rate*1.8, delta)
			speed_after  = speed
	
	if is_input and not is_brake and speed_ratio < 1:
		speed = float_move_toward(speed, max_speed, speed_increase_rate, delta)
		
	if is_brake:
		speed = float_move_toward(speed, 1000, speed_decrease_rate, delta)
	else:
		speed += speed_decrease_rate * .01
		
	
	if speed > max_speed:
		speed = max_speed
		
	elif speed < min_speed:
		speed = min_speed
		
		
func float_move_toward(input_val, objective_val, max_move, delta):
#	function to move a float towards a value without passing it
	var output = input_val
	
	if output == objective_val:
		return output
		
	if input_val < objective_val:
		output += max_move * delta
		if output > objective_val:
			return objective_val
		else:
			return output
	else:
		output -= max_move * delta
		if output < objective_val:
			return objective_val
		else:
			return output
	
	
func map_lin(x, in_low, in_high, out_low, out_high, power):
	
	var t = inverse_lerp(in_low, in_high, x)
	
	if power != 1:
		t = pow(t, power)
	
	return out_low - (out_low - out_high) * t
	
	
func map_interpolate(x: float, v, o, p) -> float:
	var t = 0.0
	if x <= v[0]:
		#print(x, ' ', v[0])
		t = map_lin(x, v[0], v[1], o[0], o[1], p[0])
	elif x >= v[-1]:
		#print(v[-1], ' ', x)
		t = map_lin(x, v[-2], v[-1], o[-2], o[-1], p[-1])
	else:
		for i in range(v.size()-1):
			
			if x >= v[i] and x <= v[i+1]:
				#print(v[i], ' ', x, ' ', v[i+1])
				t = map_lin(x, v[i], v[i+1], o[i], o[i+1], p[i])
			
	return t
	
	
#func adjust_brake(delta):
	#
	#if Input.is_action_pressed("button_1"):
		#brake_timer += delta
	#else:
		#brake_timer = 0
		#return 0
		
		
func get_perpendicular_acceleration(x):
	var cap = speed * 1
	
	if x >= cap or is_brake:
		return 0
	
	var t := inverse_lerp(-speed, cap, x)
	var mod = speed * .0022
	
	return -t * mod + mod
	
	
func get_acceleration(parallel_length):

	if not is_input and not is_brake:
		var v = velocity.length()
		if v == 0:
			return 800

		if v > max_max_speed * .8:
			return 500
		elif v > max_max_speed * .5:
			return 600
		elif v > max_max_speed * .2:
			return 1000
		else:
			return 200
	elif is_brake:
		return 2300
		
	var t := inverse_lerp(max_speed, -max_speed, parallel_length)
	var acc_mod = max_speed * 1.1
	return (t + 1) * acc_mod
		
	
func update_max_speed(_delta):
	
	if speed_change_dir == 0:
		pass
	elif speed_change_dir > 0:
		max_speed = float_move_toward(max_speed, max_max_speed, 100, 1)
	elif speed_change_dir < 0:
		max_speed = float_move_toward(max_speed, min_speed, 200, 1)
	
	
func _on_nose_collision_body_entered(body: Node2D) -> void:
	#print('body entered')
	print(body)
	pass # Replace with function body.
