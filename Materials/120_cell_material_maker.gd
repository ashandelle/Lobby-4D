extends MeshInstance4D

func _ready():
	var mat := WireMaterial4D.new()
	mat.albedo_source = WireMaterial4D.WIRE_COLOR_SOURCE_PER_EDGE_ONLY
	
	var edges := mesh.get_edge_indices()
	var vertices := mesh.get_vertices()
	for i in range(0, edges.size(), 2):
		var vertex_a = vertices[edges[i]]
		var vertex_b = vertices[edges[i + 1]]
		var average_y = (vertex_a.y + vertex_b.y) * 0.5
		
		var color = Color(average_y * 0.5 + 0.5, 0.0, 1.0)
		
		mat.append_albedo_color(color)
	
	ResourceSaver.save(mat, "res://Materials/120 Cell Material.tres")
	
	material_override = mat
