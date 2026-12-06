class_name TutorialHint extends CanvasLayer
## Shows a short text at the bottom of the screen, then fades it out.

@export var show_time: float = 4.0
@export var fade_time: float = 0.5

var _food_hint_shown: bool = false
var _tween: Tween

@onready var hint_label: Label = $Margin/HintLabel

func _ready() -> void:
	hint_label.modulate.a = 0.0
	GameState.food_changed.connect(_on_food_changed)

func show_hint(text: String) -> void:
	hint_label.text = text
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(hint_label, "modulate:a", 1.0, fade_time)
	_tween.tween_interval(show_time)
	_tween.tween_property(hint_label, "modulate:a", 0.0, fade_time)

func _on_food_changed(amount: int) -> void:
	if _food_hint_shown or amount <= 0:
		return
	_food_hint_shown = true
	show_hint("You picked up food. Hold Q to eat it.")
