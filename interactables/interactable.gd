class_name Interactable extends StaticBody3D
## Base class for every object the player can use with E.

signal interacted

func _ready() -> void:
	add_to_group("interactable")

func interact() -> void:
	interacted.emit()
	_on_interact()

## Child scripts override this function.
func _on_interact() -> void:
	print("Interacted with: ", name)
