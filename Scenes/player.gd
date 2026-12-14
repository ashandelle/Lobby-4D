class_name Player extends Node4D

@onready var camera: Camera4D = $Camera4D

@onready var left_kata_shoulder = $Visual/LeftKataArm/Shoulder
@onready var left_ana_shoulder = $Visual/LeftAnaArm/Shoulder
@onready var right_ana_shoulder = $Visual/RightAnaArm/Shoulder
@onready var right_kata_shoulder = $Visual/RightKataArm/Shoulder

@onready var fps_label := $UI/FPSLabel

@onready var tail = $Visual/Tail
@onready var ears = $Camera4D/Head/CatEars

@export var speed := 4.0 # changing this won't change the speed, as it's set every frame somewhere around line 80.

@export var running_speed := 8.0

@export var simple_singleplayer := false

@export var in_tutorial := false

var disable_4d := false

# If the player is locked, it can't move
var locked := false

# If player is in chat. If they are, lock movement.
var in_chat := false

@export var mouseSensitivity := 0.005

@export var focusMouseSensitivity := 0.0

@export var shoulder_angle = -1.35

@export var cat_like := false

@export var jump_force := 4.0

@export var gravity := 9.8

var camera_pitch: float = 0.0

var ground_plane_visualizer := false

@onready var ground_plane = $UI/GroundPlane

enum crosshair_modes {
	OFF,
	GROUND_VIEW_ONLY,
	ALWAYS
}

enum ground_view_rotation_modes {
	ANA_KATA,
	UNCHANGED
}

var ground_view_rotation_mode: ground_view_rotation_modes = ground_view_rotation_modes.ANA_KATA

var crosshair_mode: crosshair_modes = crosshair_modes.OFF

@export var use_ground_view := false

@export var flapping_arms := 0.0

@export var username := "Player"

@onready var username_label = $UI/LabelContainer/UsernameLabel
@onready var username_container = $UI/LabelContainer
@onready var username_selector = $UI/UsernameMenu/UsernameSelector
@onready var username_menu = $UI/UsernameMenu
@onready var crosshair = $UI/Crosshair

@onready var head = $Camera4D/Head

@onready var eyes = $Camera4D/Head/Eyes

@onready var anim = $Visual/AnimationPlayer

@onready var hitbox = $Hitbox

@export var focusing := false

@export var max_reach: float = 3.0
var holding: Holdable = null
@export var helddist := 1.0

## Velocity on the Y axis.
var vertical_velocity := 0.0

func _ready():
	disable_4d = in_tutorial
	
	if is_multiplayer_authority() or simple_singleplayer:
		camera.make_current()
		$Visual.visible = false
		$Camera4D/Head.visible = false
		username_label.visible = false
		if !simple_singleplayer:
			username_menu.visible = true
			username_selector.grab_focus()
			locked = true
			ChatSystem.visible = false
		else:
			ChatSystem.visible = true
		ChatSystem.chat_line.text_submitted.connect(_chat_message_entered)
		camera.position.y = 1.575
		
		if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN and simple_singleplayer:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		
		load_settings()
		#send_message.rpc("[color=yellow]Player connecting...[/color]")
	else:
		camera.clear_current(true)
		visible = false
		$Visual.visible = true
		$Camera4D/Head.visible = true
		username_menu.visible = false
		username_label.visible = true
		locked = false
		camera.position.y = 1.25
		head.position.y = 0.25

func _process(delta):
	if in_tutorial:
		if global_position.distance_squared_to(Vector4(9.955, 0, -10.174, 0)) < pow(3.5, 2.0):
			disable_4d = false
		if global_position.distance_squared_to(Vector4(6.6, 0, -6.63, 17)) < pow(0.5, 2.0):
			get_tree().change_scene_to_file("res://menu.tscn")
			camera.clear_current(true)
			locked = true
	
	#if position.distance_to(Vector4(3, 0, 0, 0)) < 1.0: # emulation of area entered
		#$UI/ColorRect.visible = is_multiplayer_authority()
		#print(is_multiplayer_authority())
		#print(multiplayer.get_unique_id())
	#else:
		#$UI/ColorRect.visible = false
	
	if (is_multiplayer_authority() or simple_singleplayer) and !locked:
		if fps_label.visible:
			fps_label.text = str(Engine.get_frames_per_second()) + " FPS"
		
		if Input.is_action_pressed("focus"):
			camera.w_fade_distance = lerp(camera.w_fade_distance, 0.0, 1.0 - pow(2.0, -delta / 0.075))
			camera.w_fade_slope = lerp(camera.w_fade_slope, 0.2, 1.0 - pow(2.0, -delta / 0.075))
			speed = 1.0
			focusing = true
		else:
			camera.w_fade_distance = lerp(camera.w_fade_distance, 0.5, 1.0 - pow(2.0, -delta / 0.2))
			camera.w_fade_slope = lerp(camera.w_fade_slope, 1.0, 1.0 - pow(2.0, -delta / 0.2))
			speed = 4.0
			focusing = false
		
		if Input.is_action_just_pressed("scroll up"):
			helddist = min(max_reach, helddist) * 1.1
		if Input.is_action_just_pressed("scroll down"):
			helddist = max(0.1, helddist / 1.1)
		if helddist > max_reach and holding != null:
			holding.letgo.rpc_id(1, self.get_path())
			holding = null
		
		if Input.is_action_just_pressed("grab"):
			var pickup := get_tree().get_nodes_in_group("pickup")
			var aabts: Array[AABT] = []
			aabts.assign(pickup)
			var item = AABT.raycast(aabts, camera.global_position, -camera.global_basis.z, max_reach)
			
			if item != null and holding == null:
				holding = item.get_parent()
				helddist = (camera.global_position - 0.5 * (item.maximum + item.minimum)).length()
				holding.hold.rpc_id(1, self.get_path())
		
		if Input.is_action_just_released("grab") and holding != null:
			holding.letgo.rpc_id(1, self.get_path())
			holding = null
		
		hitbox.update()
		var grounded = false
		var walls: Array[AABT] = []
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
		
		if grounded:
			vertical_velocity = maxf(vertical_velocity, 0.0)
			if Input.is_action_pressed("jump") and !in_chat:
				vertical_velocity = jump_force * sqrt(scale.x)
		else:
			vertical_velocity -= gravity * delta
		position.y += vertical_velocity * delta
		
		flapping_arms -= delta
		ChatSystem.chat_box.visible = true
		ChatSystem.recent.visible = false
		if !in_chat:
			ChatSystem.chat_box.visible = false
			ChatSystem.recent.visible = true
			
			if Input.is_action_just_pressed("emote_1"):
				flapping_arms = 2.0
			
			var title := ""
			var movement := Vector4.ZERO
			if Input.is_action_pressed("right"):
				movement += basis.x
				title = "walk x"
			if Input.is_action_pressed("left"):
				movement -= basis.x
				title = "walk x"
			if Input.is_action_pressed("kata") and !disable_4d:
				movement -= basis.w
				title = "walk w"
			if Input.is_action_pressed("ana") and !disable_4d:
				movement += basis.w
				title = "walk w"
			if Input.is_action_pressed("forward"):
				movement -= basis.z
				title = "walk z"
			if Input.is_action_pressed("backward"):
				movement += basis.z
				title = "walk z"
			
			var step_taken = Vector4.ZERO
			if movement == Vector4.ZERO:
				play_anim.rpc("RESET")
			else:
				step_taken = movement.normalized() * delta * (running_speed if Input.is_action_pressed("run") else speed) * scale.x
				position += step_taken
				play_anim.rpc(title, 2.0 if Input.is_action_pressed("run") else 1.0)
				
				for box: AABT in walls:
					var normal := box.get_collision_normal_flat(hitbox)
					
					position += abs(step_taken) * normal
			
			if Input.is_action_just_pressed("ground view") and !disable_4d:
				use_ground_view = not use_ground_view
				_set_camera_basis_from_angle()
			
			if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_MAXIMIZED:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			if Input.is_action_just_pressed("fullscreen"):
				if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
					DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
					Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
				else:
					DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
					Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		
		match crosshair_mode:
			crosshair_modes.OFF:
				crosshair.hide()
			crosshair_modes.GROUND_VIEW_ONLY:
				crosshair.visible = use_ground_view
			crosshair_modes.ALWAYS:
				crosshair.show()
		
		ground_plane.visible = use_ground_view and ground_plane_visualizer
	else:
		crosshair.hide()
		ground_plane.hide()
		
		if username_label.text != username:
			username_label.text = username
			tail.visible = cat_like
			ears.visible = cat_like
			visible = true
		
		if focusing:
			eyes.scale.y = lerp(eyes.scale.y, 0.5, 1.0 - pow(2.0, -delta / 0.025))
		else:
			eyes.scale.y = lerp(eyes.scale.y, 1.0, 1.0 - pow(2.0, -delta / 0.025))
		
		var current_camera := RenderingServer4D.get_current_camera(get_viewport())
		if current_camera:
			#var camera_basis := current_camera.global_basis
			#var position_in_camera_space := (position - current_camera.global_position) * Basis4D.transposed(camera_basis)
			if current_camera.is_position_behind(position + (Vector4.UP * 2)):# or (abs(position_in_camera_space.w) > (abs(position_in_camera_space.z) * current_camera.w_fade_slope * 2.0) + current_camera.w_fade_distance):
				username_label.visible = false
			else:
				username_label.visible = true
				
				var label_position = current_camera.world_to_viewport(position + (Vector4.UP * 2))
				var viewport_size = get_viewport().size
				username_container.position = (label_position / Vector2(viewport_size)) * Vector2(2560.0, 1440.0)
				username_container.scale.x = 1.0 * (current_camera.focal_length_4d / current_camera.global_position.distance_to(position + (Vector4.UP * 2)))
				username_container.scale.y = username_container.scale.x
	
	if !in_tutorial:
		var time = float(Time.get_ticks_msec() + (multiplayer.get_unique_id() % 1000)) / 1000.0
		
		if flapping_arms > 0.0:
			shoulder_angle = (sin(time * 12.0) * 0.65) + 0.2
		else:
			shoulder_angle = (sin(time * 1.5) * 0.05) + -1.35
		
		left_ana_shoulder.rotation.position.x = shoulder_angle
		right_ana_shoulder.rotation.position.x = shoulder_angle
		left_kata_shoulder.rotation.position.x = shoulder_angle
		right_kata_shoulder.rotation.position.x = shoulder_angle
		
		if cat_like:
			tail.rotation.position.x = sin(time * 1.5) * 0.05


func _input(event):
	if event is InputEventMouseMotion and (is_multiplayer_authority() or simple_singleplayer) and !locked and !in_chat:
		var change: Vector2 = event.screen_relative * ((mouseSensitivity if focusMouseSensitivity == 0.0 else focusMouseSensitivity) if Input.is_action_pressed("focus") else mouseSensitivity)
		var rot := Projection.IDENTITY
		if use_ground_view and ground_view_rotation_mode == ground_view_rotation_modes.ANA_KATA:
			if Input.is_action_pressed("4d look"):
				rot = Basis4D.from_xw(-change.x)
			else:
				rot = Basis4D.compose(Basis4D.from_zx(-change.x), Basis4D.from_zw(change.y))
		else:
			if Input.is_action_pressed("4d look") and !disable_4d:
				rot = Basis4D.compose(Basis4D.from_xw(-change.x), Basis4D.from_zw(change.y))
			else:
				rot = Basis4D.from_zx(-change.x)
				camera_pitch = clampf(camera_pitch + -change.y, -1.57, 1.57)
		basis = Basis4D.compose(basis, rot)
		_set_camera_basis_from_angle()


func _set_camera_basis_from_angle() -> void:
	if use_ground_view:
		camera.basis = Basis4D.from_wy(PI * -0.5)
		camera.w_fade_color_negative = Color(1.0, 0.5, 0.0)
		camera.w_fade_color_positive = Color(0.0, 0.5, 1.0)
	else:
		camera.basis = Basis4D.from_yz(camera_pitch)
		camera.w_fade_color_negative = Color(0.0, 0.5, 1.0)
		camera.w_fade_color_positive = Color(1.0, 0.5, 0.0)


func _on_tree_entered():
	set_multiplayer_authority(name.to_int())

func _notification(what):
	if what == NOTIFICATION_WM_CLOSE_REQUEST and (is_multiplayer_authority() or simple_singleplayer):
		if !simple_singleplayer:
			send_message.rpc("[color=yellow]" + username + " disconnected.[/color]", true)
			get_parent().delete_player.rpc(multiplayer.get_unique_id())
		save_settings()

func _on_username_selector_text_submitted(new_text):
	if is_multiplayer_authority():
		if new_text == "":
			randomize()
			username = "Player" + str(randi() % 100)
		else:
			username = new_text
		cat_like = $UI/UsernameMenu/CatCheckbox.button_pressed
		username_menu.visible = false
		locked = false
		ChatSystem.visible = true
		send_message.rpc("[color=yellow]" + username + " has joined the game.[/color]")
		if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

@rpc("any_peer", "call_local", "reliable")
func send_message(message: String, exclude_self = false):
	if !exclude_self or !(is_multiplayer_authority() or simple_singleplayer):
		var escaped_message := message.replace("[font_size", "") # fuck you miners
		
		ChatSystem.chat_box.text += escaped_message + "\n"
		ChatSystem.recent.text += escaped_message + "\n"
		ChatSystem.show_chat_box()

#@rpc("any_peer", "call_remote", "unreliable_ordered", 3)
#func bump(bump_vector: Vector4):
	#position += bump_vector

func _chat_message_entered(new_text: String):
	if new_text == "":
		hide_chat()
	else:
		if new_text.begins_with("/"):
			send_message(username + ": " + new_text) # This won't send over the network, command should be invisible to other players.
			
			var line := new_text.substr(1) # Everything but the first character
			var first_space := line.find(" ")
			var command := line.substr(0, first_space)
			
			match command:
				"help":
					send_message("[color=green]Commands and their output are only visible to you. Here are all of the commands:\ntoggle_depth_fade - toggles whether far away objects fade out or not\ndepth_start - sets the distance at which depth fading begins\nusername - sets your username\nfar - sets how far you can see if depth fading is enabled\ncrosshair - type a number afterward as the argument. 0 is off, 2 is always visible, 1 is only in ground view.\ntoggle_ground_plane - shows a red line in ground view that helps you line things up.\nmouse_sens - this command prints your mouse sensitivity. if you type a number after it, it sets your mouse sensitivity to it.\nexit - exit to menu.\nfocus_mouse_sens - changes the mouse sensitivity specifically when focusing. If set to 0.0, this setting is ignored. (default value)\nground_view_look_style - changes how rotation works in ground view. 0 is standard, 1 is where you're locked to left and right and must use the mouse button to look ana and kata.\nfps - toggles FPS label.[/color]")
				"toggle_depth_fade":
					camera.depth_fade = !camera.depth_fade
					send_message("[color=green]Depth fade set to " + str(camera.depth_fade) + "![/color]")
				"exit":
					hide_chat()
					ChatSystem.visible = false
					ChatSystem.chat_box.text = ""
					ChatSystem.recent.text = ""
					if !simple_singleplayer:
						send_message.rpc("[color=yellow]" + username + " disconnected.[/color]", true)
						get_parent().delete_player.rpc(multiplayer.get_unique_id())
					save_settings()
					get_tree().change_scene_to_file("res://menu.tscn")
					camera.clear_current(true)
					locked = true
				"depth_start":
					camera.depth_fade_start = float(line.substr(first_space + 1))
					if camera.depth_fade:
						send_message("[color=green]Depth fading will start at " + str(camera.depth_fade_start) + " meters.[/color]")
					else:
						send_message("[color=green]Depth fading would start at " + str(camera.depth_fade_start) + " meters, but depth fading is turned off. Use the command \"toggle_depth_fade\".[/color]")
				"far":
					camera.clip_far = float(line.substr(first_space + 1))
					if camera.depth_fade:
						send_message("[color=green]Objects further away than " + str(camera.clip_far) + " meters will be hidden.[/color]")
					else:
						send_message("[color=green]Objects further away than " + str(camera.clip_far) + " meters would be hidden, but depth fading is disabled. Use the command \"/toggle_depth_fade\".[/color]")
				"username":
					if line.substr(first_space + 1).length() > 16:
						send_message("[color=red]Username given is too long. The limit is 16 characters.[/color]")
					else:
						username = line.substr(first_space + 1)
						send_message("[color=green]Username set to \"" + username + "\".[/color]")
				"kick":
					if multiplayer.get_unique_id() == 1:
						var target = line.substr(first_space + 1).to_lower()
						
						var player_found := false
						for player in get_tree().get_nodes_in_group("players"):
							if player.username.to_lower() == target:
								get_parent().delete_player.rpc(int(String(player.name)))
								player_found = true
								break
						
						if player_found:
							send_message("[color=green]" + target + " was successfully kicked.[/color]")
							send_message.rpc("[color=red]" + target + " was kicked.[/color]", true)
						else:
							send_message("[color=red]Could not find " + target + ". Typo perhaps?[/color]")
					else:
						send_message("[color=red]Only the host can kick players![/color]")
				"crosshair":
					var typed_integer := int(line.substr(first_space + 1))
					if typed_integer >= 0 and typed_integer <= 2:
						crosshair_mode = typed_integer
						send_message("[color=green]Crosshair mode set.[/color]")
					else:
						send_message("[color=red]Invalid integer, see /help.[/color]")
				"ground_view_look_style":
					var typed_integer := int(line.substr(first_space + 1))
					if typed_integer >= 0 and typed_integer <= 1:
						ground_view_rotation_mode = typed_integer
						send_message("[color=green]Ground view look style set.[/color]")
					else:
						send_message("[color=red]Invalid integer, see /help.[/color]")
				"toggle_ground_plane":
					ground_plane_visualizer = !ground_plane_visualizer
					send_message("[color=green]\"Show ground plane\" set to " + str(ground_plane_visualizer) + ".[/color]")
				"mouse_sens":
					if line.length() == 10:
						send_message("[color=green]Mouse sensitivity is set to " + str(mouseSensitivity * 100.0) + "[/color]")
					else:
						mouseSensitivity = float(line.substr(first_space + 1)) / 100.0
						send_message("[color=green]Mouse sensitivity changed.[/color]")
				"focus_mouse_sens":
					if line.length() == 16:
						send_message("[color=green]Focus mouse sensitivity is set to " + str(focusMouseSensitivity * 100.0) + "[/color]")
					else:
						focusMouseSensitivity = float(line.substr(first_space + 1)) / 100.0
						send_message("[color=green]Focus mouse sensitivity changed.[/color]")
				"fps":
					fps_label.visible = !fps_label.visible
					send_message("[color=green]FPS counter toggled.[/color]")
				_:
					send_message("[color=red]Error: unrecognized command \"" + command + "\". Consider using /help for the command list.[/color]")
		else:
			send_message.rpc(username + ": " + new_text)
		ChatSystem.chat_line.text = ""

func _unhandled_input(event):
	if event is InputEventKey and (is_multiplayer_authority() or simple_singleplayer):
		if event.keycode == KEY_ESCAPE:
			hide_chat()
	if Input.is_action_just_pressed("chat") and (is_multiplayer_authority() or simple_singleplayer):
		if !in_chat:
			in_chat = true
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			ChatSystem.chat_line.grab_focus()
		else:
			hide_chat()
	if Input.is_action_just_pressed("command") and (is_multiplayer_authority() or simple_singleplayer):
		if !in_chat:
			in_chat = true
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			ChatSystem.chat_line.grab_focus()
			ChatSystem.chat_line.insert_text_at_caret("/")

func hide_chat():
	in_chat = false
	ChatSystem.chat_line.release_focus()
	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

@rpc("any_peer", "call_remote", "unreliable_ordered", 19)
func play_anim(animation_title: String, anim_speed := 1.0):
	anim.play(animation_title, 0.5, anim_speed)

func save_settings():
	var settings_file = FileAccess.open("user://settings.bin", FileAccess.WRITE)
	settings_file.store_float(camera.depth_fade_start)
	settings_file.store_float(camera.clip_far)
	settings_file.store_float(mouseSensitivity)
	settings_file.store_float(focusMouseSensitivity)
	
	var combined: int = crosshair_mode
	combined += 4 if camera.depth_fade_mode != Camera4D.DEPTH_FADE_DISABLED else 0
	combined += 8 if ground_plane_visualizer else 0
	combined += 16 * ground_view_rotation_mode
	
	settings_file.store_8(combined)
	
	settings_file.close()

func load_settings() -> bool:
	if FileAccess.file_exists("user://settings.bin"):
		var settings_file = FileAccess.open("user://settings.bin", FileAccess.READ)
		camera.depth_fade_start = settings_file.get_float()
		camera.clip_far = settings_file.get_float()
		mouseSensitivity = settings_file.get_float()
		focusMouseSensitivity = settings_file.get_float()
		
		var combined: int = settings_file.get_8()
		ground_view_rotation_mode = combined & 16
		ground_plane_visualizer = bool(combined & 8)
		camera.depth_fade_mode = Camera4D.DEPTH_FADE_Z_ONLY if bool(combined & 4) else Camera4D.DEPTH_FADE_DISABLED
		crosshair_mode = combined & 3
		
		return true
	else:
		return false
