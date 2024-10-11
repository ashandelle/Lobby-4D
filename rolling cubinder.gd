extends MeshInstance4D

var velocity = 1.0

func _process(delta):
	position.x += velocity * delta
	rotation.position.z -= velocity * delta * PI * 0.5
