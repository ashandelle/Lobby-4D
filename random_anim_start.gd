extends AnimationPlayer

var variance_timer := 0.0

func _ready():
	randomize()
	play("idle")
	advance(randf_range(0.0, current_animation_length))
	speed_scale = randf_range(0.75, 1.0) * 0.75

func _process(delta):
	variance_timer -= delta
	if variance_timer <= 0.0:
		variance_timer = 0.5
		speed_scale += randf_range(-0.1, 0.1)
		speed_scale = clamp(speed_scale, 0.75, 1.0) * 0.75
