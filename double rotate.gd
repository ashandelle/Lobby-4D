extends MeshInstance4D

func _process(delta):
	basis *= Basis4D.from_xw(delta)
	basis *= Basis4D.from_yz(delta)
