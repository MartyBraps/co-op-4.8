extends MeshInstance3D

var parent : CharacterBody3D
var y_offset : float

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	parent = get_parent()
	y_offset = self.position.y

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	var parent_pos = parent.get_global_transform_interpolated().origin
	self.global_position = parent_pos + Vector3(0.0, y_offset, 0.0)
	
