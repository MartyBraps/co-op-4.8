extends Camera3D
class_name player_camera

@onready var head: Node3D = $".."
@onready var skeleton_3d: Skeleton3D = $"../../GameRig/Armature/Skeleton3D"
@onready var camera_target: Marker3D = $"../camera_target"
@onready var spring_look_target: Marker3D = $"../spring_look_target"

@export var vertical_offset : float = 0.2
@export var horizontal_offset : float = 0.1

var head_global_pos : Vector3
var head_up_dir : Vector3
var head_forward_dir : Vector3

func _ready() -> void:
	if !is_multiplayer_authority(): set_process(false)
	
func _on_skeleton_3d_skeleton_updated() -> void:
	var head_bone : int = skeleton_3d.find_bone("Head")
	var head_local_transform : Transform3D = skeleton_3d.get_bone_global_pose(head_bone)
	var head_global_transform : Transform3D = skeleton_3d.global_transform * head_local_transform
	head_global_pos = head_global_transform.origin
	head_up_dir = head_global_transform.basis.y
	head_forward_dir = head_global_transform.basis.z
	
	cam_to_head()
	
func cam_to_head():
	self.global_position = head_global_pos + vertical_offset * head_up_dir + horizontal_offset * head_forward_dir
	
func face_target():
	self.global_rotation = head.global_rotation
