extends RigidBody3D
class_name RBSniperRifle

#just the rigidbody representation of the sniper rifle

@rpc("any_peer","call_local")
func remove():
	self.queue_free()
