extends CanvasLayer

@onready var chat_box: RichTextLabel = $ChatBox

@onready var recent: RichTextLabel = $Recent

@onready var chat_line: LineEdit = $ChatLine

var time_since_last_shown = 20.0

func show_chat_box():
	time_since_last_shown = 0.0

func _process(delta):
	time_since_last_shown += delta
	recent.modulate.a = clamp(-(time_since_last_shown - 5.0), 0.0, 1.0)
	if time_since_last_shown > 5.0:
		recent.text = ""
