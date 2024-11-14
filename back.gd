extends MeshInstance4D

func _ready():
	material_override = WireMaterial4D.new()
	material_override.albedo_color = Color.BLACK

func _process(delta):
	var camera := RenderingServer4D.get_current_camera(get_viewport())
	if camera:
		material_override.line_thickness = 400.0 * (camera.focal_length_4d / camera.global_position.distance_to(global_position))
