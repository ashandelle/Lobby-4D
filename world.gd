extends Node4D

const port = 7283

const publicIP = "50.53.12.103"

var peer = ENetMultiplayerPeer.new()

@export var player_scene : PackedScene

@onready var ui = $UI

@onready var ip_line = $UI/Control/IPAddress

func _ready():
	ip_line.text = "localhost"

func _on_host_pressed():
	peer.create_server(port)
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
	print("attempted to remove player")
	if is_instance_valid(get_node(str(id))):
		get_node(str(id)).queue_free()

func hide_ui():
	ui.visible = false

func _on_join_pressed():
	peer.create_client(ip_line.text, port)
	multiplayer.multiplayer_peer = peer
	hide_ui()
