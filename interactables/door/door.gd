class_name Door extends Interactable

## Hold LMB on the door and move the mouse to swing it (like Amnesia).

signal unlocked

@export var is_locked: bool = false
## The key with the same id opens this door.
@export var key_id: StringName
@export_range(90.0, 180.0) var max_angle_degrees: float = 120.0
## Degrees per pixel of mouse movement.
@export var push_strength: float = 0.5
## Fastest swing, in degrees per second.
@export var max_speed: float = 300.0
## How fast the door slows down after you let go.
@export var friction: float = 400.0
## You let go if you walk further than this from the hinge.
@export var grab_distance: float = 2.5

var _angle: float = 0.0
var _velocity: float = 0.0
var _mouse_push: float = 0.0
var _side: float = 1.0
var _grabber: Node3D = null
var _closed_rotation_y: float = 0.0
var _closed_forward: Vector3 = Vector3.ZERO

@onready var unlock_sound: AudioStreamPlayer3D = $UnlockSound

func _ready() -> void:
	super._ready()
	_closed_rotation_y = rotation.y
	_closed_forward = global_basis.z


## E does nothing on a door. Doors use LMB: see start_grab().
func _on_interact() -> void:
	pass

func unlock() -> void:
	if not is_locked:
		return
	is_locked = false
	print("Door unlocked: ", name)
	unlock_sound.play()
	unlocked.emit()

func start_grab(grabber: Node3D) -> void:
	if is_locked:
		_try_held_key()
		return
	_grabber = grabber
	var to_grabber: Vector3 = grabber.global_position - global_position
	_side = 1.0 if to_grabber.dot(_closed_forward) > 0.0 else -1.0
	GameState.is_grabbing_door = true

func _try_held_key() -> void:
	if key_id.is_empty() or not GameState.key_in_hand or GameState.held_key != key_id:
		print("Door is locked")
		return
	GameState.held_key = &""
	unlock()

func _release() -> void:
	_grabber = null
	_mouse_push = 0.0
	GameState.is_grabbing_door = false


func _input(event: InputEvent) -> void:
	if _grabber == null:
		return
	if event.is_action_released("grab"):
		_release()
	elif event is InputEventMouseMotion:
		_mouse_push += -event.relative.x * _side


func _physics_process(delta: float) -> void:
	if _grabber != null:
		var too_far: bool = _grabber.global_position.distance_to(global_position) > grab_distance
		if too_far or GameState.is_blocking_ui_open():
			_release()
	if _grabber != null:
		_velocity = clampf(_mouse_push * push_strength / delta, -max_speed, max_speed)
		_mouse_push = 0.0
	else:
		_velocity = move_toward(_velocity, 0.0, friction * delta)

	if _velocity == 0.0:
		return

	_angle += _velocity * delta
	if _angle <= 0.0 or _angle >= max_angle_degrees:
		_angle = clampf(_angle, 0.0, max_angle_degrees)
		_velocity = 0.0
	rotation.y = _closed_rotation_y + deg_to_rad(_angle)
