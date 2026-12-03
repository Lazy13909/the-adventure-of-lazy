class_name PagesViewer extends CanvasLayer

@onready var _title_label: Label = $Root/Center/Paper/TextArea/Margin/VBox/TitleLabel
@onready var _text_label: Label = $Root/Center/Paper/TextArea/Margin/VBox/TextLabel

func _ready() -> void:
	add_to_group("blocking_ui")
	visible = false
	# For testing only. In M2.5 the journal will call open_note().
	GameState.note_collected.connect(_on_note_collected)

func open_note(note: NoteData) -> void:
	_title_label.text = note.title
	_text_label.text = note.text
	visible = true

func close() -> void:
	visible = false

func is_open() -> bool:
	return visible

func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("interact"):
		# Block E so the detector cannot use objects behind the paper.
		get_viewport().set_input_as_handled()

func _on_note_collected(note: NoteData) -> void:
	open_note(note)
