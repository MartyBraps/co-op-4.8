extends Node
class_name PlayerAnimation

@onready var player: multiplayer_player = $".."
@onready var game_rig: Node3D = $"../GameRig"
@onready var upper_two_bone_ik: TwoBoneIK3D = $"../GameRig/Armature/Skeleton3D/UpperTwoBoneIK"
@onready var hands_copy_transform: CopyTransformModifier3D = $"../GameRig/Armature/Skeleton3D/HandsCopyTransform"
@onready var head: Node3D = $"../head"
@onready var skeleton_3d: Skeleton3D = $"../GameRig/Armature/Skeleton3D"
@onready var camera: Camera3D = $"../head/Camera3D"

@export var camera_target : Marker3D
@export var spring_look_target : Marker3D
@export var look_damping : float = 1.0
@export var look_stiffness : float = 10.0
@export var hip_slack_degs : float = 90
@export var hip_rot_speed : float = 5.0

var look_last_pos : Vector3
var look_last_vel : Vector3

var weapon_last_pos : Vector3
var weapon_last_vel : Vector3

	
func ik_look_target_do_spring(delta):
	var spring_force: Vector3 = GlobalFunc.calc_spring_3d(spring_look_target.global_position, look_last_vel, camera_target.global_position, look_stiffness, look_damping)
	look_last_pos = spring_look_target.global_position
	var new_vel = (spring_force + look_last_vel)
	spring_look_target.global_position += new_vel * delta
	look_last_vel = GlobalFunc.calc_vel_3d(spring_look_target.global_position, look_last_pos, delta)

func ik_hips_rotation():
	game_rig.global_rotation.y = head.global_rotation.y
	
func ik_hold(object): #executes once on item pick up
	if object.l_hand:
		upper_two_bone_ik.set_target_node(1, object.l_hand.get_path())
		upper_two_bone_ik.set_pole_node(1, object.l_pole.get_path())
		hands_copy_transform.set_reference_node(1, object.l_hand.get_path())
	upper_two_bone_ik.set_target_node(0, object.r_hand.get_path())
	upper_two_bone_ik.set_pole_node(0, object.r_pole.get_path())
	hands_copy_transform.set_reference_node(0, object.r_hand.get_path())
	
	upper_two_bone_ik.influence = 1.0
	hands_copy_transform.influence = 1.0
	
func ik_drop(): #executes once on item drop
	upper_two_bone_ik.influence = 0.0
	hands_copy_transform.influence = 0.0
	
func ik_walk():
	pass

func ik_aim_down_sights(): #executes continuosly while aiming
	pass
	
func ik_aim_from_hip(weapon : Firearm): #executes continuosly while aiming from hip
	weapon.look_at(spring_look_target.global_position)
