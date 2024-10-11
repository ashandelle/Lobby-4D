extends Node4D

@export var text := ""

@onready var visual = $Mesh

func update_mesh():
	var mesh := ArrayWireMesh4D.new()
	var offset = Vector4.ZERO
	
	for char in text:
		mesh.merge_with(load("res://TextCharacters/" + sanitize_character(char) + ".tres"), offset)
		
		offset.x += 1.0
	
	Model.move_model(mesh, offset * 0.5)
	
	visual.mesh = mesh

func _ready():
	update_mesh()

func sanitize_character(character: String) -> String:
	match character:
		".":
			return "PERIOD"
		_:
			return character.to_upper()
