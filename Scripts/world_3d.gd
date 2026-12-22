extends Node3D
class_name World_3D

@onready var multiplayer_spawner: MultiplayerSpawner = $MultiplayerSpawner
@onready var player_spawner: PlayerSpawner = %PlayerSpawner
@onready var weapon_spawner: MultiplayerSpawner = $WeaponSpawner
@onready var weapons: Node3D = $Weapons
