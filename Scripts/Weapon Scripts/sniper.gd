extends Firearm
class_name SniperRifle

@onready var main : Main = $/root/Main
@onready var world_3d : World_3D = main.world_3d
@onready var barrel: Marker3D = $barrel
@onready var r_hand: Marker3D = $r_hand
@onready var l_hand: Marker3D = $l_hand

@export var bullet : PackedScene 

#can add variables for ballistics here and assign them to each bullet when they're instantiated

func _ready() -> void:
	rb_proxy = proxy_dict["Sniper"]
	print("sniper readied. rb_proxy set to: ", rb_proxy)
	
@rpc("call_local","any_peer")
func shoot():
	var new_bullet : Bullet = bullet.instantiate()
	var barrel_dir = barrel.global_basis.z
	var barrel_pos = barrel.global_position
	new_bullet.barrel_dir = barrel_dir
	new_bullet.global_transform.origin = barrel_pos
	world_3d.add_child(new_bullet)
	

	
@rpc("any_peer","call_local")	
func remove():
	self.queue_free()
