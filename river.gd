extends MeshInstance4D

@export var river_gen_seed := 0

func _ready():
	seed(river_gen_seed)
	
	var direction = Vector4.FORWARD
	var angle_turning = PI * 0.125 * 0.75
	var quality = 48
	
	var river = ArrayWireMesh4D.new()
	Model.create_polygon(river, quality, 1.0, Vector4.RIGHT, Vector4.ANA, Vector4.ZERO, true)
	for i in 50:
		Model.extrude_last_free(river, quality + 1, direction * 5.0)
		
		match randi_range(0, 1):
			0:
				var transform_update = Basis4D.from_zw(angle_turning)
				Model.rotate_last_local(river, quality + 1, transform_update)
				direction *= transform_update
			1:
				var transform_update = Basis4D.from_zx(angle_turning)
				Model.rotate_last_local(river, quality + 1, transform_update)
				direction *= transform_update
		
		match i:
			0:
				Model.scale_last(river, quality + 1, Vector4.ONE * 2.0)
			1:
				Model.scale_last(river, quality + 1, Vector4.ONE * 1.5)
			48:
				Model.scale_last(river, quality + 1, Vector4.ONE * 0.6667)
			49:
				Model.scale_last(river, quality + 1, Vector4.ONE * 0.5)
	
	Model.save(river, "River" + str(river_gen_seed))
	
	mesh = river
