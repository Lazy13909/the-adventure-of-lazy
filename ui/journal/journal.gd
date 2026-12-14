class_name Journal extends CanvasLayer

@export var pages_viewer: PagesViewer

@onready var note_list: ItemList = $Root/Center/Panel/Margin/VBox/NoteList

func _ready() -> void:
	add_to_group("blocking_ui")
	visible = false
	note_list.item_activated.connect(_on_note_list_item_activated)

func _input(event: InputEvent) -> void:
	# While a note is open, the viewer owns the input.
	if pages_viewer.is_open():
		return
	if event.is_action_pressed("inventory"):
		if not visible and GameState.is_blocking_ui_open():
			return
		toggle()
		get_viewport().set_input_as_handled()
	elif visible and event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()
	elif visible and event.is_action_pressed("interact"):
		# Block E, so the player cannot pick things up behind the journal.
		get_viewport().set_input_as_handled()

func open() -> void:
	_fill_list()
	visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if note_list.item_count > 0:
		note_list.select(0)
	note_list.grab_focus()

func close() -> void:
	visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func toggle() -> void:
	if visible:
		close()
	else:
		open()

func is_open() -> bool:
	return visible

func _fill_list() -> void:
	note_list.clear()
	for note in GameState.notes:
		note_list.add_item(note.title)

func _on_note_list_item_activated(index: int) -> void:
	pages_viewer.open_note(GameState.notes[index])
