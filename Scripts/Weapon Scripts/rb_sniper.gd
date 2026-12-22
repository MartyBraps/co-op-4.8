extends RB_Firearm
class_name RB_Sniper

#the rigidbody representation of the sniper that holds the info about the player-side weapon

func _ready() -> void: #assigns type 
	type = firearm_dict["Sniper"]
	print("rb_sniper readied. type set to: ", type)
