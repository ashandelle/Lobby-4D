extends Node4D

var time := 0.0

func _process(delta):
	time += delta
	
	basis.y.x = (sin((time * 0.5) + (position.x * 0.1)) * 0.15) + (sin((time * 2.718919295) + (position.x * 0.05)) * 0.02)
