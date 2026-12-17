extends CanvasLayer

const HEAL_PER_PORTION := 20

@export var player: PlayerController

@onready var wheel: RadialWheel = $Dim/Wheel
@onready var food_count: Label = $Dim/Wheel/FoodCount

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
	elif is_open() and _is_left_click(event):
		_eat()
		get_viewport().set_input_as_handled()

func open() -> void:
	visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_viewport().warp_mouse(wheel.global_position)
	wheel.update_selection(wheel.global_position)
	_update_food_count()

func close() -> void:
	visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func is_open() -> bool:
	return visible

func _is_left_click(event: InputEvent) -> bool:
	return event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT

func _eat() -> void:
	if wheel.selected != RadialWheel.FOOD_SECTOR or GameState.food <= 0:
		return
	player.health += HEAL_PER_PORTION
	GameState.food -= 1
	_update_food_count()
	print("Ate 1. Health: ", player.health)

func _update_food_count() -> void:
	food_count.text = str(GameState.food)
