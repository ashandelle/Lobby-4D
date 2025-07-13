extends Node

func _ready():
	var duoprism := ArrayWireMesh4D.new()
	
	Model.create_duoprism(duoprism, 3, 4, 1.0/sqrt(3.0), sqrt(2.0) / 2.0)
	Model.rotate_model(duoprism, "XY", TAU * 7.0 / 12.0)
	Model.rotate_model(duoprism, "ZW", TAU / 8.0)
	Model.scale_model_non_uniformally(duoprism, Vector4(1.0, 1.0 / (sqrt(3.0) / 2.0), 1.0, 1.0))
	
	Model.save(duoprism, "3-4 Duoprism In Tesseract")
