extends Firearm
class_name SniperRifle

@export var bullet : PackedScene 
@onready var barrel: Marker3D = $barrel
#can add variables for ballistics here and assign them to each bullet when they're instantiated

func _ready() -> void:
	rb_proxy = RB_SNIPER
	print("sniper readied. rb_proxy set to: ", rb_proxy)

func shoot():
	var new_bullet : Bullet = bullet.instantiate()
	barrel.add_child(new_bullet)
	
