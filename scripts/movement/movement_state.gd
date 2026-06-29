class_name MovementState
extends RefCounted

var nose_direction: Vector2 = Vector2.RIGHT
var prev_nose_direction: Vector2 = Vector2.RIGHT
var theta_d: float = 0.0

var v_parallel_length: float = 0.0
var v_perpendicular: Vector2 = Vector2.ZERO

var prev_velocity: Vector2 = Vector2.ZERO
var toward_velocity: Vector2 = Vector2.ZERO

var speed: float = 1000.0
var max_speed: float = 2500.0
var min_speed: float = 20.0
var max_max_speed: float = 4000.0

var collision_timer: float = 0.0
var collision_normal: Vector2 = Vector2.ZERO

var theta_diff: float = 0.0

var linear_acceleration: float = 0.0
var perpendicular_acceleration: float = 0.0

var velocity_turn_mod: float = 1.0
var theta_d_turn_mod: float = 1.0

var speed_ratio: float = 0.0

var velocity_to_rotation_angle: float = 0.0
var velocity_direction_dot: float = 0.0
var velocity_angle_change: float = 0.0

var turn_amplifier: float = 1.0
var theta_dd_modifier: float = 1.0
var theta_dd_modifier_cutoff: float = PI / 6.0
