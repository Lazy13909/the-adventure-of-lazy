class_name Note extends Interactable
## A note on the floor or a table. E collects it.

@export var data: NoteData

func _on_interact() -> void:
	if data == null:
		push_warning("Note has no data: " + name)
		return
	GameState.add_note(data)
	queue_free()
