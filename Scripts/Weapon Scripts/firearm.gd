extends Node3D
class_name Firearm

#the parent class of all player-side weapons
#contains the references to all the rigidbody equivalents so every firearm can reference them

const RB_SNIPER = preload("uid://dx8wwkr8s5kin")

@export var barrel : Marker3D
@export var ads_offset : Marker3D
@export var offset := Vector3.ZERO # offset from hand position
# can have all sorts of properties here to use in animation.
# spring values to control how snappy turning is, time to ads, animation modifiers

# will also need things like magazine capacity, rate of fire
# enums will help with diffrentiating different types like bolt, single, auto, and burst

var proxy_dict = {"Sniper": RB_SNIPER} #strings need to be the same as the the RBFirearm Dict I think...
var rb_proxy

func _ready() -> void:
	if RB_SNIPER == null:
		push_error("RB_SNIPER is NULL")
