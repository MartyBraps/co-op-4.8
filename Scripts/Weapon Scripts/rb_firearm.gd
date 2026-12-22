extends RigidBody3D
class_name RB_Firearm

#the parent class of all rigidbody weapons
#contains all references to the player-side weapons
#this scene is not ever meant to be instanced

const SNIPER = preload("uid://wt8cx8waxnmy") #probably can use an enum for this to organize all the weapons
const AR = null

@export var firearm_dict = {"Sniper": SNIPER, "Assault Rifle": AR}

func _ready() -> void:
	if SNIPER == null:
		push_error("SNIPER is NULL")

var type

@rpc("any_peer","call_local") #need because weapons not spawned in by the spawner won't auto-despawn even if they're under the right node
func remove():
	print("removing ", self.name, " from world.")
	self.queue_free()
