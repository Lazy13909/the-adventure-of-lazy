extends CanvasLayer

func _ready() -> void:
	add_to_group("blocking_ui")
	visible = false

func is_open() -> bool:
	return visible
