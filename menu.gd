extends Node4D

func _ready():
	$Camera4D.make_current()

func _on_start_button_down():
	get_tree().change_scene_to_file("res://world.tscn")

func _on_tutorial_button_down():
	get_tree().change_scene_to_file("res://tutorial.tscn")

func _on_exit_button_down():
	get_tree().quit()

func _process(delta):
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_MAXIMIZED:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
	if Input.is_action_just_pressed("fullscreen"):
		if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
