extends Node3D

var barrel_basis : Basis
var speed : float = 1.0

func _ready() -> void:
	if not is_multiplayer_authority(): set_physics_process(false)

func _physics_process(delta: float) -> void:
	global_position += -barrel_basis.z * speed * delta
	global_basis = barrel_basis

func _on_lifespan_timeout() -> void:
	call_deferred("queue_free")
