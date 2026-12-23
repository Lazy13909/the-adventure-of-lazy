class_name InteractionDetector extends RayCast3D

signal target_changed(target: Node3D)

var current_target: Node3D = null

func _ready() -> void:
	add_to_group("interaction_detector")
	add_exception(owner.player)

func _physics_process(_delta: float) -> void:
	var new_target: Node3D = null

	if is_colliding():
		var collider := get_collider() as Node3D
		if collider != null and collider.is_in_group("interactable"):
			new_target = collider

	if new_target != current_target:
		_set_target(new_target)

func _set_target(new_target: Node3D) -> void:
	# Stop listening to the old target.
	if is_instance_valid(current_target):
		current_target.tree_exiting.disconnect(_on_target_tree_exiting)

	current_target = new_target

	# Listen to the new target, so we know when it is deleted.
	if current_target != null:
		current_target.tree_exiting.connect(_on_target_tree_exiting)

	target_changed.emit(current_target)

func _on_target_tree_exiting() -> void:
	_set_target(null)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		if current_target is Interactable:
			current_target.interact()
	elif event.is_action_pressed("grab"):
		if current_target is Door:
			current_target.start_grab(owner.player)
