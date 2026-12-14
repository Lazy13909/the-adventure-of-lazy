extends CanvasLayer

@onready var wheel: Control = $Dim/Wheel

func _ready() -> void:
	add_to_group("blocking_ui")
	visible = false

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("radial_menu"):
		if GameState.is_blocking_ui_open():
			return
		open()
		get_viewport().set_input_as_handled()
	elif event.is_action_released("radial_menu") and is_open():
		close()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("interact") and is_open():
		get_viewport().set_input_as_handled()

func open() -> void:
	visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_viewport().warp_mouse(wheel.global_position)

func close() -> void:
	visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func is_open() -> bool:
	return visible
