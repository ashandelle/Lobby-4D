class_name AABT extends Node4D

## The size of the AABT. The origin is at the back-left-bottom-kata corner of the tesseract.
@export var size := Vector4.ZERO

## If set to true, the AABT will ignore its parent rotation, meaning that if it's one unit to the left of its parent, no matter how the parent rotates, its position in global space will be one unit to the left of its parent.
@export var ignore_parent_rotation := true

var original_location := Vector4.ZERO

## Returns whether this AABT collides with other.
func collides_with(other: AABT) -> bool:
	var pos = get_aabt_position()
	var other_pos = other.get_aabt_position()
	
	var x_collision: bool = pos.x + size.x > other_pos.x and other_pos.x + other.size.x > pos.x
	var y_collision: bool = pos.y + size.y > other_pos.y and other_pos.y + other.size.y > pos.y
	var z_collision: bool = pos.z + size.z > other_pos.z and other_pos.z + other.size.z > pos.z
	var w_collision: bool = pos.w + size.w > other_pos.w and other_pos.w + other.size.w > pos.w
	
	return x_collision and y_collision and z_collision and w_collision

## Gets the collision normal of where other collides with self.
func get_collision_normal(other: AABT) -> Vector4:
	var center = get_aabt_position() + (size * 0.5)
	var other_center = other.get_aabt_position() + (other.size * 0.5)
	
	var transformed_position = (other_center - center) * (Vector4.ONE / size)
	var normal = Vector4.ZERO
	var furthest_axis = furthest_axis_index(transformed_position)
	normal[furthest_axis] = signf(transformed_position[furthest_axis])
	
	return normal

## Returns the index of the axis with the highest absolute value.
func furthest_axis_index(vector: Vector4) -> int:
	var highest_abs_value = 0.0
	var winning_axis = 0
	for axis in 4:
		if abs(vector[axis]) > highest_abs_value:
			highest_abs_value = abs(vector[axis])
			winning_axis = axis
	return winning_axis

func get_aabt_position():
	if ignore_parent_rotation:
		return get_parent().global_position + position
	else:
		return global_position

func _ready():
	add_to_group("colliders")
