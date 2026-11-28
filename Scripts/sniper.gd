extends RigidBody3D
class_name SniperRifle

@onready var barrel_marker: Marker3D = $BarrelMarker
@onready var scope_marker: Marker3D = $ScopeMarker
@onready var handle_marker: Marker3D = $HandleMarker

@export var BULLET : PackedScene

var equipped := false

var rate_of_fire := 1.0 # seconds between shots
var mag_size := 5 # bullets before reload required
var reload_time 

@rpc("call_local")
func shoot():
	var bullet := BULLET.instantiate()
	bullet.owner_ID = int(name)
	bullet.top_level = true
	bullet.barrel_basis = barrel_marker.global_basis #need to assign basis before adding bullet to tree
	get_tree().root.get_child(0).add_child(bullet)
	bullet.global_position = barrel_marker.global_position # move bullet to barrel end
	#DEBUG
	bullet.last_debug_pos = barrel_marker.global_position
	# needs to happen out here because we move the bullet to it's spawn after _ready()
	
func reload():
	pass
	
func on_equipped():
	equipped = true
	freeze = true
	
func on_dropped():
	equipped = false
	freeze = false
