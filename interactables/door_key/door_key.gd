class_name DoorKey extends Interactable
## A key. E picks it up and unlocks its door at once.

@export var door: Door

func _on_interact() -> void:
	if door == null:
		push_warning("Key has no door: " + name)
		return
	door.unlock()
	queue_free()
