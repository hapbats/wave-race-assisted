extends Node

#@onready var player_camera : Camera2D = $WaveRacer10/RacerCamera
@onready var level_camera : Camera2D = $Camera2D
@onready var player: CharacterBody2D = $WaveRacer10
@onready var ripple_mat: ShaderMaterial = $RippleLayer/RippleRect.material


func _ready() -> void:
	level_camera.make_current()


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_tree().quit()
	
	
func _process(_delta: float) -> void:
	#var f:float = 0.894
	var screen_pos := player.get_global_transform_with_canvas().origin
	ripple_mat.set_shader_parameter("player_pos", screen_pos)
	
	if "velocity" in player:
		ripple_mat.set_shader_parameter("player_velocity", player.velocity)
	
	
	if Input.is_action_just_pressed("camera_follow"):
		level_camera.position = player.position
