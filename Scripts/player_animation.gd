extends Node

@onready var player: multiplayer_player = $".."
@onready var game_rig: Node3D = $"../GameRig"
@onready var upper_two_bone_ik: TwoBoneIK3D = $"../GameRig/Armature/Skeleton3D/UpperTwoBoneIK"
@onready var hands_copy_transform: CopyTransformModifier3D = $"../GameRig/Armature/Skeleton3D/HandsCopyTransform"
@onready var camera_target: Marker3D = $"../head/camera_target"
@onready var upper_body_targets: Node3D = $"../GameRig/Armature/upper_body_targets"
@onready var head: Node3D = $"../head"
@onready var skeleton_3d: Skeleton3D = $"../GameRig/Armature/Skeleton3D"
@onready var camera: Camera3D = $"../head/Camera3D"
@onready var armature: Node3D = $"../GameRig/Armature"

@export var ik_target : Marker3D
@export var look_damping : float = 0.11
@export var look_stiffness : float = 2.0
@export var hip_slack_degs : float = 90
@export var hip_rot_speed : float = 5.0

var hips_moving

var look_last_pos : Vector3
var look_last_vel : Vector3

func _process(delta: float) -> void:
	game_rig.global_position = player.get_global_transform_interpolated().origin
	ik_follow_look(delta)
	ik_hips_rotation(delta)
	
	if player.equipped_weapon:
		upper_two_bone_ik.influence = 1.0
		hands_copy_transform.influence = 1.0
		ik_hold()
	else:
		upper_two_bone_ik.influence = 0.0
		hands_copy_transform.influence = 0.0
		

	
func ik_follow_look(delta):
	var spring_force: Vector3 = GlobalFunc.calc_spring_3d(ik_target.global_position, look_last_vel, camera_target.global_position, look_stiffness, look_damping)
	look_last_pos = ik_target.global_position
	var new_vel = (spring_force + look_last_vel)
	ik_target.global_position += new_vel * delta
	look_last_vel = GlobalFunc.calc_vel_3d(ik_target.global_position, look_last_pos, delta)
	#
	upper_body_targets.global_position = camera.global_position
	upper_body_targets.look_at(ik_target.global_position)
	
func ik_hips_rotation(delta):
	if abs(armature.global_rotation_degrees.y - head.global_rotation_degrees.y) > hip_slack_degs:
		hips_moving = true
	if abs(armature.global_rotation_degrees.y - head.global_rotation_degrees.y) < 0.1:
		hips_moving = false
	
	if hips_moving: 
		armature.global_rotation.y = rotate_toward(armature.global_rotation.y, head.global_rotation.y, delta * hip_rot_speed)
		
	#var pelvis : int = skeleton_3d.find_bone("pelvis")
	#var pelvis_transform : Transform3D = skeleton_3d.get_bone_global_pose(pelvis)
	#var pelvis_global_transform : Transform3D = skeleton_3d.global_transform * pelvis_transform
	#var pelvis_yrot : float = pelvis_global_transform.basis.get_euler().y
	#
	
func ik_hold():
	pass
	
func ik_walk():
	pass
