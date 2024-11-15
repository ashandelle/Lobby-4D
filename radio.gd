extends Node4D

@onready var sound_player = $Audio

@export var song: AudioStream

func _ready():
	sound_player.stream = song

func _process(delta):
	var current_camera := RenderingServer4D.get_current_camera(get_viewport())
	if current_camera:
		if !sound_player.playing:
			sound_player.play()
		
		var distance = current_camera.global_position.distance_to(global_position)
		sound_player.volume_db = -(distance * distance * distance)
