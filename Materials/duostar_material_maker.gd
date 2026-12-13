extends MeshInstance4D

func _ready():
	var mat := WireMaterial4D.new()
	mat.albedo_source = WireMaterial4D.WIRE_COLOR_SOURCE_PER_EDGE_ONLY
	
	var edges := mesh.get_edge_indices()
	var vertices := mesh.get_vertices()
	for i in range(0, edges.size(), 2):
		var vertex_a = vertices[edges[i]]
		var vertex_b = vertices[edges[i + 1]]
		var average_x = (vertex_a.x + vertex_b.x) * 0.5
		
		var color = lerp(Color.GOLD, Color.FLORAL_WHITE, average_x * 0.5 + 0.5)
		
		mat.append_albedo_color(color)
	
	ResourceSaver.save(mat, "res://Materials/Duostar Material.tres")
	
	material_override = mat
