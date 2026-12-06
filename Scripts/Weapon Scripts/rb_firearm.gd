extends RigidBody3D
class_name RB_Firearm

#the rigidbody representation of the sniper rifle

@rpc("any_peer","call_local")
func remove():
	self.queue_free()
