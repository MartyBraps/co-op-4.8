extends Firearm
class_name SniperRifle

@export var bullet : PackedScene 
@onready var barrel: Marker3D = $barrel
#can add variables for ballistics here and assign them to each bullet when they're instantiated

func _ready() -> void:
	rb_proxy = proxy_dict["Sniper"]
	print("sniper readied. rb_proxy set to: ", rb_proxy)

func shoot():
	var new_bullet : Bullet = bullet.instantiate()
	barrel.add_child(new_bullet)

@rpc("any_peer","call_local")	
func remove():
	self.queue_free()
