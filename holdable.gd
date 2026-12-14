class_name Holdable extends Node4D

@export var gravity := 9.8
@export var collision := false

@onready var hitbox = $Hitbox
@onready var mesh = $MeshInstance

## Velocity on the Y axis.
var vertical_velocity := 0.0

var walls: Array[AABT] = []

var heldby: Player = null

@rpc("any_peer", "call_local", "reliable")
func hold(playerpath):
	if not multiplayer.is_server():
		return
	
	heldby = get_node(playerpath)

@rpc("any_peer", "call_local", "reliable")
func letgo(playerpath):
	if not multiplayer.is_server():
		return
	
	if heldby == get_node(playerpath):
		heldby = null

func _process(delta: float) -> void:
	if multiplayer.is_server():
		hitbox.update()
		var grounded = false
		walls = []
		for collider: AABT in get_tree().get_nodes_in_group("colliders"):
			if collider != hitbox:
				if collider.collides_with(hitbox):
					var normal = collider.get_collision_normal(hitbox)
					if normal == Vector4.UP:
						if hitbox.is_above(collider):
							grounded = true
							var floor_height = collider.maximum.y
							if global_position.y < floor_height:
								global_position.y = floor_height
						else:
							walls.append(collider)
					elif normal == Vector4.DOWN:
						if hitbox.is_below(collider) and !grounded:
							var ceiling_height = collider.minimum.y
							if global_position.y + hitbox.size.y > ceiling_height:
								global_position.y = ceiling_height - hitbox.size.y
								vertical_velocity = 0.0
						else:
							walls.append(collider)
					else:
						walls.append(collider)
		
		if heldby != null:
			vertical_velocity = 0.0
			var target = heldby.camera.global_position - heldby.camera.global_basis.z * heldby.helddist
			var factor = exp(-delta * 2.0)
			move_towards(global_position * factor + target * (1.0 - factor))
		
		if grounded:
			vertical_velocity = maxf(vertical_velocity, 0.0)
		else:
			vertical_velocity -= gravity * delta
		position.y += vertical_velocity * delta
		
		hitbox.update()

func move_towards(new_position: Vector4):
	var translation = new_position - global_position
	
	global_position += translation
	
	for box: AABT in walls:
		var normal := box.get_collision_normal_flat(hitbox)
		
		global_position += abs(translation) * normal

func _ready():
	hitbox.add_to_group("pickup")
	if !collision:
		hitbox.remove_from_group("colliders")
