class_name DebugOverlay
extends Control

@onready var speed_label: Label = $SpeedLabel
@onready var speed_ratio_label: Label = $SpeedRatioLabel
@onready var theta_d_label : Label = $ThetaDLabel
@onready var controller_slot_label: Label = $ControllerSlotLabel

var velocity_vector: Vector2 = Vector2.ZERO
var rotating_vector: Vector2 = Vector2.RIGHT
var vector_3 :  Vector2 = Vector2.LEFT
var vector_6 : Vector2 = Vector2.UP
var vector_7 : Vector2 = Vector2.UP
var vector_8 : Vector2 = Vector2.UP
var vector_9 : Vector2 = Vector2.UP

var origin := Vector2(100, 110)
var origin_2 := Vector2(290, 110)
var origin_3 := Vector2(50, 740)

var vector_6_scale := 350
var max_expected_speed := 4000.0

var velocity_scale := 0.026
var rotating_scale := 70.0
var vector_3_scale := 70.0

var v_parallel : Vector2 = Vector2.ZERO
var v_perpendicular : Vector2 = Vector2.ZERO

var speed_adjust_const :float = 250
var theta_d_value : float = 0


func set_controller_slot(slot_number: int, _controller_name: String) -> void:
	if controller_slot_label == null:
		controller_slot_label = get_node_or_null("ControllerSlotLabel") as Label
	if controller_slot_label == null:
		return
	
	controller_slot_label.text = "controller:\n%d" % slot_number

func _update_speed_label():
	var speed = velocity_vector.length()
	var speed_label_adjusted = speed / max_expected_speed * speed_adjust_const
	$SpeedLabel.text = "speed:\n%.f" % speed_label_adjusted

	
	var v_para = v_parallel.length() / speed_adjust_const
	var v_perp = v_perpendicular.length() / speed_adjust_const
	

	if vector_3.length() > 0:
		$SpeedRatioLabel.text = "%.f,  %.f" % [v_para, v_perp]
	else:
		$SpeedRatioLabel.text = "%.f,  %.f" % [0, 0]


func update_theta_d_label(theta_d, pos):
	
	if abs(theta_d) > theta_d_value:
		theta_d_value = abs(theta_d)
	
	$ThetaDLabel.text = "%.f, %.f\n%.2f" % [pos.x, pos.y, abs(theta_d)]
	


func set_debug_vectors(new_velocity: Vector2, new_rotating: Vector2, input_direction: Vector2, dynamic_max_speed: float, max_speed: float, max_max_speed: float) -> void:
	
	velocity_vector = new_velocity
	rotating_vector = new_rotating
	vector_3 = input_direction
	
	vector_6 = Vector2.UP * dynamic_max_speed / max_expected_speed * vector_6_scale
	vector_7 = Vector2.UP * new_velocity.length() / max_expected_speed * vector_6_scale
	vector_8 = Vector2.UP * max_speed / max_expected_speed * vector_6_scale
	vector_9 = Vector2.UP * max_max_speed / max_expected_speed * vector_6_scale
	
	if vector_3.length() != 0:
			
		v_parallel = velocity_vector.dot(vector_3) * Vector2.UP
		v_perpendicular = velocity_vector.dot(vector_3.rotated(PI/2)) * Vector2.LEFT
	else:
		v_parallel = Vector2.ZERO
		v_perpendicular = Vector2.ZERO
	
	
	
	queue_redraw()
	
	_update_speed_label()





func _draw() -> void:
	# small cross at the shared origin
	draw_line(origin + Vector2.LEFT * 6, origin + Vector2.RIGHT * 6, Color.WHITE, 1.0)
	draw_line(origin + Vector2.UP * 6, origin + Vector2.DOWN * 6, Color.WHITE, 1.0)

	draw_line(origin_2 + Vector2.LEFT * 6, origin_2 + Vector2.RIGHT * 6, Color.WHITE, 1.0)
	draw_line(origin_2 + Vector2.UP * 6, origin_2 + Vector2.DOWN * 6, Color.WHITE, 1.0)

	draw_line(origin_3 + Vector2.LEFT * 26, origin_3 + Vector2.RIGHT * 8, Color.WHITE, 2.0)
	#draw_line(origin_3 + Vector2.UP * 6, origin_3 + Vector2.DOWN * 6, Color.WHITE, 1.0)


	# velocity vector
	draw_line(
		origin,
		origin + velocity_vector * velocity_scale,
		Color.GREEN,
		1.0
	)

	# rotating vector. the one velocity follows, and the one that follows input direction
	draw_line(
		origin,
		origin + rotating_vector * rotating_scale,
		Color.RED,
		1.0
	)
	
	# input direction
	draw_line(
		origin,
		origin + vector_3 * vector_3_scale,
		Color.YELLOW,
		1.0
	)
	
	draw_line(
		origin_2,
		origin_2 + v_parallel * velocity_scale * 0.6,
		Color.GREEN,
		1.0
	)
	
	draw_line(
		origin_2,
		origin_2 + v_perpendicular * velocity_scale * 0.6,
		Color.GREEN,
		1.0
	)
	
	
	draw_line(
		origin_3 + Vector2(-4, 0),
		origin_3  + Vector2(-4, 0) + vector_6,
		Color.GRAY,
		4.0
	)
	
	draw_line(
		origin_3 + Vector2(4, 0),
		origin_3  + Vector2(4, 0) + vector_7,
		Color.GRAY,
		4.0
	)
	
	
	draw_line(
		origin_3 + Vector2(-12, 0),
		origin_3  + Vector2(-12, 0) + vector_8,
		Color.GRAY,
		4.0
	)
	
	draw_line(
		origin_3 + Vector2(-20, 0),
		origin_3  + Vector2(-20, 0) + vector_9,
		Color.GRAY,
		4.0
	)
	
	
