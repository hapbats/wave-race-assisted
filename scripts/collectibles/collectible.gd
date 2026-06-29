extends Area2D

@onready var collision = $CollisionShape2D


func _on_body_entered(body: Node2D) -> void:
	if collision.disabled:
		return

	if body.is_in_group("player"):
		visible = false
		collision.disabled = true
		
		await get_tree().create_timer(1.8).timeout
		
		visible = true
		collision.disabled = false
