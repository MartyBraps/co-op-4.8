extends Node
class_name PlayerAnimation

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
@onready var r_hand_target: Marker3D = $"../GameRig/Armature/upper_body_targets/r_hand_target"
@onready var l_hand_target: Marker3D = $"../GameRig/Armature/upper_body_targets/l_hand_target"

@export var ik_target : Marker3D
@export var look_damping : float = 0.5
@export var look_stiffness : float = 10.0
@export var hip_slack_degs : float = 90
@export var hip_rot_speed : float = 5.0

var look_last_pos : Vector3
var look_last_vel : Vector3

var weapon_last_pos : Vector3
var weapon_last_vel : Vector3


func _ready() -> void:
	ik_drop()
	
func _physics_process(delta: float) -> void:
	if player.equipped_weapon:
		weapon_hold(player.equipped_weapon)

	ik_follow_look(delta)
	ik_hips_rotation(delta)
	

	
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
	armature.global_rotation.y = head.global_rotation.y
		
	
func ik_hold(object): #executes once on item pick up
	if object.l_hand:
		upper_two_bone_ik.set_target_node(1, object.l_hand.get_path())
		hands_copy_transform.set_reference_node(1, object.l_hand.get_path())
	upper_two_bone_ik.set_target_node(0, object.r_hand.get_path())	
	hands_copy_transform.set_reference_node(0, object.r_hand.get_path())
	
	upper_two_bone_ik.influence = 1.0
	hands_copy_transform.influence = 1.0
	
func weapon_hold(object : Firearm): # for use in process function while an item is held
	object.global_position = player.hand_position.global_position # this lags behind by a frame compared to the character's position
	object.look_at(camera_target.global_position)
	
func ik_drop(): #executes once on item drop
	upper_two_bone_ik.influence = 0.0
	hands_copy_transform.influence = 0.0
	
func ik_walk():
	pass

func ik_aim_down_sights(): #executes continuosly while aiming
	pass
	
func ik_aim_from_hip(): #executes continuosly while aiming from hip
	pass
