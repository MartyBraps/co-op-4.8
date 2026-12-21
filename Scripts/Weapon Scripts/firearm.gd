extends Node3D
class_name Firearm

#the parent class of all player-side weapons
#contains the references to all the rigidbody equivalents so every firearm can reference them

const RB_SNIPER = preload("uid://dx8wwkr8s5kin")

var rb_proxy

func _ready() -> void:
	if RB_SNIPER == null:
		push_error("RB_SNIPER is NULL")
