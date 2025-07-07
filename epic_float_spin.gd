extends MeshInstance4D

var random_offset := 0.0

@export var default_height := 1.0

func _ready():
	randomize()
	random_offset = randf()

func _process(delta):
	position.y = default_height + (sin(Time.get_ticks_msec() / 500.0 + (random_offset * TAU)) / 16.0)
	
	basis *= Basis4D.from_xy(delta)
	basis *= Basis4D.from_zw(delta)
