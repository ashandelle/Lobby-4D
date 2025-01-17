extends Node4D

func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	$Camera4D.make_current()

func _on_start_button_down():
	get_tree().change_scene_to_file("res://world.tscn")

func _on_tutorial_button_down():
	get_tree().change_scene_to_file("res://tutorial.tscn")
