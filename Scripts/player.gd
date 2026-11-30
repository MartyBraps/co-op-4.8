extends CharacterBody3D

signal health_changed(health)

@onready var camera: Camera3D = $head/Camera3D
@onready var nameplate: Label3D = $Nameplate
@onready var body_mesh: MeshInstance3D = $BodyMesh
@onready var hand_position: Marker3D = $head/Camera3D/HandPosition
@onready var hand_ray: RayCast3D = $head/Camera3D/HandRay

const SPEED = 5.0
const JUMP_VELOCITY = 4.5

@export var sensitivity := 1.0
@export var max_cam_pitch := 90.0

var mouse_x : float 
var mouse_y : float
var yrot : float
var pitch : float

var gun_equipped := false
var equipped_item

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
		
		
func _process(_delta: float) -> void:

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
	if hand_ray.is_colliding():
		var looking_at := hand_ray.get_collider()
		print("interacting with: ", looking_at, " ->", multiplayer.get_unique_id())
		if looking_at.is_in_group("weapon"):
			equip_weapon(looking_at)
	
func equip_weapon(weapon):
	if not weapon.equipped:
		equipped_item = weapon
		gun_equipped = true
		weapon.on_equipped.rpc(int(name))

func shoot():
	equipped_item.shoot.rpc()
		
@rpc("any_peer", "call_local")
func receive_damage():
	health -= 50
	health_changed.emit(health)
	print("health: ", health, " ->", multiplayer.get_unique_id())
	if health <= 0:
		print(multiplayer.get_unique_id(), " aka ", nameplate.text, " is dead. ->", multiplayer.get_unique_id())
		global_position = Vector3(0.0, 1.0, 0.0)
		health = 100
		health_changed.emit(health)
