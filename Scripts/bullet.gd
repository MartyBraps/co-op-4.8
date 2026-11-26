extends Node3D

@onready var lifespan: Timer = $lifespan

@export var muzzle_velocity : float = 200.0
@export var life_time : float = 3.0
#DEBUG
@export var resolution : int = 3 # number of raycasts per arc

var barrel_basis : Basis
var gravity := 9.8
#var air_resistance #will help control arcs

var current_lifetime := 0.0
var current_interval := 0.0
var last_debug_pos

func _ready() -> void:
	if not is_multiplayer_authority(): set_physics_process(false)
	if is_multiplayer_authority():
		lifespan.wait_time = life_time
		global_basis = barrel_basis
	
func _physics_process(delta: float) -> void:
	## Raycast bullets with gravity and travel time that don't miss because of physics tickrate:
	## Every frame we: 
	## - set a new target for the raycast
	## - see if it hits anything
	## - if it hits something, get the hit normal and distance, then calculate the new angle and add the lost distance to the ricochet
	## - penetrable materials can be done as wells 
	## - if it hits something that can take damage, apply damage
	## - if no hit, continue on taking into account air resistance and gravity
	## we calculate the current "velocity" ourselves each frame
	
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
