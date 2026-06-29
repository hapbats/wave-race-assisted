extends Camera2D


@export var target : WaveRacer

var offset_target : Vector2 = Vector2.ZERO

var start_zoom : Vector2 = 0.17 * Vector2.ONE

var follow : bool = false

var camera_fixed_position : Vector2

func _ready() -> void:
	camera_fixed_position = target.position
	zoom = start_zoom


func _process(delta: float) -> void:
	
	if Input.is_action_just_pressed("zoom_in"):
		zoom += Vector2.ONE * .02
		
	if Input.is_action_just_pressed("zoom_out"):
		zoom -= Vector2.ONE * .02
		
		
	if Input.is_action_just_pressed("camera_follow"):
		if follow:
			follow = false
			camera_fixed_position =  target.position + offset
		else:
			follow = true
		
	if follow:
		if target.velocity.length() == 0:
			pass
		else:
			offset_target = target.velocity.normalized() * 400
			
		offset = offset.move_toward(offset_target, delta * 300)
	else:
		offset = -target.position + camera_fixed_position
