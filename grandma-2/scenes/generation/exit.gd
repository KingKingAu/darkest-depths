extends Area2D

@export var wall: TileMapLayer
@export var sound: AudioStreamPlayer2D

func _on_body_entered(body: Node2D) -> void:
	wall.collision_enabled = true
	wall.show()
	
	sound.pitch_scale = randf_range(0.8, 1.2)
	sound.play()
