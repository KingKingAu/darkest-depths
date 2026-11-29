extends Node2D

var room_index := -1

var game_over = false

func _ready() -> void:
	game_over = false

func finish():
	if game_over:
		return
	game_over = true
	get_tree().call_deferred("reload_current_scene")
	
