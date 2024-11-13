extends Node

func _ready():
	var icosphere = load("res://icosphere2.off")
	
	var spherinder: ArrayWireMesh4D = icosphere.duplicate(true)
	Model.extrude(spherinder, 2.0)
	Model.scale_model(spherinder, 0.5)
	Model.move_model(spherinder, Vector4.KATA * 0.5)
	Model.rotate_model(spherinder, "YW", PI * 0.5)
	spherinder.material = WireMaterial4D.new()
	spherinder.resource_name = "Spherinder"
	Model.save(spherinder, "Spherinder")
