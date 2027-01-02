extends CanvasLayer
## Shows the key icon for a few seconds after the player picks up a key.

const FADE_TIME := 0.5
const SHOW_TIME := 2.0

var _tween: Tween

@onready var margin: MarginContainer = $Margin

func _ready() -> void:
	margin.modulate.a = 0.0
	GameState.held_key_changed.connect(_on_held_key_changed)

func _on_held_key_changed(key_id: StringName) -> void:
	if _tween:
		_tween.kill()
	if key_id.is_empty():
		margin.modulate.a = 0.0
		return
	_tween = create_tween()
	_tween.tween_property(margin, "modulate:a", 1.0, FADE_TIME)
	_tween.tween_interval(SHOW_TIME)
	_tween.tween_property(margin, "modulate:a", 0.0, FADE_TIME)
