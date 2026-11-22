extends Node3D

const MAIN_MENU = preload("uid://s0b7qr02i5km")

var lobby_id : int = 0
var peer : SteamMultiplayerPeer	
@export var player_scene: PackedScene
var is_host : bool = false
var is_joining : bool = false

func _ready() -> void:
	print("Steam initialized:", Steam.steamInit(480, true))
	Steam.initRelayNetworkAccess()
	Steam.lobby_created.connect(_on_lobby_created) #connects the steam lobby_created function to our _on_lobby_created function
	Steam.lobby_joined.connect(_on_lobby_joined) #connects the steam lobby_joined function to our _on_lobby_joined function
	
	#add main menu to tree
	var main_menu =  MAIN_MENU.instantiate()
	add_child(main_menu)
	#connect main menu signals to main functions
	main_menu.host_button.connect(on_host_button_pressed)
	main_menu.join_button.connect(on_join_button_pressed)
	
func host_lobby(): 
	Steam.createLobby(Steam.LobbyType.LOBBY_TYPE_PUBLIC, 16)
	is_host = true

func _on_lobby_created(result: int, lobby_id: int):
	if result == Steam.Result.RESULT_OK:
		self.lobby_id = lobby_id
		
		peer = SteamMultiplayerPeer.new()
		peer.server_relay = true
		peer.create_host()
		
		multiplayer.multiplayer_peer = peer
		multiplayer.peer_connected.connect(_add_player)
		multiplayer.peer_disconnected.connect(_remove_player)
		_add_player() #adds player for host when creating a lobby
		
		print("lobby created, lobby ID: ", lobby_id)
		
func join_lobby(lobby_id : int):
	is_joining = true
	Steam.joinLobby(lobby_id)
	
func _on_lobby_joined(lobby_id : int, permissions : int, locked : bool, response : int):
	
	if !is_joining: return
	
	print("joining lobby with ID: ", lobby_id)
	
	self.lobby_id = lobby_id
	peer = SteamMultiplayerPeer.new()
	peer.server_relay = true
	peer.create_client(Steam.getLobbyOwner(lobby_id))
	multiplayer.multiplayer_peer = peer
	
	is_joining = false
		
func _add_player(id: int = 1):
	var player = player_scene.instantiate()
	player.name = str(id)
	call_deferred("add_child", player)
	
func _remove_player(id: int):
	if !self.has_node(str(id)):
		return
		
	self.get_node(str(id)).queue_free()
	
func on_host_button_pressed():
	print("world script is connected to mm script")
	host_lobby()
	
func on_join_button_pressed(id_prompt : String):
	print("world script is connected to mm script")
	print("id input is: ", id_prompt)
	join_lobby(id_prompt.to_int())
