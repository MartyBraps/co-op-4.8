extends Node


func calc_vel_3d(pos: Vector3, last_pos: Vector3, delta: float):
	var vel_3d : Vector3 = (pos - last_pos) / delta
	return vel_3d

func calc_spring_3d(pos: Vector3, vel: Vector3, goal_pos: Vector3, stiffness: float, damping: float) -> Vector3:
	var offset : Vector3 = goal_pos - pos
	var spring_force := (stiffness * offset) - (damping * vel)
	return spring_force

func calc_spring_1d(pos: float, vel: float, goal_pos: float, stiffness: float, damping: float) -> float:
	var offset : float = goal_pos - pos
	var spring_force := (stiffness * offset) - (damping * vel)
	return spring_force
