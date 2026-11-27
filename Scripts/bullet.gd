extends Node3D

@onready var lifespan: Timer = $lifespan

@export var muzzle_speed : float = 20.0
@export var life_time : float = 3.0

var raycast : RayCast3D
var barrel_basis : Basis
var gravity := 9.8
var air_resistance : float
var mass : float
var owner_ID : int

var last_pos : Vector3
var current_speed : float
var current_direction : Vector3
var current_lifetime := 0.0
var current_interval := 0.0
#DEBUG
@export var resolution : int = 16 # number of debug-lines per arc
var last_debug_pos

func _ready() -> void:
	if not is_multiplayer_authority(): set_physics_process(false)
	if is_multiplayer_authority():
		
		current_direction = barrel_basis.z 
		print(current_direction)
		print(barrel_basis)
		current_speed = muzzle_speed
		
		raycast = RayCast3D.new()
		raycast.top_level = true
		add_child(raycast)

	
func _physics_process(delta: float) -> void:

	current_lifetime += delta
	
	var target = current_direction * current_speed * delta 
	var grav_velocity = gravity * current_lifetime
	target.y -= grav_velocity * delta #add gravity
	raycast.target_position = target
	
	#DEBUG
	if current_lifetime - current_interval > life_time/resolution:
		DebugDraw.draw_line(last_debug_pos, self.global_position, Color.RED)
		current_interval += life_time/resolution
		last_debug_pos = self.global_position
	#END DEBUG
	
	if raycast.is_inside_tree():
		raycast.global_position = self.global_position #move raycast to current position before checking collision
		raycast.force_raycast_update()

		if raycast.is_colliding():
			print("collided with: ", raycast.get_collider())
			
			var dist_traveled := (global_position - raycast.get_collision_point()).length()
			var dist_remaining : float = raycast.target_position.length() - dist_traveled
			var hit_normal := raycast.get_collision_normal()
			print("hit normal: ", hit_normal)
			var new_dir = current_direction.bounce(hit_normal)  #bounce calculated with unit vector then scaled with distance remaining
			print("new_dir type: ", typeof(new_dir))
			
			#raycast.target_position = target
			#global_position = raycast.get_collision_point()
			#raycast.force_raycast_update()
			self.queue_free() #eventually only if there is no ricochet or penetration
			
	
	#move bullet and raycast to next position
	global_transform.origin += target

func _on_lifespan_timeout() -> void:
	call_deferred("queue_free")
