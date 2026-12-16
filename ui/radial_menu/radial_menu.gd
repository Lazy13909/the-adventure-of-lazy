extends CanvasLayer

@onready var wheel: RadialWheel = $Dim/Wheel
var portions: int = 0

func _ready() -> void:
	add_to_group("blocking_ui")
	visible = false

func _process(_delta: float) -> void:
	if not is_open():
		return
	wheel.update_selection(get_viewport().get_mouse_position())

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
	elif is_open() and event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_change_portions(1)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_change_portions(-1)
		get_viewport().set_input_as_handled()

func open() -> void:
	visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_viewport().warp_mouse(wheel.global_position)
	wheel.update_selection(wheel.global_position)
	portions = mini(1, GameState.food)
	wheel.set_stack(portions, GameState.food)

func close() -> void:
	visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func is_open() -> bool:
	return visible

func _change_portions(step: int) -> void:
	if wheel.selected != RadialWheel.FOOD_SECTOR:
		return
	portions = clampi(portions + step, mini(1, GameState.food), GameState.food)
	wheel.set_stack(portions, GameState.food)
	print("Portions: ", portions)
