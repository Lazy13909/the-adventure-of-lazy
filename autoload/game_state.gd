extends Node
## Global game data. Registered as an autoload named "GameState".

signal note_collected(note: NoteData)

var notes: Array[NoteData] = []

func add_note(note: NoteData) -> void:
	if has_note(note.id):
		return
	notes.append(note)
	note_collected.emit(note)
	print("Notes collected: ", notes.size())

func has_note(id: StringName) -> bool:
	for note in notes:
		if note.id == id:
			return true
	return false

func is_blocking_ui_open() -> bool:
	for node in get_tree().get_nodes_in_group("blocking_ui"):
		if node.is_open():
			return true
	return false
