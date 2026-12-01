extends RigidBody3D
class_name SniperRifle

@onready var barrel_marker: Marker3D = $BarrelMarker
@onready var scope_marker: Marker3D = $ScopeMarker
@onready var handle_marker: Marker3D = $HandleMarker
@onready var label: Label3D = $Label3D

@export var BULLET : PackedScene
@export var equipped := false

var rate_of_fire := 1.0 # seconds between shots
var mag_size := 5 # bullets before reload required
var reload_time 

func _process(_delta: float) -> void:
	label.text = "owner_ID = " + str(get_multiplayer_authority()) + " Equipped = " + str(equipped)
	label.global_position = global_position
	label.global_position.y = global_position.y + 1.0

@rpc("any_peer", "call_local")
func shoot():
	var bullet := BULLET.instantiate()
	bullet.set_multiplayer_authority(get_multiplayer_authority())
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
func on_equipped(equipper:player_character): ##equipping is all fucked with the sync
	set_multiplayer_authority(int(equipper.name))
	self.reparent(equipper.camera)
	equipped = true
	freeze = true
	set_collision_layer_value(1, 0)
	print("picked up by: ", str(get_multiplayer_authority()))
	
@rpc("any_peer", "call_local")	
func on_dropped(dropper:player_character):
	if equipped:
		self.reparent(dropper.world_3d)
		set_collision_layer_value(1, 1)
		equipped = false
		freeze = false
		
