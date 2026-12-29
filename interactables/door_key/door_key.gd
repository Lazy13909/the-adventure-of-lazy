class_name DoorKey extends Interactable
## A key. E picks it up. The player then uses it on the door with the same id.

@export var key_id: StringName

func _on_interact() -> void:
	if key_id.is_empty():
		push_warning("Key has no key_id: " + name)
		return
	GameState.held_key = key_id
	queue_free()
