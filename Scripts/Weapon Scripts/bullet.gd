extends Node3D
class_name Bullet

@onready var lifespan: Timer = $lifespan
@onready var tracer: Node3D = $TracerOrigin

@export var muzzle_speed : float = 200.0
@export var life_time : float = 3.0
var max_ricochets : int = 3

var raycast : RayCast3D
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
@export var resolution : int = 64 # number of debug-lines per arc
var last_debug_pos

func _ready() -> void:
	global_position = get_parent().global_position
	var barrel_dir : Vector3
	if get_parent().global_basis:
		barrel_dir = get_parent().global_basis.z
	else: barrel_dir = Vector3.FORWARD
	current_direction =  barrel_dir
	current_speed = muzzle_speed
	tracer.global_basis.z = barrel_dir
	last_debug_pos = self.global_position
	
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
		DebugDraw.draw_line(last_debug_pos, self.global_position, Color.WHITE)
		current_interval += life_time/resolution
		last_debug_pos = self.global_position
	#END DEBUG
	
	if raycast.is_inside_tree():
		raycast.global_position = self.global_position #move raycast to current position before checking collision
		raycast.force_raycast_update()
		
		if raycast.is_colliding():
			print("bullet hit")
			DebugDraw.draw_line(global_position,raycast.get_collision_point(), Color.RED)
			if raycast.get_collider().is_in_group("damageable"):
				print(raycast.get_collider(), " is damageable. dealing damage.")
				var hit_object := raycast.get_collider()
				if is_multiplayer_authority():
					print("dealing client auth damage to ", hit_object.name)
					hit_object.receive_damage.rpc_id(int(hit_object.name))
				else:
					print("is not multiplayer auth. Client is ", multiplayer.get_unique_id(), " and auth is ", get_multiplayer_authority())
				
			self.queue_free() #for now we won't do ricochets or penetration after a hit
		else:
			#move bullet and raycast to next position
			global_transform.origin += target
			
func _process(_delta: float) -> void:
	tracer.global_basis = Basis.looking_at(current_direction)

	
func _on_lifespan_timeout() -> void:
	call_deferred("queue_free")
