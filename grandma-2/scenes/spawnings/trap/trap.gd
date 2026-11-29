extends Area2D

@export var sound: AudioStreamPlayer2D

var inactive: bool

func _ready() -> void:
	inactive = false

func _on_body_entered(body: Node2D) -> void:
	if inactive:
		return
	inactive = true
	body.take_damage(0, 1)
	$activate.play()

func sfx():
	if sound.playing:
		return
	sound.pitch_scale = randf_range(0.8, 1.2)
	sound.play()
