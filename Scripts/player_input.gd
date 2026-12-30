extends Node
class_name PlayerInput

# the only purpose of this script is to read the inputs and switch to an appropriate state
# the player controller will read those states and control the actual movement, stance, and aiming
# I think so we don't get mixed up about what order everything executes in we shouldn't do anything in _process or _physics_process here
## how to handle when a state is not allowed because of something besides player input?

@onready var movement_state_debug: Label = $MovementStateDebug
@onready var stance_debug: Label = $StanceDebug
@onready var aim_state_debug: Label = $AimStateDebug

enum movement_directions {ZERO, L, R, F, B, FL, FR, BL, BR} # left, right, forward, back, and valid combinations
enum movement_states {IDLE, WALKING, SPRINTING, JUMPING, FALLING}
enum stances {UPRIGHT, CROUCHED, PRONE}
enum aim_stances {LOWREADY, HIGHREADY, AIM, ADS}
	
var current_state : movement_states = movement_states.IDLE
var current_stance : stances = stances.UPRIGHT
var current_aim_stance : aim_stances = aim_stances.LOWREADY
var current_move_dir : movement_directions

@export var sensitivity : float = 1.0

var mouse_x : float
var mouse_y : float
var yrot : float
var pitch : float

func _ready() -> void:
	if not is_multiplayer_authority(): # for multiplayer
		queue_free()

func _process(delta: float) -> void:
	
	match current_state:
		movement_states.IDLE:
			movement_state_debug.text = "idle"
		movement_states.WALKING:
			movement_state_debug.text = "walking"
		movement_states.SPRINTING:
			movement_state_debug.text = "sprinting"
		movement_states.JUMPING:
			movement_state_debug.text = "jumping"
		movement_states.FALLING:
			movement_state_debug.text = "falling"
		
	match current_stance:
		stances.UPRIGHT:
			stance_debug.text = "upright"
		stances.CROUCHED:
			stance_debug.text = "crouched"
		stances.PRONE:
			stance_debug.text = "prone"
	
	match current_aim_stance:
		aim_stances.LOWREADY:
			aim_state_debug.text = "lowready"
		aim_stances.HIGHREADY:
			aim_state_debug.text = "highready"
		aim_stances.AIM:
			aim_state_debug.text = "aim"
		aim_stances.ADS:
			aim_state_debug.text = "ads"
			
			
func capture_mouse(event):
	if event is InputEventMouseButton and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func get_mouse_motion(event):
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		mouse_x = event.get_relative().x
		mouse_y = event.get_relative().y
		yrot += - mouse_x * sensitivity * 0.001 # there can be more than one input event within a tick, especially a physics tick
		pitch += - mouse_y * sensitivity * 0.001 # so we add all the inputs to yrot and pitch, then reset them to 0 when we use them
	
