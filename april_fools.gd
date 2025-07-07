extends Node4D

func _ready():
	var date := Time.get_date_dict_from_system()
	
	if date["day"] == 1 and date["month"] == 4:
		rotation.size.y = TAU / 4.0
		$Pedestal5/Dodecahedron.set_script(null)
