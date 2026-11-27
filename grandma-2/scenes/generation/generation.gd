extends Node2D

@export var main: Node2D

@export_category("Scenes")
@export var room: PackedScene
@export var exit: PackedScene
@export var trap: PackedScene
@export var monster: PackedScene

const ROOM_SIZE = 7

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for i in range(50):
		generate()

func generate():
	var r = room.instantiate()
	
	r.room_size = ROOM_SIZE
	r.room_index = main.room_index
	add_child(r)
	
	main.room_index += 1
