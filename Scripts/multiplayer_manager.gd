extends Node
class_name MultiplayerManager

@onready var main: Main = $".."
@onready var gui: GUI = main.gui
@onready var world_2d: Node2D = main.world_2d
@onready var world_3d: World_3D = main.world_3d

@onready var multiplayer_spawner: MultiplayerSpawner = world_3d.multiplayer_spawner
@onready var player_spawner: PlayerSpawner = world_3d.player_spawner
@onready var spawn_radius := player_spawner.spawn_radius

@onready var hud: Control = gui.hud
@onready var health_bar: ProgressBar = gui.health_bar
@onready var multiplayer_id: Label = gui.multiplayer_id

const MAIN_MENU = preload("uid://s0b7qr02i5km")
const PLAYER = preload("uid://d1cja727da4vw")
@export var use_steam:= false

var lobby_id : int = 0
var steam_peer : SteamMultiplayerPeer

#ENET
var enet_peer := ENetMultiplayerPeer.new()
var PORT := 9999
var IP_ADDRESS := '127.0.0.1' #localhost

var main_menu : Control

func _ready() -> void:
	#add main menu to tree
	main_menu =  MAIN_MENU.instantiate()
	gui.add_child(main_menu)
	#connect main menu signals to main functions
	main_menu.host_button.connect(on_host_button_pressed)
	main_menu.join_button.connect(join)
	multiplayer_spawner.spawned.connect(_on_multiplayer_spawner_spawned)
	_ready_steam()
	
func host(): 
	#only connect add/remove player functions if is host
	multiplayer.peer_connected.connect(add_player)
	multiplayer.peer_disconnected.connect(remove_player)
	add_player(1)
	main_menu.hide()
	hud.show()
	#DEBUG
	multiplayer_id.refresh()
	if use_steam == false:
		print("use_steam == false. Hosting with Enet")
		enet_peer.create_server(PORT)
		multiplayer.multiplayer_peer = enet_peer
	else: 
		host_steam()
		
func join(text_input):
	multiplayer.connected_to_server.connect(func(): main_menu.hide())
	multiplayer.connected_to_server.connect(func(): hud.show())
	#DEBUG
	multiplayer.connected_to_server.connect(func(): multiplayer_id.refresh())
	
	if use_steam == false:
		if text_input:
			print("manual IP entry doesn't work right now")
		enet_peer.create_client(IP_ADDRESS, PORT)
		multiplayer.multiplayer_peer = enet_peer
	else:
		get_friends_in_lobbies()
	
	
func add_player(peer_id: int):
	var new_player = PLAYER.instantiate()
	new_player.name = str(peer_id)
	
	var rand_x = randf_range(-spawn_radius, spawn_radius)
	var rand_z = randf_range(-spawn_radius, spawn_radius)
	
	new_player.position = Vector3(rand_x, 1.0, rand_z)
	player_spawner.add_child(new_player, true)
	
	if new_player.is_multiplayer_authority():
		new_player.health_changed.connect(gui.update_health_bar) #connects health changed and health bar for only multiplayer authority
	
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
	for i in range(0, Steam.getFriendCount()):
		var steam_id: int = Steam.getFriendByIndex(i, Steam.FRIEND_FLAG_IMMEDIATE)
		var game_info: Dictionary = Steam.getFriendGamePlayed(steam_id)
		
		if game_info and game_info.id == Steam.getAppID() and game_info.lobby != 0:
			var new_button = Button.new()
			new_button.text = Steam.getFriendPersonaName(steam_id)
			new_button.add_theme_font_size_override('font-size', 24)
			new_button.pressed.connect(join_steam.bind(game_info.lobby))
			main_menu.lobby_list.add_child(new_button)
	
func remove_player(peer_id: int):
	for spawn_child in player_spawner.get_children():
		if spawn_child.name == str(peer_id):
			spawn_child.queue_free()
	
func join_steam(steam_lobby_id: int):
	Steam.joinLobby(steam_lobby_id)
	Steam.lobby_joined.connect(on_steam_joined)

func host_steam():
	Steam.createLobby(Steam.LobbyType.LOBBY_TYPE_PUBLIC)
	Steam.lobby_created.connect(on_steam_created)
	
func on_steam_joined(steam_lobby_id: int, _permissions: int, _locked: bool, _response: int):
	steam_peer.create_client(Steam.getLobbyOwner(steam_lobby_id))
	multiplayer.multiplayer_peer = steam_peer

func on_steam_created(result: int, _lobby_id: int):
	if result == Steam.Result.RESULT_OK:
		steam_peer.create_host()
		multiplayer.multiplayer_peer = steam_peer

func on_host_button_pressed():
	host()
	
func _on_multiplayer_spawner_spawned(node: Node) -> void: #connects health changed and health bar for everyone except multiplayer authority
	if node.is_multiplayer_authority():
		node.health_changed.connect(gui.update_health_bar)
		print("connected ", node, " to gui.update_health_bar")
