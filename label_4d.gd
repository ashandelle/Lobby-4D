class_name Label4D extends Node4D

@export_multiline var text := "abcdefghijklmnopqrstuvwxyz, 0123456789.!?()* t's :3 600-cell"

@onready var visual = $Mesh

@export var character_spacing := 0.75

@export var character_height := 0.1

@export var line_spacing := 1.5

## Max width the text can be in characters. Well actually, it does go above this and it will. The first space it finds that goes over this limit will make a return character.
@export var max_width := 35.0

func update_mesh():
	#if !is_instance_valid(visual):
		#print(name)
		#print(get_index())
		#print(get_parent().name)
	
	var mesh := ArrayWireMesh4D.new()
	var offset = Vector4.ZERO
	var max_offset = Vector4.ZERO
	
	for character in text:
		if character == ">":
			offset.y -= line_spacing
			offset.x = -character_spacing
		else:
			if character != " ":
				mesh.merge_with(load("res://TextCharacters/" + sanitize_character(character) + ".tres"), offset)
			else:
				if offset.x > max_width:
					offset.y -= line_spacing
					offset.x = -character_spacing
		
		offset.x += character_spacing
		if max_offset < offset:
			max_offset = offset
		max_offset.y = offset.y
	
	offset.x -= character_spacing
	max_offset.x -= character_spacing
	
	Model.move_model(mesh, max_offset * -0.5)
	
	visual.mesh = mesh
	visual.material_override = WireMaterial4D.new()
	visual.material_override.line_thickness = 2.0
	visual.material_override.albedo_color = Color(0.7, 0.7, 0.7, 1.0)
	visual.scale = Vector4.ONE * character_height

func _ready():
	update_mesh()

func sanitize_character(character: String) -> String:
	match character.to_lower():
		".":
			return "PERIOD"
		"(":
			return "OPEN_PAREN"
		")":
			return "CLOSE_PAREN"
		"?":
			return "QUESTION"
		"!":
			return "EXCLAMATION"
		"'":
			return "APOSTROPHE"
		":":
			return "COLON"
		",":
			return "COMMA"
		"-":
			return "DASH"
		"a", "b", "c", "d", "e", "f", "g", "h", "i", "j", "k", "l", "m", "n", "o", "p", "q", "r", "s", "t", "u", "v", "w", "x", "y", "z":
			return character.to_upper()
		"0":
			return "ZERO"
		"1":
			return "ONE"
		"2":
			return "TWO"
		"3":
			return "THREE"
		"4":
			return "FOUR"
		"5":
			return "FIVE"
		"6":
			return "SIX"
		"7":
			return "SEVEN"
		"8":
			return "EIGHT"
		"9":
			return "NINE"
		_:
			return "UNKNOWN"
