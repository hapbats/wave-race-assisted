@tool
extends EditorScript

func _run():
	print('')
	var B: Array[float]
	var A: Array[float] = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
	var c
	for i in A:
		B.append(i/10)
		
	print(B)
	
	for i in B:
		c = map_lin(i, 1, 0, 0, 100, 1.4)
		print('in: ', i, '  out: ', c)



func map_lin(x, in_low, in_high, out_low, out_high, power):
	
	var t = inverse_lerp(in_low, in_high, x)
	t = pow(t, power)
	return out_low - (out_low - out_high) * t



func vector_angles(v, u):
	
	var angle = v.angle_to(u) / PI
	print('\nangle: ', angle)
	if sign(angle) < 0:
		print('from v to u is counterclockwise ', abs(angle), ' * PI')
		
	elif sign(angle) > 0:
		print('from v to u is clockwise ', abs(angle), ' * PI')
	
	
	
	
