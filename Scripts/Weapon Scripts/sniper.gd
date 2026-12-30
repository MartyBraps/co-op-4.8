extends Firearm
class_name SniperRifle

@onready var main : Main = $/root/Main
@onready var world_3d : World_3D = main.world_3d
@onready var barrel: Marker3D = $barrel
@onready var r_hand: Marker3D = $r_hand
@onready var l_hand: Marker3D = $l_hand
@onready var r_pole: Marker3D = $r_pole
@onready var l_pole: Marker3D = $l_pole

@export var bullet : PackedScene 

#can add variables for ballistics here and assign them to each bullet when they're instantiated

func _ready() -> void:
	rb_proxy = proxy_dict["Sniper"]
	print("sniper readied. rb_proxy set to: ", rb_proxy)
	
@rpc("call_local","any_peer") ##this should be a Firearm function
func shoot():
	var new_bullet : Bullet = bullet.instantiate()
	var barrel_dir = barrel.global_basis.z
	var barrel_pos = barrel.global_position
	new_bullet.barrel_dir = barrel_dir
	world_3d.add_child(new_bullet)
	new_bullet.global_transform.origin = barrel_pos
	new_bullet.set_physics_process(true)

	
@rpc("any_peer","call_local")	
func remove():
	self.queue_free()
