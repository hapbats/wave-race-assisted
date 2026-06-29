extends Node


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
