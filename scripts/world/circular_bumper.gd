extends StaticBody2D

@onready var c_shape : CollisionShape2D = $CShape
var outer_radius : float

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	outer_radius = c_shape.shape.radius
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _draw() -> void:
	draw_circle(Vector2.ZERO, 40.0, Color.BLUE)
	draw_arc(Vector2.ZERO, outer_radius-10, 0, TAU, 64, Color.AQUAMARINE, 20.0)
