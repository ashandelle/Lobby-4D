extends Node4D

@onready var camera: Camera4D = $Camera4D

@export var speed := 4.0

@export var running_speed := 8.0

@export var mouseSensitivity := 0.004

@export var jump_force := 4.0

@export var gravity := 9.8

var camera_pitch: float = 0.0

@export var use_ground_view: bool = false

## Velocity on the Y axis.
var vertical_velocity := 0.0

func _ready():
	if is_multiplayer_authority():
		camera.make_current()
		$Visual.visible = false
	else:
		camera.clear_current(true)
		$Visual.visible = true

func _process(delta):
	if is_multiplayer_authority():
		camera.make_current()
		$Visual.visible = false
	else:
		camera.clear_current(true)
		$Visual.visible = true
	if is_multiplayer_authority():
		if Input.is_action_pressed("forward"):
			position -= basis.z * (running_speed if Input.is_action_pressed("run") else speed) * delta
		if Input.is_action_pressed("backward"):
			position += basis.z * (running_speed if Input.is_action_pressed("run") else speed) * delta
		if Input.is_action_pressed("right"):
			position += basis.x * (running_speed if Input.is_action_pressed("run") else speed) * delta
		if Input.is_action_pressed("left"):
			position -= basis.x * (running_speed if Input.is_action_pressed("run") else speed) * delta
		if Input.is_action_pressed("ana"):
			position += basis.w * (running_speed if Input.is_action_pressed("run") else speed) * delta
		if Input.is_action_pressed("kata"):
			position -= basis.w * (running_speed if Input.is_action_pressed("run") else speed) * delta
		
		if Input.is_action_just_pressed("ground view"):
			use_ground_view = not use_ground_view
			_set_camera_basis_from_angle()
		
		if is_equal_approx(position.y, 0.0) or position.y < 0.0:
			vertical_velocity = maxf(vertical_velocity, 0.0)
			position.y = maxf(0.0, position.y)
			if Input.is_action_pressed("jump"):
				vertical_velocity = jump_force
		else:
			vertical_velocity -= gravity * delta
		position.y += vertical_velocity * delta
		
		if Input.is_action_just_pressed("fullscreen"):
			if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			else:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _input(event):
	if event is InputEventMouseMotion and is_multiplayer_authority():
		var change: Vector2 = event.relative * mouseSensitivity
		var rot := Projection.IDENTITY
		if use_ground_view:
			if Input.is_action_pressed("4d look"):
				rot = Basis4D.from_xw(-change.x)
			else:
				rot = Basis4D.compose(Basis4D.from_zx(-change.x), Basis4D.from_zw(change.y))
		else:
			if Input.is_action_pressed("4d look"):
				rot = Basis4D.compose(Basis4D.from_xw(-change.x), Basis4D.from_zw(change.y))
			else:
				rot = Basis4D.from_zx(-change.x)
				camera_pitch = clampf(camera_pitch + -change.y, -1.57, 1.57)
		basis = Basis4D.compose(basis, rot)
		_set_camera_basis_from_angle()


func _set_camera_basis_from_angle() -> void:
	if use_ground_view:
		camera.basis = Projection(
			Vector4(1, 0, 0, 0),
			Vector4(0, 0, 0, 1),
			Vector4(0, 0, 1, 0),
			Vector4(0, -1, 0, 0),
		)
		#camera.position.y = 0.0
	else:
		camera.basis = Basis4D.from_yz(camera_pitch)
		camera.position.y = 1.75


func _on_tree_entered():
	set_multiplayer_authority(name.to_int())
