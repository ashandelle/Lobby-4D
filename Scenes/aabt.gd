class_name AABT extends Node4D

## The size of the AABT. The origin is at the center of the tesseract.
@export var size := Vector4.ZERO

## If set to true, the AABT will ignore its parent rotation, meaning that if it's one unit to the left of its parent, no matter how the parent rotates, its position in global space will be one unit to the left of its parent.
@export var ignore_parent_rotation := true

var original_location := Vector4.ZERO

## Returns whether this AABT collides with other.
func collides_with(other: AABT) -> bool:
	var pos = get_aabt_position()
	var other_pos = other.get_aabt_position()
	
	var x_collision: bool = pos.x + size.x * 0.5 > other_pos.x - other.size.x * 0.5 and other_pos.x + other.size.x * 0.5 > pos.x - size.x * 0.5
	var y_collision: bool = pos.y + size.y * 0.5 > other_pos.y - other.size.y * 0.5 and other_pos.y + other.size.y * 0.5 > pos.y - size.y * 0.5
	var z_collision: bool = pos.z + size.z * 0.5 > other_pos.z - other.size.z * 0.5 and other_pos.z + other.size.z * 0.5 > pos.z - size.z * 0.5
	var w_collision: bool = pos.w + size.w * 0.5 > other_pos.w - other.size.w * 0.5 and other_pos.w + other.size.w * 0.5 > pos.w - size.w * 0.5
	
	return x_collision and y_collision and z_collision and w_collision

## Gets the collision normal of where other collides with self.
func get_collision_normal(other: AABT) -> Vector4:
	var transformed_position = (other.get_aabt_position() - get_aabt_position()) * (Vector4.ONE / size)
	var normal = Vector4.ZERO
	var furthest_axis = furthest_axis_index(transformed_position)
	normal[furthest_axis] = signf(transformed_position[furthest_axis])
	
	return normal

## Gets the collision normal of where other collides with self, but excludes the Y axis.
func get_collision_normal_flat(other: AABT) -> Vector4:
	var transformed_position = (other.get_aabt_position() - get_aabt_position()) * (Vector4(1.0, 0.0, 1.0, 1.0) / size)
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

## Returns if self is above other.
func is_above(other: AABT) -> bool:
	var pos = get_aabt_position()
	var other_pos = other.get_aabt_position()
	
	var x_collision: bool = pos.x + size.x * 0.5 > other_pos.x - other.size.x * 0.5 and other_pos.x + other.size.x * 0.5 > pos.x - size.x * 0.5
	var z_collision: bool = pos.z + size.z * 0.5 > other_pos.z - other.size.z * 0.5 and other_pos.z + other.size.z * 0.5 > pos.z - size.z * 0.5
	var w_collision: bool = pos.w + size.w * 0.5 > other_pos.w - other.size.w * 0.5 and other_pos.w + other.size.w * 0.5 > pos.w - size.w * 0.5
	
	return x_collision and pos.y - size.y * 0.5 > other_pos.y and z_collision and w_collision

## Returns if self is below other.
func is_below(other: AABT) -> bool:
	var pos = get_aabt_position()
	var other_pos = other.get_aabt_position()
	
	var x_collision: bool = pos.x + size.x * 0.5 > other_pos.x - other.size.x * 0.5 and other_pos.x + other.size.x * 0.5 > pos.x - size.x * 0.5
	var z_collision: bool = pos.z + size.z * 0.5 > other_pos.z - other.size.z * 0.5 and other_pos.z + other.size.z * 0.5 > pos.z - size.z * 0.5
	var w_collision: bool = pos.w + size.w * 0.5 > other_pos.w - other.size.w * 0.5 and other_pos.w + other.size.w * 0.5 > pos.w - size.w * 0.5
	
	return x_collision and pos.y + size.y * 0.5 < other_pos.y and z_collision and w_collision

func get_aabt_position():
	if ignore_parent_rotation:
		return get_parent().global_position + position
	else:
		return global_position

func _ready():
	add_to_group("colliders")
