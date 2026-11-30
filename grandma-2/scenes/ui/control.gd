extends Control

var main = "res://scenes/main/main.tscn"

@export var sound: AudioStreamPlayer
@export var empty: AudioStream
@export var wall: AudioStream
@export var trap: AudioStream
@export var monster: AudioStream

func _ready() -> void:
	$MarginContainer.modulate = Color(1, 1, 1, 0)
	create_tween().tween_property($MarginContainer, "modulate", Color(1, 1, 1), 1)

func sfx(audio):
	if sound.playing:
		return
	sound.pitch_scale = randf_range(0.8, 1.2)
	sound.stream = audio
	sound.play()

func _on_empty_pressed() -> void:
	sfx(empty)

func _on_wall_pressed() -> void:
	sfx(wall)

func _on_trap_pressed() -> void:
	sfx(trap)

func _on_monster_pressed() -> void:
	sfx(monster)

func _on_start_pressed() -> void:
	Autoload.see = false
	get_tree().change_scene_to_file(main)

func _on_debug_pressed() -> void:
	Autoload.see = true
	get_tree().change_scene_to_file(main)
