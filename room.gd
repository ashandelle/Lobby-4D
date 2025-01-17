extends Node4D

func _ready():
	var room_mesh = ArrayWireMesh4D.new()
	Model.create_tesseract(room_mesh, Vector4.ZERO, Vector4(4, 3, 5, 3))
	for i in 3:
		Model.subdivide_edges(room_mesh)
	$Room.mesh = room_mesh
	
	#var choron_mesh = Model.create_24_cell()
	#Model.rotate_model(choron_mesh, "XY", deg_to_rad(45.0))
	#Model.rotate_model(choron_mesh, "ZW", deg_to_rad(45.0))
	#var image := Model.project_model(choron_mesh, Vector4(0, 0, 2, 0), Projection.IDENTITY, 1.0)
	#Model.save(image, "Picture of 24 Cell")
