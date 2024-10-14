extends MeshInstance4D

func _process(delta):
	basis = Basis4D.from_xy(delta * -0.1) * basis
	basis = Basis4D.from_zw(delta * -0.3) * basis
