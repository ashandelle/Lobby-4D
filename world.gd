extends Node4D

var peer = ENetMultiplayerPeer.new()

@export var player_scene : PackedScene

@onready var ui = $UI

@onready var ip_line = $UI/Control/IPAddress

@onready var port_box = $UI/Control/PortBox

@onready var loading_screen = $UI/LoadingScreen

func _ready():
	ChatSystem.show()
	
	multiplayer.connected_to_server.connect(func():
		hide_ui()
	)
	multiplayer.connection_failed.connect(func():
		$UI/FailScreen/ErrorLabel.text = "ERROR: 404"
		$UI/FailScreen.show()
	)
	
	seed(0)
	for i in 20:
		var mesh: ArrayWireMesh4D = Model.create_tree()
		
		var tree := MeshInstance4D.new()
		var floor_position = Math.random_point_in_sphere(15.0)
		tree.position = Vector4(floor_position.x, 0.0, floor_position.y, floor_position.z) + Vector4(30.0, 0.0, 10.0, -10.0)
		tree.name = "Tree" + str(i+1)
		tree.mesh = mesh
		add_child(tree)
		
		var collider = AABT.new()
		collider.position = Vector4(floor_position.x, 1.5, floor_position.y, floor_position.z) + Vector4(30.0, 0.0, 10.0, -10.0)
		collider.size = Vector4(0.5, 3.0, 0.5, 0.5)
		add_child(collider)
	
	#var sheet_frame_tess := ArrayWireMesh4D.new()
	#Model.create_tesseract(sheet_frame_tess)
	#for i in 3:
		#Model.subdivide_edges(sheet_frame_tess)
	#var original_edge_count = sheet_frame_tess.edge_indices.size()
	#var id_a = 0
	#for point in sheet_frame_tess.get_vertices():
		#var id_b = 0
		#for potential_point in sheet_frame_tess.get_vertices():
			#var x_alignment = 1 if point.x == potential_point.x else 0
			#var y_alignment = 1 if point.y == potential_point.y else 0
			#var z_alignment = 1 if point.z == potential_point.z else 0
			#var w_alignment = 1 if point.w == potential_point.w else 0
			#
			#var alignment = x_alignment + y_alignment + z_alignment + w_alignment
			#if alignment == 3:
				#sheet_frame_tess.append_edge_indices(id_a, id_b)
			#
			#id_b += 1
		#id_a += 1
	#var edge_count = sheet_frame_tess.edge_indices.size() / 2
	#for edge in edge_count - original_edge_count:
		#Model.specific_subdivide(sheet_frame_tess, original_edge_count, 8)
	#
	#Model.save(sheet_frame_tess, "2D Surf Tesseract 2")

func _on_host_pressed():
	peer.create_server(port_box.value)
	multiplayer.multiplayer_peer = peer
	
	multiplayer.peer_connected.connect(add_player)
	add_player(multiplayer.get_unique_id())
	hide_ui()

func add_player(id):
	var player = player_scene.instantiate()
	player.name = str(id)
	call_deferred("add_child", player)

@rpc("any_peer", "call_remote", "reliable")
func delete_player(id):
	if is_instance_valid(get_node(str(id))):
		var player: Player = get_node(str(id))
		player.save_settings()
		player.queue_free()
		if player.is_multiplayer_authority():
			get_tree().quit()

func hide_ui():
	ui.visible = false
	loading_screen.hide()

func _on_join_pressed():
	peer.create_client(ip_line.text, port_box.value)
	multiplayer.multiplayer_peer = peer
	
	loading_screen.show()

func _on_ip_address_text_changed(new_text):
	$UI/Control/Join.disabled = false

func _on_back_button_down():
	$UI/FailScreen.hide()
	loading_screen.hide()
