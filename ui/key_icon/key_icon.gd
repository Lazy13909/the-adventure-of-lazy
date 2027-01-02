extends CanvasLayer
## A small icon: you hold a key.

func _ready() -> void:
	visible = GameState.key_in_hand
	GameState.key_in_hand_changed.connect(_on_key_in_hand_changed)

func _on_key_in_hand_changed(in_hand: bool) -> void:
	visible = in_hand
