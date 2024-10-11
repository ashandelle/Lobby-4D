extends Node4D

@onready var camera: Camera4D = $Camera4D

@onready var left_shoulder = $Visual/LeftArm/Shoulder
@onready var right_shoulder = $Visual/RightArm/Shoulder
@onready var ana_shoulder = $Visual/AnaArm/Shoulder
@onready var kata_shoulder = $Visual/KataArm/Shoulder

@onready var ui = $UI

@export var speed := 4.0

@export var running_speed := 8.0

# If the player is locked, it can't move
var locked := false

@export var mouseSensitivity := 0.004

@export var shoulder_angle = -1.35

@export var jump_force := 4.0

@export var gravity := 9.8

var camera_pitch: float = 0.0

@export var use_ground_view := false

@export var flapping_arms := 0.0

@export var username := "Player"

@onready var username_label = $UsernameLabel

## Velocity on the Y axis.
var vertical_velocity := 0.0

func _ready():
	if is_multiplayer_authority():
		camera.make_current()
		$Visual.visible = false
		$Camera4D/Head.visible = false
		username_label.visible = false
		ui.visible = true
		locked = true
	else:
		camera.clear_current(true)
		$Visual.visible = true
		$Camera4D/Head.visible = true
		ui.visible = false
		username_label.visible = true
		locked = false

func _process(delta):
	if is_multiplayer_authority() and !locked:
		flapping_arms -= delta
		if Input.is_action_just_pressed("emote_1"):
			flapping_arms = 2.0
		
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
	else:
		if username_label.text != username:
			username_label.text = username
			username_label.update_mesh()
	
	var time = float(Time.get_ticks_msec() + (get_multiplayer_authority() % 1000)) / 1000.0
	
	if flapping_arms > 0.0:
		shoulder_angle = (sin(time * 12.0) * 0.65) + 0.2
	else:
		shoulder_angle = (sin(time * 1.5) * 0.05) + -1.35
	
	left_shoulder.rotation.position.x = shoulder_angle
	right_shoulder.rotation.position.x = shoulder_angle
	ana_shoulder.rotation.position.x = shoulder_angle
	kata_shoulder.rotation.position.x = shoulder_angle


func _input(event):
	if event is InputEventMouseMotion and is_multiplayer_authority() and !locked:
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

func _notification(what):
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		get_parent().delete_player.rpc(multiplayer.get_unique_id())


func _on_username_selector_text_submitted(new_text):
	if is_multiplayer_authority():
		username = new_text
		ui.visible = false
		locked = false
