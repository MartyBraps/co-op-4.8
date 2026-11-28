extends CharacterBody3D

signal health_changed(health)

@onready var camera: Camera3D = $head/Camera3D
@onready var bullet_spawnpoint: Marker3D = $head/Camera3D/BulletSpawnpoint
@onready var nameplate: Label3D = $Nameplate
@onready var body_mesh: MeshInstance3D = $BodyMesh

const BULLET = preload("uid://dgpbmhwobf5ik")

const SPEED = 5.0
const JUMP_VELOCITY = 4.5

@export var sensitivity := 1.0
@export var max_cam_pitch := 90.0

var mouse_x : float 
var mouse_y : float
var yrot : float
var pitch : float

var gun_equipped : bool
var equipped_item : PackedScene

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
	
	if Input.is_action_just_pressed("shoot"):
		shoot.rpc()

func _physics_process(delta: float) -> void:

	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector("left", "right", "forward", "back")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()

@rpc("call_local")
func shoot():
	var bullet := BULLET.instantiate()
	bullet.owner_ID = int(name)
	bullet.top_level = true
	bullet.barrel_basis = bullet_spawnpoint.global_basis #need to assign basis before adding bullet to tree
	get_tree().root.get_child(0).add_child(bullet)
	bullet.global_position = bullet_spawnpoint.global_position # move bullet to barrel end
	#DEBUG
	bullet.last_debug_pos = bullet_spawnpoint.global_position
	# needs to happen out here because we move the bullet to it's spawn after _ready()

@rpc("call_local")
func receive_damage():
	health -= 50
	health_changed.emit(health)
	print("health: ", health)
	if health <= 0:
		print(multiplayer.get_unique_id(), " aka ", nameplate.text, " is dead")
		global_position = Vector3(0.0, 1.0, 0.0)
		health = 100
		health_changed.emit(health)
