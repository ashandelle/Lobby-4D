extends MeshInstance4D

func _ready():
	var mat := WireMaterial4D.new()
	mat.albedo_source = WireMaterial4D.WIRE_COLOR_SOURCE_PER_EDGE_ONLY
	
	var edges := mesh.get_edge_indices()
	var vertices := mesh.get_vertices()
	for i in range(0, edges.size(), 2):
		var vertex_a = vertices[edges[i]]
		var vertex_b = vertices[edges[i + 1]]
		var average_distance = (vertex_a.length() + vertex_b.length()) * 0.5
		
		var color = Color.MAGENTA if average_distance == 1.0 else (Color.GREEN if average_distance == 0.5 else Color.WHITE)
		
		mat.append_albedo_color(color)
	
	ResourceSaver.save(mat, "res://Penteract Material.tres")
	
	material_override = mat
