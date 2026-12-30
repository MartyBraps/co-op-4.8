extends CharacterBody3D
class_name multiplayer_player

signal health_changed(health)

@onready var main : Main = $/root/Main
@onready var world_3d : World_3D = main.world_3d
@onready var player_animation: PlayerAnimation = $PlayerAnimation
@onready var player_input: PlayerInput = $PlayerInput

@onready var camera: player_camera = $head/Camera3D
@onready var nameplate: Label3D = $Nameplate
@onready var hand_position: Marker3D = $head/Camera3D/HandPosition
@onready var aim: Marker3D = $head/Camera3D/Aim
@onready var hand_ray: RayCast3D = $head/Camera3D/HandRay
@onready var head: Node3D = $head
@onready var camera_target: Marker3D = $head/camera_target

const SPEED = 10.0
const JUMP_VELOCITY = 4.5

@export var head_offset := Vector3(0.0,1.7,0.0)
@export var sensitivity := 1.0
@export var max_cam_pitch := 75.0

var mouse_x : float 
var mouse_y : float
var yrot : float
var pitch : float
var dead := false

var gun_equipped := false
#var equipped_item
var equipped_weapon : Firearm
var aimed := false

var health : int = 100


func _enter_tree() -> void:
	set_multiplayer_authority(name.to_int())
	
func _ready() -> void:

	if is_multiplayer_authority():
		camera.make_current()
		nameplate.text = str(multiplayer.get_unique_id())
		nameplate.text = Steam.getPersonaName()
		
	else: 
		camera.clear_current()
		
func _process(delta: float) -> void:
	
	if not is_multiplayer_authority(): return
	
	head.global_position = self.global_position + head_offset #moves head node to player
	mouse_look() #rotates head based on mouse movement
	camera.face_target() #matches camera rotation to head rotation
	
	player_animation.ik_follow_look(delta) 
	player_animation.ik_hips_rotation()
	camera.cam_to_head() # moves camera to head bone of skeleton
	

	## convert all this to use the player input system
	if Input.is_action_just_pressed("pause menu"):
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		
	if Input.is_action_just_pressed("interact"):
		interact()
		
	if Input.is_action_just_pressed("drop object"):
		if gun_equipped:
			drop_weapon()
		
	if Input.is_action_just_pressed("shoot"):
		if equipped_weapon:
			shoot()
##DEBUG
	if Input.is_action_just_pressed("debug_test"):
		print("no debug test function rn")


func _physics_process(delta: float) -> void:
	
	if is_multiplayer_authority():

		default_movement(delta) #moves player which in turn moves skeleton which is parented to it
	
		
	
	
	

func _unhandled_input(event: InputEvent) -> void:
	if not is_multiplayer_authority(): return
		
	player_input.capture_mouse(event)
	player_input.get_mouse_motion(event)

func interact():
	hand_ray.force_raycast_update()
	if hand_ray.is_colliding() and not equipped_weapon:
		var looking_at := hand_ray.get_collider()
		print("trying to interact with: ", looking_at, " ->", multiplayer.get_unique_id())
		if looking_at is RB_Firearm:
			var gun_type : String = looking_at.firearm_dict.find_key(looking_at.type)
			print("gun type: ", gun_type)
			equip_weapon.rpc(gun_type)
			looking_at.set_multiplayer_authority(int(name))
			looking_at.remove.rpc()
			
@rpc("authority","call_local")
func equip_weapon(weapon : String):
	var weapon_scene = RBFirearmScript.firearm_dict[weapon]
	var new_weapon : Firearm = weapon_scene.instantiate()
	new_weapon.set_multiplayer_authority(int(name))
	print("new weapon is ", new_weapon)
	hand_position.add_child(new_weapon, true)
	equipped_weapon = new_weapon
	player_animation.ik_hold(equipped_weapon)
	gun_equipped = true
	print("adding ", new_weapon, " to hands")
	
func drop_weapon():
	if hand_position.get_child(0) is Firearm:
		var weapon : Firearm = hand_position.get_child(0)
		print("trying to drop ", weapon.name)
		spawn_dropped_weapon.rpc_id(1, str(weapon.name),weapon.global_position, weapon.global_rotation) #server side for world spawns
		
	for child in hand_position.get_children():
		child.remove.rpc()
	print("removed ", equipped_weapon.name, "  from hands")
	player_animation.ik_drop()
	equipped_weapon = null
	gun_equipped = false	

@rpc("any_peer","call_local")
func spawn_dropped_weapon(weapon: String, held_global_position : Vector3, held_global_rotation : Vector3):
	var weapon_scene = FirearmScript.proxy_dict[weapon] #uses global script to access dict
	var new_weapon : RB_Firearm = weapon_scene.instantiate() #uses class_name
	new_weapon.set_multiplayer_authority(1)
	world_3d.weapons.add_child(new_weapon, true)
	print("held global position is: ", held_global_position)
	new_weapon.global_position = held_global_position
	new_weapon.global_rotation = held_global_rotation
	
func shoot():
	equipped_weapon.shoot.rpc()

@rpc("any_peer", "call_local")
func receive_damage():
	health -= 45
	health_changed.emit(health)
	print("health: ", health, " ->", multiplayer.get_unique_id())
	if health <= 0:
		print(multiplayer.get_unique_id(), " aka ", nameplate.text, " is dead. ->", multiplayer.get_unique_id())
		dead = true
		health = 100
		health_changed.emit(health)
		respawn()
		
func mouse_look():
	# basic mouse-look to rotate character body for Y and camera x rot for pitch
	head.global_rotation.y += player_input.yrot
	head.global_rotation.x = clamp(head.rotation.x + player_input.pitch, -deg_to_rad(max_cam_pitch), deg_to_rad(max_cam_pitch))
	#prevents last input from persisting when there is no mouse motion
	player_input.yrot = 0.0
	player_input.pitch = 0.0
	
func respawn():
	global_position = Vector3(0.0, 1.0, 0.0)
	reset_physics_interpolation()
	
func default_movement(delta):
	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		
	var input_dir := Input.get_vector("left", "right", "forward", "back")
	var direction := Vector3(input_dir.x, 0, input_dir.y).rotated(Vector3.UP, head.global_rotation.y)
	
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()
