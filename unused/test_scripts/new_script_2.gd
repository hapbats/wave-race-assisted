@tool
extends EditorScript

func _run():
	print('')
	
	var a := Vector2(1, 0).normalized()
	var b := Vector2(1, -1).normalized()
	
	var ab_angle = a.angle_to(b) / PI
	
	print('a to b: ', ab_angle)
	vector_angles(a, b)
	vector_angles(a, b.rotated(.15*PI))

func vector_angles(v, u):
	
	var angle = v.angle_to(u) / PI
	print('\nangle: ', angle)
	
	if sign(angle) < 0:
		print('from v to u is counterclockwise ', abs(angle), ' * PI')
		
	elif sign(angle) > 0:
		print('from v to u is clockwise ', abs(angle), ' * PI')
	
	
	
	
	
	
	
