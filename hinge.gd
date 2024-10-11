extends Node4D

var open = false

func _process(delta):
	if Input.is_action_just_pressed("ui_down"):
		toggle_door.rpc()
		open = !open
	
	if open:
		rotation.position.y = lerp(global_rotation.position.y, PI * 0.5, 0.05)
	else:
		rotation.position.y = lerp(global_rotation.position.y, 0.0, 0.05)

@rpc("any_peer", "call_remote", "reliable")
func toggle_door():
	open = !open
