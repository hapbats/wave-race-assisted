@tool
extends EditorScript

func _run():
	print('')
	
	
	var v = [-2, 3, 5, 8]
	var o = [3, 6, -5, 2]
	
	for i in range(-4, 10, 1):
		
		print(i+0.1, '  output:  ', map_interpolate(i+0.1, v, o))
	
	
func map_lin(x, in_low, in_high, out_low, out_high):
	var t = inverse_lerp(in_low, in_high, x)
	
	return out_low - (out_low - out_high) * t
	
	
func map_interpolate(x: float, v, o) -> float:
	var t = 0.0
	if x <= v[0]:
		#print(x, ' ', v[0])
		t = map_lin(x, v[0], v[1], o[0], o[1])
	elif x >= v[-1]:
		#print(v[-1], ' ', x)
		t = map_lin(x, v[-2], v[-1], o[-2], o[-1])
	else:
		for i in range(v.size()-1):
			
			if x >= v[i] and x <= v[i+1]:
				#print(v[i], ' ', x, ' ', v[i+1])
				t = map_lin(x, v[i], v[i+1], o[i], o[i+1])
			
	return t
	
	
	
