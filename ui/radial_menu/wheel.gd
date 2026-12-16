class_name RadialWheel extends Control

const FOOD_SECTOR := 3

@export var radius: float = 200.0
@export var inner_radius: float = 60.0
@export var sector_count: int = 4

var selected: int = -1
var stack_portions: int = 0
var stack_max: int = 0

func update_selection(mouse_position: Vector2) -> void:
	var offset := mouse_position - global_position
	var new_selected := -1
	if offset.length() >= inner_radius:
		var sector_size := TAU / sector_count
		new_selected = wrapi(roundi(offset.angle() / sector_size), 0, sector_count)
	if new_selected != selected:
		selected = new_selected
		print("Sector: ", selected)
		queue_redraw()

func set_stack(portions: int, max_portions: int) -> void:
	stack_portions = portions
	stack_max = max_portions
	queue_redraw()

func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, Color(0.1, 0.1, 0.1, 0.8))
	draw_circle(Vector2.ZERO, inner_radius, Color(0.2, 0.2, 0.2, 1.0))
	if selected != -1:
		var sector_size := TAU / sector_count
		var middle := selected * sector_size
		draw_arc(Vector2.ZERO, (radius + inner_radius) / 2.0,
				middle - sector_size / 2.0, middle + sector_size / 2.0,
				32, Color(1, 1, 1, 0.25), radius - inner_radius)
	for i in sector_count:
		var angle := TAU / sector_count * i + PI / 4.0
		var direction := Vector2.from_angle(angle)
		draw_line(direction * inner_radius, direction * radius, Color.WHITE, 2.0)
	if selected == FOOD_SECTOR:
		for i in stack_max:
			var box := Rect2(radius + 40.0, -i * 30.0, 60.0, 24.0)
			var color := Color(1.0, 0.6, 0.1) if i < stack_portions else Color(0.3, 0.3, 0.3)
			draw_rect(box, color)

