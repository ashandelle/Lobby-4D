extends Node4D

func _ready():
	seed(3)
	for i in 60:
		var mesh: ArrayWireMesh4D = Model.create_tree()
		
		var tree := MeshInstance4D.new()
		var floor_position = Math.random_point_in_hollow_sphere(25.0, 15.0)
		tree.position = Vector4(floor_position.x, 0.0, floor_position.y, floor_position.z)
		tree.name = "Tree" + str(i+1)
		tree.mesh = mesh
		add_child(tree)
		
		var collider = AABT.new()
		collider.position = Vector4(floor_position.x, 1.5, floor_position.y, floor_position.z)
		collider.size = Vector4(0.5, 3.0, 0.5, 0.5)
		add_child(collider)
	
	#var proj := ArrayWireMesh4D.new()
	#
	#Model.create_tesseract(proj)
	#
	##Model.pyramid(proj, 0.0)
	##proj.vertices[16] = Vector4(0, 0, 2, 0)
	#proj = Model.project_model(proj, Vector4(0, 0, 2, 0))
	#
	#Model.save(proj, "Picture of Tesseract")
