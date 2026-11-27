extends Node3D

const MAIN_MENU = preload("uid://s0b7qr02i5km")

@export var player_scene: PackedScene
@onready var player_spawner: Marker3D = %PlayerSpawner

var use_steam:= false

var lobby_id : int = 0
var steam_peer : SteamMultiplayerPeer

#ENET
var enet_peer := ENetMultiplayerPeer.new()
var PORT := 9999
var IP_ADDRESS := '127.0.0.1' #localhost
var spawn_radius := 5.0

var is_host : bool = false
var is_joining : bool = false
var main_menu : Control

func _ready() -> void:
	#add main menu to tree
	main_menu =  MAIN_MENU.instantiate()
	add_child(main_menu)
	#connect main menu signals to main functions
	main_menu.host_button.connect(on_host_button_pressed)
	main_menu.join_button.connect(on_join_button_pressed)
	_ready_steam()
	
func host(): 
	#only connect add/remove player functions if is host
	multiplayer.peer_connected.connect(add_player)
	multiplayer.peer_disconnected.connect(remove_player)
	add_player(1)
	main_menu.hide()
	if use_steam == false:
		enet_peer.create_server(PORT)
		multiplayer.multiplayer_peer = enet_peer
	else: 
		host_steam()
		
func join():
	multiplayer.connected_to_server.connect(func(): main_menu.hide())
	if use_steam == false:
		enet_peer.create_client(IP_ADDRESS, PORT)
		multiplayer.multiplayer_peer = enet_peer
	else:
		get_friends_in_lobbies()
	
	
func add_player(peer_id: int):
	var new_player = player_scene.instantiate()
	new_player.name = str(peer_id)
	
	var rand_x = randf_range(-spawn_radius, spawn_radius)
	var rand_z = randf_range(-spawn_radius, spawn_radius)
	
	new_player.position = Vector3(rand_x, 1.0, rand_z)
	player_spawner.add_child(new_player, true)
	
func _ready_steam():
	var is_steam_init = Steam.steamInit(480, true) # 480 SPACEWAR
	if is_steam_init == false:
		push_warning("Steam not init")
	else:
		prints("Steam is init: ", is_steam_init)
		Steam.initRelayNetworkAccess()
		steam_peer = SteamMultiplayerPeer.new()
		steam_peer.server_relay = true
		main_menu.join.text = 'Refresh'
		
func get_friends_in_lobbies():
	main_menu.lobby_list.get_children().all(func(node: Node): node.queue_free())
	#https://youtu.be/0OeXhuojkyQ?si=CTFIHSupGqUOHO4k&t=561
	
func remove_player():
	pass
	
func host_steam():
	pass

func on_host_button_pressed():
	print("world script is connected to mm script")
	host()
	
func on_join_button_pressed(id_prompt : String):
	print("world script is connected to mm script")
	print("id input is: ", id_prompt)
