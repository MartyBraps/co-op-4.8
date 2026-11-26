extends Node3D

@onready var lifespan: Timer = $lifespan

@export var muzzle_velocity : float = 200.0
@export var life_time : float = 3.0

var barrel_basis : Basis
var gravity := 9.8
var air_resistance : float
var mass : float
var owner_ID : int

var last_pos : Vector3
var current_speed : float
var current_lifetime := 0.0
var current_interval := 0.0
#DEBUG
@export var resolution : int = 3 # number of raycasts per arc
var last_debug_pos

func _ready() -> void:
	if not is_multiplayer_authority(): set_physics_process(false)
	if is_multiplayer_authority():
		lifespan.wait_time = life_time
		global_basis = barrel_basis
	
func _physics_process(delta: float) -> void:

	current_lifetime += delta
	var raycast = RayCast3D.new()
	var target = -barrel_basis.z * muzzle_velocity * delta
	var grav_velocity = gravity * current_lifetime
	target.y -= grav_velocity * delta #add gravity
	add_child(raycast)
	raycast.global_transform.origin = self.global_transform.origin
	raycast.target_position = target
	
	#DEBUG
	if current_lifetime - current_interval > life_time/resolution:
		DebugDraw.draw_line(last_debug_pos, self.global_position, Color.RED)
		current_interval += life_time/resolution
		last_debug_pos = self.global_position
	#END DEBUG
	
	if raycast.is_inside_tree():
		raycast.force_raycast_update()

		if raycast.is_colliding():
			print("collided")
			print(raycast.get_collider())
			#DEBUG
			DebugDraw.draw_line(last_debug_pos, raycast.get_collision_point(), Color.GOLDENROD)
			#END DEBUG
			call_deferred("queue_free")
			
	global_transform.origin += target

func _on_lifespan_timeout() -> void:
	call_deferred("queue_free")
