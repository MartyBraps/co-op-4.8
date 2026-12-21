extends RigidBody3D
class_name RB_Firearm

#the parent class of all rigidbody weapons
#contains all references to the player-side weapons
#this scene is not ever meant to be instanced

const SNIPER = preload("uid://wt8cx8waxnmy")

func _ready() -> void:
	if SNIPER == null:
		push_error("SNIPER is NULL")

var type

@rpc("any_peer","call_local")
func remove():
	print("removing ", self.name, " from world.")
	self.queue_free()
