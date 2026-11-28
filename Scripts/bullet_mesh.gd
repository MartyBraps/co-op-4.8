extends Node3D

@onready var bullet: Node3D = $".."

func _ready() -> void:
	basis = bullet.barrel_basis
	show()

func _process(_delta: float) -> void:
	basis = Basis.looking_at(bullet.current_direction)
