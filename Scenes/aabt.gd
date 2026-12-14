@tool
class_name AABT extends Node4D

## The size of the AABT. The origin is at the center of the tesseract.
@export var size := Vector4.ZERO:
	set(value):
		size = value
		
		var gposition = _get_aabt_position()
		
		minimum = gposition - size / 2
		maximum = gposition + size / 2

var minimum := Vector4.ZERO

var maximum := Vector4.ZERO

## If set to true, the AABT will ignore its parent rotation, meaning that if it's one unit to the left of its parent, no matter how the parent rotates, its position in global space will be one unit to the left of its parent.
@export var ignore_parent_rotation := true

var original_location := Vector4.ZERO

func _get_aabt_position() -> Vector4:
	if ignore_parent_rotation:
		var parent = get_parent()
		if parent == null:
			return position
		else:
			return parent.global_position + position
	else:
		return global_position

func _set_aabt_position(pos: Vector4):
	if ignore_parent_rotation:
		var parent = get_parent()
		if parent == null:
			position = pos
		else:
			position = pos - parent.global_position
	else:
		global_position = pos

func update():
	var gposition = _get_aabt_position()
	
	minimum = gposition - size / 2
	maximum = gposition + size / 2

## Returns whether this AABT collides with other.
func collides_with(other: AABT) -> bool:
	var collision := true # Using "collision = collision and" for boolean short circuiting
	collision = collision and maximum.x > other.minimum.x and other.maximum.x > minimum.x
	collision = collision and maximum.z > other.minimum.z and other.maximum.z > minimum.z
	collision = collision and maximum.w > other.minimum.w and other.maximum.w > minimum.w
	collision = collision and maximum.y > other.minimum.y and other.maximum.y > minimum.y
	return collision

## Returns whether this AABT collides with other when the y axis is removed.
func shadow_collides_with(other: AABT) -> bool:
	var collision := true # Using "collision = collision and" for boolean short circuiting
	collision = collision and maximum.x > other.minimum.x and other.maximum.x > minimum.x
	collision = collision and maximum.z > other.minimum.z and other.maximum.z > minimum.z
	collision = collision and maximum.w > other.minimum.w and other.maximum.w > minimum.w
	return collision

## Returns whether this AABT collides with other when projected onto the y axis.
func height_collides_with(other: AABT) -> bool:
	return maximum.y > other.minimum.y and other.maximum.y > minimum.y

## Gets the collision normal of where other collides with self.
func get_collision_normal(other: AABT) -> Vector4:
	var transformed_position = ((other.maximum + other.minimum) - (maximum + minimum)) * (Vector4.ONE / size) / 2
	var normal = Vector4.ZERO
	var furthest_axis = furthest_axis_index(transformed_position)
	normal[furthest_axis] = signf(transformed_position[furthest_axis])
	
	return normal

## Gets the collision normal of where other collides with self, but excludes the Y axis.
func get_collision_normal_flat(other: AABT) -> Vector4:
	var transformed_position = ((other.maximum + other.minimum) - (maximum + minimum)) * (Vector4.ONE / size) / 2
	transformed_position.y = 0.0
	var normal = Vector4.ZERO
	var furthest_axis = furthest_axis_index(transformed_position)
	normal[furthest_axis] = signf(transformed_position[furthest_axis])
	
	return normal

## Returns the index of the axis with the highest absolute value.
static func furthest_axis_index(vector: Vector4) -> int:
	var highest_abs_value = 0.0
	var winning_axis = 0
	for axis in 4:
		if abs(vector[axis]) > highest_abs_value:
			highest_abs_value = abs(vector[axis])
			winning_axis = axis
	return winning_axis

## Returns if self is above other.
func is_above(other: AABT) -> bool:
	return minimum.y > 0.5 * (other.maximum.y + other.minimum.y)

## Returns if self is below other.
func is_below(other: AABT) -> bool:
	return maximum.y < 0.5 * (other.maximum.y + other.minimum.y)

## Returns if self is directly above other.
func is_directly_above(other: AABT) -> bool:
	return shadow_collides_with(other) and minimum.y > 0.5 * (other.maximum.y + other.minimum.y)

## Returns if self is directly below other.
func is_directly_below(other: AABT) -> bool:
	return shadow_collides_with(other) and maximum.y < 0.5 * (other.maximum.y + other.minimum.y)

static func raycast(aabts: Array[AABT], ray_origin: Vector4, ray_dir: Vector4, max_dist := INF) -> AABT:
	var furthest := max_dist
	var hit: AABT = null
	
	var ray_dir_inv = ray_dir.inverse()
	
	for box in aabts:
		var tmin = 0.0
		var tmax = furthest
		
		var t1 = (box.minimum[0] - ray_origin[0]) * ray_dir_inv[0];
		var t2 = (box.maximum[0] - ray_origin[0]) * ray_dir_inv[0];
		tmin = min(max(t1, tmin), max(t2, tmin));
		tmax = max(min(t1, tmax), min(t2, tmax));
		
		t1 = (box.minimum[1] - ray_origin[1]) * ray_dir_inv[1];
		t2 = (box.maximum[1] - ray_origin[1]) * ray_dir_inv[1];
		tmin = min(max(t1, tmin), max(t2, tmin));
		tmax = max(min(t1, tmax), min(t2, tmax));
		
		t1 = (box.minimum[2] - ray_origin[2]) * ray_dir_inv[2];
		t2 = (box.maximum[2] - ray_origin[2]) * ray_dir_inv[2];
		tmin = min(max(t1, tmin), max(t2, tmin));
		tmax = max(min(t1, tmax), min(t2, tmax));
		
		t1 = (box.minimum[3] - ray_origin[3]) * ray_dir_inv[3];
		t2 = (box.maximum[3] - ray_origin[3]) * ray_dir_inv[3];
		tmin = min(max(t1, tmin), max(t2, tmin));
		tmax = max(min(t1, tmax), min(t2, tmax));
		
		if tmin <= tmax:
			furthest = tmin
			hit = box
	
	return hit

func _ready():
	size = size # Force run size setter to fix min and max
	add_to_group("colliders")
