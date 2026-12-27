extends Node
## Plays sounds for objects that are deleted at once.

@onready var pickup_sound: AudioStreamPlayer = $PickupSound


func play_pickup() -> void:
	pickup_sound.play()
