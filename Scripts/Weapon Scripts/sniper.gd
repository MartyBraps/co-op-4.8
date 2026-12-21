extends Firearm
class_name SniperRifle

func _ready() -> void:
	rb_proxy = RB_SNIPER
	print("sniper readied. rb_proxy set to: ", rb_proxy)
