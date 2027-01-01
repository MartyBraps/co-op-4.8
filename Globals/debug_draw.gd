extends Node

@onready var draw_debug: MeshInstance3D = $MeshInstance3D
@export var do_debug_draw := true
@export var show_debug_draw := true

func _ready() -> void:
	if not is_multiplayer_authority():
		do_debug_draw = false

func _physics_process(_delta: float) -> void:
	clear()
	if show_debug_draw == false:
		draw_debug.hide()
	else:
		draw_debug.show()
		
	if Input.is_action_just_pressed("clear debug"):
		clear()
	
	if draw_debug.mesh.get_surface_count() == RenderingServer.MAX_MESH_SURFACES:
		clear()

func draw_line(point_a: Vector3, point_b: Vector3, color:Color = Color.RED):
	if do_debug_draw:
		if point_a.is_equal_approx(point_b):
			return
		if draw_debug.mesh is ImmediateMesh:
			draw_debug.mesh.surface_begin(Mesh.PRIMITIVE_LINES)
			draw_debug.mesh.surface_set_color(color)
			
			draw_debug.mesh.surface_add_vertex(point_a)
			draw_debug.mesh.surface_add_vertex(point_b)
			
			draw_debug.mesh.surface_end()

func draw_line_relative(point_a: Vector3, point_b: Vector3, color: Color = Color.RED):
	if do_debug_draw:
		draw_line(point_a, point_a + point_b, color)

func clear():
	if do_debug_draw:
		if draw_debug.mesh is ImmediateMesh:
			draw_debug.mesh.clear_surfaces()
