extends Area2D

@export var wall: TileMapLayer

func _on_body_exited(body: Node2D) -> void:
	wall.collision_enabled = true
	wall.show()
