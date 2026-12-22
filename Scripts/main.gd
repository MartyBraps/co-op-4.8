extends Node
class_name Main

@onready var gui: Control = $GUI
@onready var world_2d: Node2D = $World2D
@onready var world_3d: Node3D = $World3D

func _ready() -> void:
	var multiplayer_node = MultiplayerManager.new()
	add_child(multiplayer_node, true)
