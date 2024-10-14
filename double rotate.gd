extends MeshInstance4D

func _process(delta):
	basis *= Basis4D.from_xw(delta * 0.5)
	basis *= Basis4D.from_yz(delta * 0.6)
