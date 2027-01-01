extends Node
class_name PlayerAnimation


@export_category("References")

@export_group("Main References")
@export var player: multiplayer_player
@export var game_rig: Node3D
@export var skeleton_3d: Skeleton3D
@export var head: Node3D
@export var camera: Camera3D

@export_group("IK nodes")
@export var hands_twist_disperser : BoneTwistDisperser3D
@export var hands_copy_transform: CopyTransformModifier3D 
@export var upper_two_bone_ik: TwoBoneIK3D
@export var spine_look_at : LookAtModifier3D
@export var body_look_at : LookAtModifier3D
@export var head_look_at : LookAtModifier3D

@export_group("IK targets")
@export var aim_ray: RayCast3D
@export var default_aim_target : Marker3D
@export var body_look_target : Marker3D
@export var spring_look_target : Marker3D

@export_category("Animation Settings")
@export var look_damping : float = 1.0
@export var look_stiffness : float = 10.0
@export var hip_slack_degs : float = 90
@export var hip_rot_speed : float = 5.0

var look_last_pos : Vector3
var look_last_vel : Vector3

var weapon_last_pos : Vector3
var weapon_last_vel : Vector3

	
func ik_look_target_do_spring(delta):
	var spring_force: Vector3 = GlobalFunc.calc_spring_3d(spring_look_target.global_position, look_last_vel, body_look_target.global_position, look_stiffness, look_damping)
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
	
func hold_weapon(weapon : Firearm): #executes continuously while equipped_weapon = true, positions weapon relative to skeleton
	weapon.global_position = player.hand_position.global_position

func aim_down_sights(weapon : Firearm): #executes continuosly while aiming
	weapon.global_rotation = head.global_rotation
	camera.top_level = true
	camera.global_transform = weapon.ads_offset.global_transform
	camera.fov = 40.0
	# ideally we move the head to a new ADS pose
	# then we give the weapon a target position and rotation that make the scope align with the camera
	# we can just set it to the exact position and rotation for now and animate later
func un_ads():
	camera.top_level = false
	camera.position = Vector3.ZERO
	camera.fov = 80.0
	
func aim_from_hip(weapon : Firearm): #executes continuosly while aiming from hip
	var aim_point : Vector3
	aim_ray.force_raycast_update()
	if aim_ray.is_colliding():
		aim_point = aim_ray.get_collision_point()
	else: aim_point = default_aim_target.global_position
	weapon.look_at(aim_point)
	
	## DEBUG - adds debug mesh at aim_ray collision point
	#var children = self.get_children()
	#for child in children:
	#	child.queue_free()
	#var debug_mesh = CSGBox3D.new()
	#debug_mesh.size = Vector3(0.1,0.1,0.1)
	#debug_mesh.top_level = true
	#add_child(debug_mesh)
	#debug_mesh.global_position = aim_point
