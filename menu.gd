extends Node4D

func _on_start_button_down():
	get_tree().change_scene_to_file("res://world.tscn")

func _on_tutorial_button_down():
	get_tree().change_scene_to_file("res://tutorial.tscn")
