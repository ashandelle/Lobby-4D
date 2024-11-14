extends MeshInstance4D

func _ready():
	var room := ArrayWireMesh4D.new()
	
	Model.create_cube(room)
	Model.scale_last(room, 8, Vector4(8.0, 3.0, 6.0, 0.0))
	
	# X
	Model.specific_subdivide(room, 2, 16)
	Model.specific_subdivide(room, 4, 16)
	Model.specific_subdivide(room, 6, 16)
	Model.specific_subdivide(room, 7, 16)
	# Y
	Model.specific_subdivide(room, 1, 6)
	Model.specific_subdivide(room, 3, 6)
	Model.specific_subdivide(room, 9, 6)
	Model.specific_subdivide(room, 10, 6)
	# Z
	Model.specific_subdivide(room, 0, 12)
	Model.specific_subdivide(room, 5, 12)
	Model.specific_subdivide(room, 8, 12)
	Model.specific_subdivide(room, 11, 12)
	
	Model.extrude(room, 0.1)
	Model.move_model(room, Vector4.KATA * 0.05)
	
	mesh = room
