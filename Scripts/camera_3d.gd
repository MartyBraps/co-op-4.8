extends Camera3D

@onready var head: Node3D = $".."

func _ready() -> void:
	if !is_multiplayer_authority(): set_process(false)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	self.position = head.get_global_transform_interpolated().origin
	self.global_rotation.y = head.get_global_transform_interpolated().basis.get_euler().y
