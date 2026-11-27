extends Timer

@onready var bullet: Node3D = $".."

func _ready() -> void:
	wait_time = bullet.life_time
