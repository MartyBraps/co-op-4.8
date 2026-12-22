extends CharacterBody3D
class_name multiplayer_player

signal health_changed(health)

@onready var main : Main = $/root/Main
@onready var world_3d : World_3D = main.world_3d
@onready var camera: Camera3D = $head/Camera3D
@onready var nameplate: Label3D = $Nameplate
@onready var hand_position: Marker3D = $head/Camera3D/HandPosition
@onready var aim: Marker3D = $head/Camera3D/Aim
@onready var hand_ray: RayCast3D = $head/Camera3D/HandRay
@onready var hand_container: Node3D = $HandContainer

const SPEED = 5.0
const JUMP_VELOCITY = 4.5

@export var sensitivity := 0.5
@export var max_cam_pitch := 90.0

var mouse_x : float 
var mouse_y : float
var yrot : float
var pitch : float

const RB_SNIPER = preload("uid://dx8wwkr8s5kin")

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
		# disable if not mp authority
		set_physics_process(false)
		set_process_unhandled_input(false)
		
func _unhandled_input(event: InputEvent) -> void:

	if event is InputEventMouseButton and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		mouse_x = event.get_relative().x
		mouse_y = event.get_relative().y
		yrot = - mouse_x * sensitivity * 0.001
		pitch = - mouse_y * sensitivity * 0.001
		
		
func _process(_delta: float) -> void:
	
	if equipped_weapon and hand_container.get_child(0): #holding weapon logic needs to happen locally and on peers
		if gun_equipped:
			hand_container.global_transform = hand_position.global_transform
	
	if not is_multiplayer_authority(): #skip everything else if not multiplayer authority
		return
		
	if Input.is_action_just_pressed("pause menu"):
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	# basic mouse-look to rotate character body for Y and camera x rot for pitch
	rotation.y += yrot
	camera.rotation.x = clamp(camera.rotation.x + pitch, -deg_to_rad(max_cam_pitch), deg_to_rad(max_cam_pitch))
	yrot = 0.0
	pitch = 0.0

	if Input.is_action_just_pressed("interact"):
		interact()
		
	if Input.is_action_just_pressed("drop object"):
		if gun_equipped:
			drop_weapon()
		
	if Input.is_action_just_pressed("shoot"):
		if equipped_weapon:
			shoot()
###
	if Input.is_action_just_pressed("debug_test"):
		test_spawn.rpc_id(1) #only the server can/should spawn stuff so we use rpc_id(1) to do that
		
@rpc("any_peer", "call_local")
func test_spawn():
	var test_gun = RB_SNIPER.instantiate()
	world_3d.weapons.add_child(test_gun, true)
###

func _physics_process(delta: float) -> void:

	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var input_dir := Input.get_vector("left", "right", "forward", "back")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()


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
	var weapon_scene = RbFirearm.firearm_dict[weapon]
	var new_weapon : Firearm = weapon_scene.instantiate()
	new_weapon.set_multiplayer_authority(int(name))
	print("new weapon is ", new_weapon)
	hand_container.add_child(new_weapon, true)
	equipped_weapon = new_weapon
	gun_equipped = true
	print("adding ", new_weapon, " to hands")
	
func drop_weapon():
	if hand_container.get_child(0) is Firearm:
		var weapon : Firearm = hand_container.get_child(0)
		print("trying to drop ", weapon.name)
		spawn_dropped_weapon.rpc_id(1, str(weapon.name),weapon.global_position, weapon.global_rotation) #server side for world spawns
		
	for child in hand_container.get_children():
		child.remove.rpc()
	print("removed ", equipped_weapon.name, "  from hands")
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
		global_position = Vector3(0.0, 1.0, 0.0)
		health = 100
		health_changed.emit(health)
