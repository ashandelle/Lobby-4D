extends MeshInstance4D

@export var led_on_material: WireMaterial4D
@export var led_off_material: WireMaterial4D

var time_until_toggle := 1.0

var on := false

var disabled := false :
	set(value):
		disabled = value
		if value:
			material_override = led_off_material

func _ready():
	randomize()

func _process(delta):
	if !disabled:
		time_until_toggle -= delta
		if time_until_toggle <= 0.0:
			on = !on
			material_override = led_on_material if on else led_off_material
			time_until_toggle = randf_range(1.0/6.0, 4.0/6.0)
