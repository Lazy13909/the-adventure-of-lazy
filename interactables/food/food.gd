class_name Food extends Interactable
## A food item. E picks it up and adds it to the counter.

@export var amount: int = 1

func _on_interact() -> void:
	GameState.add_food(amount)
	queue_free()
