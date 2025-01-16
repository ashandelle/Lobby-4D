extends AnimationPlayer

var timer := 4.0

func _ready():
	randomize()
	timer = randf_range(0.0, 5.0)

func _process(delta):
	timer -= delta
	if timer <= 0.0:
		timer = randf_range(3.0, 5.0)
		play("blink")
