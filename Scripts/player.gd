extends CharacterBody3D
class_name player_character

signal health_changed(health)

@onready var main : Main = $/root/Main
@onready var world_3d : World_3D = main.world_3d
@onready var camera: Camera3D = $head/Camera3D
@onready var nameplate: Label3D = $Nameplate
@onready var body_mesh: MeshInstance3D = $BodyMesh
@onready var hand_position: Marker3D = $head/Camera3D/HandPosition
@onready var aim: Marker3D = $head/Camera3D/Aim
@onready var hand_ray: RayCast3D = $head/Camera3D/HandRay

const SPEED = 5.0
const JUMP_VELOCITY = 4.5

@export var sensitivity := 0.5
@export var max_cam_pitch := 90.0
@export var throw_speed := 3.0
@export var FOV := 75.0
@export var FOV_scoped := 35.0

var mouse_x : float 
var mouse_y : float
var yrot : float
var pitch : float

var gun_equipped := false
var equipped_item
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
		set_process(false)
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
		
		
func _process(delta: float) -> void:

	if Input.is_action_just_pressed("pause menu"):
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	# basic mouse-look to rotate character body for Y and camera x rot for pitch
	rotation.y += yrot
	camera.rotation.x = clamp(camera.rotation.x + pitch, -deg_to_rad(max_cam_pitch), deg_to_rad(max_cam_pitch))
	yrot = 0.0
	pitch = 0.0
	
	if Input.is_action_just_pressed("shoot") and gun_equipped:
		shoot()
		
	if Input.is_action_just_pressed("interact"):
		interact()
	
	if Input.is_action_pressed("aim"): ##bad way to do it but for now it works
		if gun_equipped:
			equipped_item.position = lerp(equipped_item.position, aim.position, delta * 20.0)
			camera.fov = lerp(camera.fov, FOV_scoped, delta * 20.0)
	else:
		if gun_equipped:
			equipped_item.position = lerp(equipped_item.position, hand_position.position, delta * 10.0 )
			camera.fov = lerp(camera.fov, FOV, delta * 20.0)
			
	if Input.is_action_just_pressed("aim"):
		sensitivity = sensitivity * (FOV_scoped/FOV)
		aimed = true
		
	if Input.is_action_just_released("aim"):
		sensitivity = sensitivity / (FOV_scoped/FOV)
		aimed = false
	
	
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
	if hand_ray.is_colliding() and not equipped_item:
		var looking_at := hand_ray.get_collider()
		print("interacting with: ", looking_at, " ->", multiplayer.get_unique_id())
		if looking_at.is_in_group("weapon"):
			equip_weapon(looking_at)
	else:
		if gun_equipped and not aimed:
			drop_weapon(equipped_item)
			
	
func equip_weapon(weapon):
	if not weapon.equipped:
		equipped_item = weapon
		gun_equipped = true
		weapon.global_transform = hand_position.global_transform
		weapon.on_equipped.rpc(int(name))
	else:
		print("weapon already equipped by ", weapon.get_multiplayer_authority())
		
func drop_weapon(weapon):
	weapon.on_dropped.rpc(self)
	weapon.linear_velocity += -throw_speed * basis.z
	equipped_item = null
	gun_equipped = false
		
func shoot():
	if equipped_item and gun_equipped:
		equipped_item.shoot.rpc()
		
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
