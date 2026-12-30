extends Camera3D

@onready var head: Node3D = $".."
@onready var skeleton_3d: Skeleton3D = $"../../GameRig/Armature/Skeleton3D"
@onready var camera_target: Marker3D = $"../camera_target"
@onready var spring_look_target: Marker3D = $"../spring_look_target"

func _ready() -> void:
	if !is_multiplayer_authority(): set_process(false)
	
func _on_skeleton_3d_skeleton_updated() -> void:
	var head_bone : int = skeleton_3d.find_bone("Head")
	var head_local_transform : Transform3D = skeleton_3d.get_bone_global_pose(head_bone)
	var head_global_transform : Transform3D = skeleton_3d.global_transform * head_local_transform
	var head_global_pos : Vector3 = head_global_transform.origin

	self.global_position = head_global_pos
	
func _process(delta: float) -> void: # we're rotating the head in process, so to keep up with it rotationally we need to rotate the camera in process
	#self.look_at(camera_target.global_position)
	self.global_rotation = head.global_rotation
