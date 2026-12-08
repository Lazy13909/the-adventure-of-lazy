extends Control

@export var radius: float = 200.0
@export var inner_radius: float = 60.0
@export var sector_count: int = 4

func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, Color(0.1, 0.1, 0.1, 0.8))
	draw_circle(Vector2.ZERO, inner_radius, Color(0.2, 0.2, 0.2, 1.0))
	for i in sector_count:
		var angle := TAU / sector_count * i + PI / 4.0
		var direction := Vector2.from_angle(angle)
		print(sin(180))
		draw_line(direction * inner_radius, direction * radius, Color.WHITE, 2.0)

