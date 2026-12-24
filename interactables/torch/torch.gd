class_name Torch extends Node3D
## A wall torch. Lit = "you can go here".

@export var is_lit: bool = false:
	set(value):
		is_lit = value
		_update_look()

## The door this torch belongs to. Empty = use Is Lit.
@export var door: Door

@onready var flame: MeshInstance3D = $Flame
@onready var light: OmniLight3D = $OmniLight3D


func _ready() -> void:
	if door != null:
		is_lit = not door.is_locked
		door.unlocked.connect(_on_door_unlocked)
	_update_look()


func _on_door_unlocked() -> void:
	is_lit = true


func _update_look() -> void:
	if not is_node_ready():
		return
	flame.visible = is_lit
	light.visible = is_lit
