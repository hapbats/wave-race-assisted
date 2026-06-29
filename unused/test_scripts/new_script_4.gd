@tool
extends EditorScript

@export var curve : Curve

func _run():
	print('')
	print(curve.sample(0.5))
	
	
