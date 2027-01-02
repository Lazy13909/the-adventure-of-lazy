extends Node
## Global game data. Registered as an autoload named "GameState".

signal note_collected(note: NoteData)
signal food_changed(amount: int)
signal matches_changed(has_matches: bool)
signal held_key_changed(key_id: StringName)
signal key_in_hand_changed(in_hand: bool)

var food: int = 0:
	set(value):
		var new_value: int = max(0, value)
		if new_value == food:
			return
		food = new_value
		food_changed.emit(food)
		print("Food: ", food)
		
var has_matches: bool = false:
	set(value):
		if value == has_matches:
			return
		has_matches = value
		matches_changed.emit(has_matches)
		print("Has matches: ", has_matches)

## True after the player takes the key in the radial menu.
var key_in_hand: bool = false:
	set(value):
		if value == key_in_hand:
			return
		key_in_hand = value
		key_in_hand_changed.emit(key_in_hand)

## The id of the key the player carries. Empty = no key.
var held_key: StringName = &"":
	set(value):
		if value == held_key:
			return
		held_key = value
		key_in_hand = false
		held_key_changed.emit(held_key)
		print("Held key: ", held_key)
		
var notes: Array[NoteData] = []

var is_grabbing_door: bool = false

func add_note(note: NoteData) -> void:
	if has_note(note.id):
		return
	notes.append(note)
	note_collected.emit(note)
	print("Notes collected: ", notes.size())

func add_food(amount: int = 1) -> void:
	food += amount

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
