extends Node3D

@onready var lifespan: Timer = $lifespan
@onready var tracer: Node3D = $TracerOrigin

@export var muzzle_speed : float = 200.0
@export var life_time : float = 3.0
var max_ricochets : int = 3

var owner_ID : int
var raycast : RayCast3D
var barrel_basis : Basis
var gravity := 9.8
var air_resistance : float
var mass : float

var current_speed : float
var current_direction : Vector3

var current_lifetime := 0.0
var current_interval := 0.0
var ricochet_count : int = 0
var penetrated : bool = false
#DEBUG
@export var resolution : int = 16 # number of debug-lines per arc
var last_debug_pos

func _ready() -> void:
	current_direction = barrel_basis.z 
	current_speed = muzzle_speed
	tracer.global_basis.z = -barrel_basis.z
	
	raycast = RayCast3D.new()
	raycast.top_level = true
	add_child(raycast)

	
func _physics_process(delta: float) -> void:

	current_lifetime += delta
	
	var current_vel := (current_direction * current_speed)
	var new_vel = current_vel - Vector3(0.0, gravity * delta, 0.0)
	current_direction = new_vel.normalized()
	
	var target = current_vel * delta
	raycast.target_position = target
	
	#DEBUG
	if current_lifetime - current_interval > life_time/resolution:
		if ricochet_count:
			DebugDraw.draw_line(last_debug_pos, self.global_position, Color.ORANGE)
		else: 
			DebugDraw.draw_line(last_debug_pos, self.global_position, Color.RED)
		current_interval += life_time/resolution
		last_debug_pos = self.global_position
	#END DEBUG
	
	if raycast.is_inside_tree():
		raycast.global_position = self.global_position #move raycast to current position before checking collision
		raycast.force_raycast_update()
		
		if raycast.is_colliding():
			if raycast.get_collider().is_in_group("damageable"):
				var hit_object := raycast.get_collider()
				print(hit_object.name, " was hit. ->", multiplayer.get_unique_id())
				if owner_ID == multiplayer.get_unique_id():
					print("shot fired by: ", owner_ID)
					print("applying damage")
					hit_object.receive_damage.rpc_id(int(hit_object.name))
				else:
					print("bullet owner_ID is: ", owner_ID, " but multiplayer authority is: ", multiplayer.get_unique_id())
					print("shot not fired by multiplayer authority. not registering")
				
				
				self.queue_free() #for now we won't do ricochets or penetration after a successful hit
				
			if ricochet_count < max_ricochets:
				ricochet_count += 1
				_do_ricochet()
				if raycast.is_colliding(): #allows for a double ricochet within one tick - fixes unwanted penetrations
					_do_ricochet()
			else:
				self.queue_free()
		else:
			#move bullet and raycast to next position
			global_transform.origin += target
			
func _process(_delta: float) -> void:
	tracer.global_basis = Basis.looking_at(current_direction)
	
func _do_ricochet():
	var dist_traveled := (global_position - raycast.get_collision_point()).length()
	var dist_remaining : float = raycast.target_position.length() - dist_traveled
	var hit_normal := raycast.get_collision_normal()
	var new_dir = current_direction.bounce(hit_normal)  #bounce calculated with unit vector then scaled with distance remaining
	#recast after ricochet to complete distance
	current_direction = new_dir
	global_position = raycast.get_collision_point() #move bullet to hit position
	raycast.position = raycast.get_collision_point() #move raycast to hit position
	raycast.target_position = new_dir * dist_remaining
	raycast.force_raycast_update()
	DebugDraw.draw_line_relative(raycast.global_position, new_dir, Color.HOT_PINK)
	global_position += new_dir * dist_remaining
	
	
func _on_lifespan_timeout() -> void:
	call_deferred("queue_free")
