extends Node3D
class_name World_3D

@onready var multiplayer_spawner: MultiplayerSpawner = $MultiplayerSpawner
@onready var player_spawner: PlayerSpawner = %PlayerSpawner
@onready var rb_weapon_spawner: MultiplayerSpawner = $RBWeaponSpawner
@onready var weapons: Node3D = $Weapons

func _ready() -> void:
	rb_weapon_spawner.set_multiplayer_authority(multiplayer.get_unique_id())
