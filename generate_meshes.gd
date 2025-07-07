extends Node

func _ready():
	for i in 7:
		var mesh := ArrayWireMesh4D.new()
		
		Model.create_polygon(mesh, i + 3)
		
		Model.save(mesh, "Polygon" + str(i + 3))
