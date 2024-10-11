extends Node4D

func _ready():
	var room_mesh = ArrayWireMesh4D.new()
	Model.create_tesseract(room_mesh, Vector4.ZERO, Vector4(4, 3, 5, 3))
	for i in 3:
		Model.subdivide_edges(room_mesh)
	$Room.mesh = room_mesh
