extends RigidBody3D
class_name SniperRifle

@onready var barrel_marker: Marker3D = $BarrelMarker
@onready var scope_marker: Marker3D = $ScopeMarker
@onready var handle_marker: Marker3D = $HandleMarker
@onready var label: Label3D = $Label3D

@export var BULLET : PackedScene

var equipped := false
var owner_ID : int

var rate_of_fire := 1.0 # seconds between shots
var mag_size := 5 # bullets before reload required
var reload_time 

func _process(delta: float) -> void:
	label.text = "owner_ID = " + str(owner_ID) + " Equipped = " + str(equipped)
	label.global_position = global_position
	label.global_position.y = global_position.y + 1.0

@rpc("any_peer", "call_local")
func shoot():
	var bullet := BULLET.instantiate()
	bullet.owner_ID = owner_ID
	bullet.top_level = true
	bullet.barrel_basis = barrel_marker.global_basis #need to assign basis before adding bullet to tree
	get_tree().root.get_child(0).add_child(bullet)
	bullet.global_position = barrel_marker.global_position # move bullet to barrel end
	#DEBUG
	bullet.last_debug_pos = barrel_marker.global_position
	# needs to happen out here because we move the bullet to it's spawn after _ready()
	
func reload():
	pass

@rpc("any_peer", "call_local")
func on_equipped(owner_name:int):
	if not equipped:
		equipped = true
		freeze = true
		owner_ID = owner_name
		print("picked up by: ", owner_ID) ## both players can pick it up at the same time right now
	else: print("already equipped by: ", owner_ID)
	
@rpc("any_peer", "call_local")	
func on_dropped():
	if equipped:
		equipped = false
		freeze = false
